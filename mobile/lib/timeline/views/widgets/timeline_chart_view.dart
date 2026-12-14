// Kanso — timeline_chart_view.dart
// Created 2026-12-13.
// Licensed under AGPL-3.0-or-later (see LICENSE).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/bridge/api/timeline_types.dart';
import '../../../core/utils/context_extensions.dart';
import '../../models/data/timeline_drag.dart';
import '../../models/data/timeline_grab.dart';
import '../../models/data/timeline_scroll.dart';
import '../../utils/timeline_geometry.dart';
import 'timeline_bars_painter.dart';
import 'timeline_handle.dart';
import 'timeline_header_painter.dart';
import 'timeline_title_row.dart';

/// The Timeline's chart: a header of months and days, a pinned column of
/// titles and, scrolling both ways beside it, the canvas the bars, arrows
/// and today line are painted on.
///
/// What is on the screen is painted, not built: scrolling and dragging only
/// repaint, and the title column builds the few rows in view. A touch and
/// hold on a bar then a drag moves it; the selected bar has a round handle
/// on each end to resize it; a tap opens the note; two fingers change the
/// zoom. A note from the Unscheduled tray is dropped on a day.
class TimelineChartView extends StatefulWidget {
  const TimelineChartView({
    required this.chart,
    required this.selectedId,
    required this.scroll,
    required this.titleWidth,
    required this.bottomInset,
    required this.onOpen,
    required this.onSelect,
    required this.onEdit,
    required this.onFold,
    required this.onZoom,
    required this.onActions,
    required this.onDrop,
    required this.onViewport,
    super.key,
  });

  final TimelineChart chart;
  final String? selectedId;

  /// A request to scroll, acted on once when it changes.
  final TimelineScroll? scroll;

  /// How wide the pinned title column is.
  final double titleWidth;

  /// Room left under the last row, for the tray over the chart.
  final double bottomInset;

  /// A tap on a bar or a title: open the note.
  final ValueChanged<String> onOpen;

  /// A bar was selected, or the empty canvas was touched (null).
  final ValueChanged<String?> onSelect;

  /// A drag ended: note, and what to write.
  final void Function(String noteId, TimelineEdit edit) onEdit;

  /// A group or parent was folded or unfolded.
  final ValueChanged<String> onFold;

  /// Two fingers asked for another zoom, with the day in the middle.
  final void Function(TimelineZoom zoom, int focusDay) onZoom;

  /// A touch and hold on a title: ask what to do with the note.
  final ValueChanged<String> onActions;

  /// A note from the tray was dropped on a day.
  final void Function(String noteId, int day) onDrop;

  /// How many days the screen shows, when that changes.
  final ValueChanged<int> onViewport;

  @override
  State<TimelineChartView> createState() => _TimelineChartViewState();
}

class _TimelineChartViewState extends State<TimelineChartView> {
  final ScrollController _across = ScrollController();
  final ScrollController _down = ScrollController();
  final ValueNotifier<TimelineDrag?> _drag = ValueNotifier<TimelineDrag?>(null);
  final ValueNotifier<int?> _hover = ValueNotifier<int?>(null);
  final ValueNotifier<bool> _pinching = ValueNotifier<bool>(false);
  final GlobalKey _canvas = GlobalKey();
  final GlobalKey _viewport = GlobalKey();
  final Map<int, Offset> _pointers = <int, Offset>{};
  double? _pinchStart;
  TimelineZoom? _asked;
  double _origin = 0;
  double _accumulated = 0;
  Offset? _lastGlobal;
  Timer? _edgeTimer;
  double _viewportWidth = 0;
  double _viewportHeight = 0;
  int _reportedDays = 0;

  @override
  void initState() {
    super.initState();
    _scrollSoon(widget.scroll);
  }

  @override
  void didUpdateWidget(TimelineChartView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chart.zoom != oldWidget.chart.zoom) {
      _asked = null;
    }
    if (widget.scroll != oldWidget.scroll) {
      _scrollSoon(widget.scroll);
    }
  }

  @override
  void dispose() {
    _edgeTimer?.cancel();
    _across.dispose();
    _down.dispose();
    _drag.dispose();
    _hover.dispose();
    _pinching.dispose();
    super.dispose();
  }

  void _scrollSoon(TimelineScroll? request) {
    if (request == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_across.hasClients) {
        return;
      }
      final chart = widget.chart;
      final target =
          xOfDay(chart, request.day) +
          chart.pxPerDay / 2 -
          _viewportWidth * request.align;
      final position = _across.position;
      _across.jumpTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    });
  }

  /// The day in the middle of the screen.
  int _middleDay() {
    final offset = _across.hasClients ? _across.offset : 0.0;
    return dayAt(widget.chart, offset + _viewportWidth / 2);
  }

  TimelineRow? _rowByKey(String key) {
    for (final row in widget.chart.rows) {
      if (row.key == key) {
        return row;
      }
    }
    return null;
  }

  /// The row with a bar under [local], on the canvas.
  TimelineRow? _barAt(Offset local) {
    final index = rowIndexAt(widget.chart, local.dy);
    if (index == null) {
      return null;
    }
    final row = widget.chart.rows[index];
    if (!hasBar(row)) {
      return null;
    }
    final (x, width) = barBox(widget.chart, row, null);
    final reach = row.milestone ? 14.0 : timelineHitSlop;
    final left = row.milestone ? x + width / 2 - reach : x - timelineHitSlop;
    final right = row.milestone
        ? x + width / 2 + reach
        : x + width + timelineHitSlop;
    return local.dx >= left && local.dx <= right ? row : null;
  }

  void _tap(TapUpDetails details) {
    final row = _barAt(details.localPosition);
    if (row == null) {
      widget.onSelect(null);
      return;
    }
    widget.onSelect(row.key);
    widget.onOpen(row.key);
  }

  void _longStart(LongPressStartDetails details) {
    final row = _barAt(details.localPosition);
    if (row == null) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    widget.onSelect(row.key);
    if (!canEditBar(row)) {
      return;
    }
    _origin = details.localPosition.dx;
    _lastGlobal = details.globalPosition;
    _drag.value = TimelineDrag(
      noteId: row.key,
      grab: TimelineGrab.body,
      delta: 0,
    );
  }

  void _longMove(LongPressMoveUpdateDetails details) {
    final drag = _drag.value;
    if (drag == null) {
      return;
    }
    _lastGlobal = details.globalPosition;
    _moveTo(details.localPosition.dx);
    _edgeScroll(details.globalPosition);
  }

  void _moveTo(double x) {
    final drag = _drag.value;
    if (drag == null) {
      return;
    }
    final delta = ((x - _origin) / widget.chart.pxPerDay).round();
    if (delta != drag.delta) {
      _drag.value = drag.copyWith(delta: delta);
    }
  }

  /// Keeps scrolling sideways while the finger is held near an edge of the
  /// screen, so a bar can be taken far.
  void _edgeScroll(Offset global) {
    final box = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !_across.hasClients) {
      return;
    }
    final x = box.globalToLocal(global).dx;
    final step = x < 40 ? -10.0 : (x > box.size.width - 40 ? 10.0 : 0.0);
    _edgeTimer?.cancel();
    if (step == 0) {
      return;
    }
    _edgeTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      final canvas = _canvas.currentContext?.findRenderObject() as RenderBox?;
      final last = _lastGlobal;
      if (canvas == null || last == null || !_across.hasClients) {
        return;
      }
      final position = _across.position;
      _across.jumpTo(
        (_across.offset + step).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
      if (_drag.value != null && _drag.value!.grab == TimelineGrab.body) {
        _moveTo(canvas.globalToLocal(last).dx);
      }
    });
  }

  void _longEnd(LongPressEndDetails details) => _commit();

  void _commit() {
    _edgeTimer?.cancel();
    final drag = _drag.value;
    _drag.value = null;
    if (drag == null) {
      return;
    }
    final row = _rowByKey(drag.noteId);
    final first = row?.firstDay;
    final last = row?.lastDay;
    if (row == null || first == null || last == null) {
      return;
    }
    final edit = dragEdit((first, last), drag.grab, drag.delta);
    if (edit != null) {
      widget.onEdit(row.key, edit);
    }
  }

  void _startResize(TimelineRow row, TimelineGrab grab) {
    _accumulated = 0;
    unawaited(HapticFeedback.selectionClick());
    _drag.value = TimelineDrag(noteId: row.key, grab: grab, delta: 0);
  }

  void _resize(double dx) {
    final drag = _drag.value;
    if (drag == null) {
      return;
    }
    _accumulated += dx;
    final delta = (_accumulated / widget.chart.pxPerDay).round();
    if (delta != drag.delta) {
      _drag.value = drag.copyWith(delta: delta);
    }
  }

  void _pointerDown(PointerDownEvent event) {
    _pointers[event.pointer] = event.position;
    if (_pointers.length == 2) {
      _pinchStart = _distance();
      _pinching.value = true;
    }
  }

  void _pointerMove(PointerMoveEvent event) {
    if (!_pointers.containsKey(event.pointer)) {
      return;
    }
    _pointers[event.pointer] = event.position;
    final start = _pinchStart;
    if (_pointers.length != 2 || start == null || start == 0) {
      return;
    }
    final now = _distance();
    final zoom = zoomForPinch(_asked ?? widget.chart.zoom, now / start);
    if (zoom != null) {
      _asked = zoom;
      _pinchStart = now;
      widget.onZoom(zoom, _middleDay());
    }
  }

  void _pointerUp(PointerEvent event) {
    _pointers.remove(event.pointer);
    if (_pointers.length < 2) {
      _pinchStart = null;
      _pinching.value = false;
    }
  }

  double _distance() {
    final points = _pointers.values.toList();
    return (points[0] - points[1]).distance;
  }

  Offset _canvasPoint(Offset global) {
    final box = _canvas.currentContext?.findRenderObject() as RenderBox?;
    return box == null ? Offset.zero : box.globalToLocal(global);
  }

  @override
  Widget build(BuildContext context) {
    final chart = widget.chart;
    final colors = context.colors;
    final style = context.typography.meta;
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportWidth = math.max(0, constraints.maxWidth - widget.titleWidth);
        _viewportHeight = math.max(
          0,
          constraints.maxHeight - TimelineHeaderPainter.height,
        );
        final days = (_viewportWidth / chart.pxPerDay).ceil() + 1;
        if (days != _reportedDays && _viewportWidth > 0) {
          _reportedDays = days;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              widget.onViewport(days);
            }
          });
        }
        return Column(
          children: <Widget>[
            SizedBox(
              height: TimelineHeaderPainter.height,
              child: Row(
                children: <Widget>[
                  SizedBox(width: widget.titleWidth),
                  Expanded(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: TimelineHeaderPainter(
                          chart: chart,
                          offset: _across,
                          colors: colors,
                          style: style,
                          todayLabel: context.l10n.timelineToday,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Listener(
                onPointerDown: _pointerDown,
                onPointerMove: _pointerMove,
                onPointerUp: _pointerUp,
                onPointerCancel: _pointerUp,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _pinching,
                  builder: (context, pinching, _) {
                    return SingleChildScrollView(
                      controller: _down,
                      physics: pinching
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      child: SizedBox(
                        height: _contentHeight(),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _titles(context),
                            Expanded(child: _body(context, pinching)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The height of everything the chart scrolls: the rows and the room under
  /// them, and at least the screen, so the day columns and the today line
  /// reach its foot.
  double _contentHeight() => math.max(
    widget.chart.height + widget.bottomInset,
    _viewportHeight,
  );

  /// The pinned column: only the rows in view are built.
  Widget _titles(BuildContext context) {
    final chart = widget.chart;
    final colors = context.colors;
    return Container(
      width: widget.titleWidth,
      height: _contentHeight(),
      decoration: BoxDecoration(
        color: colors.editor,
        border: BorderDirectional(end: BorderSide(color: colors.divider)),
      ),
      child: AnimatedBuilder(
        animation: _down,
        builder: (context, _) {
          final top = _down.hasClients ? _down.offset : 0.0;
          final (from, to) = visibleRowRange(chart, top, _viewportHeight);
          return Stack(
            children: <Widget>[
              for (var i = from; i < to; i++)
                Positioned(
                  top: chart.rows[i].y,
                  left: 0,
                  right: 0,
                  height: chart.rows[i].height,
                  child: TimelineTitleRow(
                    row: chart.rows[i],
                    selected: chart.rows[i].key == widget.selectedId,
                    onTap: () => widget.onOpen(chart.rows[i].key),
                    onLongPress: () => widget.onActions(chart.rows[i].key),
                    onFold: () => widget.onFold(chart.rows[i].key),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, bool pinching) {
    final chart = widget.chart;
    final colors = context.colors;
    final style = context.typography.meta;
    return DragTarget<TimelineTrayItem>(
      key: _viewport,
      onWillAcceptWithDetails: (_) => true,
      onMove: (details) {
        final local = _canvasPoint(details.offset);
        _hover.value = dayAt(chart, local.dx);
        _lastGlobal = details.offset;
        _edgeScroll(details.offset);
      },
      onLeave: (_) {
        _hover.value = null;
        _edgeTimer?.cancel();
      },
      onAcceptWithDetails: (details) {
        _edgeTimer?.cancel();
        _hover.value = null;
        final local = _canvasPoint(details.offset);
        widget.onDrop(details.data.noteId, dayAt(chart, local.dx));
      },
      builder: (context, candidates, rejected) {
        return SingleChildScrollView(
          controller: _across,
          scrollDirection: Axis.horizontal,
          physics: pinching ? const NeverScrollableScrollPhysics() : null,
          child: SizedBox(
            key: _canvas,
            width: chart.width,
            height: _contentHeight(),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: _tap,
                    onLongPressStart: _longStart,
                    onLongPressMoveUpdate: _longMove,
                    onLongPressEnd: _longEnd,
                    onLongPressCancel: _commit,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: TimelineBarsPainter(
                          chart: chart,
                          colors: colors,
                          style: style,
                          selectedId: widget.selectedId,
                          drag: _drag,
                          hoverDay: _hover,
                        ),
                      ),
                    ),
                  ),
                ),
                ..._handles(context),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The round handles on both ends of the selected bar.
  List<Widget> _handles(BuildContext context) {
    final id = widget.selectedId;
    final row = id == null ? null : _rowByKey(id);
    if (row == null || !canResizeBar(row)) {
      return const <Widget>[];
    }
    final l10n = context.l10n;
    final chart = widget.chart;
    return <Widget>[
      Positioned.fill(
        child: ValueListenableBuilder<TimelineDrag?>(
          valueListenable: _drag,
          builder: (context, drag, _) {
            final (x, width) = barBox(chart, row, drag);
            final centre = row.y + row.height / 2;
            Widget at(double edge, TimelineGrab grab, String label) {
              return Positioned(
                left: edge - timelineHandleTarget / 2,
                top: centre - timelineHandleTarget / 2,
                child: TimelineHandle(
                  semanticLabel: label,
                  onStart: () => _startResize(row, grab),
                  onUpdate: _resize,
                  onEnd: _commit,
                ),
              );
            }

            return Stack(
              children: <Widget>[
                at(x, TimelineGrab.start, l10n.timelineDragStart(row.title)),
                at(
                  x + width,
                  TimelineGrab.end,
                  l10n.timelineDragEnd(row.title),
                ),
              ],
            );
          },
        ),
      ),
    ];
  }
}
