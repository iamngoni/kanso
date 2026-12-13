// Kanso — kanso_routes.dart
// Created 2026-10-26.
// Licensed under AGPL-3.0-or-later (see LICENSE).

/// The paths of the app's screens and the names of their parameters.
///
/// Places and searches are written by `BrowseLocation`; this has the rest.
abstract final class KansoRoutes {
  /// `/`: redirects to [notes].
  static const String home = '/';

  /// All Notes.
  static const String notes = '/notes';
  static const String pinned = '/pinned';
  static const String recent = '/recent';
  static const String trash = '/trash';

  /// The canvases, in the list's place.
  static const String canvases = '/canvases';

  /// Tasks, across the notes.
  static const String tasks = '/tasks';

  /// A notebook is `/notebooks/:notebookId`.
  static const String notebooks = '/notebooks';

  /// A tag is `/tags/:tagId`.
  static const String tags = '/tags';

  /// A search is `/search?q=&scope=&in=`.
  static const String search = '/search';

  /// A note opened from a place or a search is that address plus
  /// `/note/:noteId`.
  static const String note = 'note';

  /// The board of a place's notes is that address plus `/board?kind=`.
  static const String board = 'board';

  /// The zero-based source line to focus when opening a task reminder.
  static const String taskLineParameter = 'line';

  /// The zero-based last source line of a range to mark beside
  /// [taskLineParameter]: where a receipt in an Ask answer points.
  static const String lineEndParameter = 'lineEnd';

  /// The UTF-16 body caret for a note opened from a template.
  static const String madeCursorParameter = 'cursor';

  /// Whether a newly made note should focus its title.
  static const String madeTitleFirstParameter = 'titleFirst';

  /// A note by its id alone: redirects to the note in All Notes.
  static const String noteById = '/note';

  /// A notebook by its id alone, as a link names it: redirects to
  /// [notebooks].
  static const String notebookById = '/notebook';

  /// Today's daily note, made if it isn't there: `kanso://open/daily`. It
  /// opens the note in All Notes.
  static const String daily = '/daily';

  /// A new voice note made from speech.
  static const String voiceNote = '/voice-note';

  /// A new note in Edit, as the + button makes: `kanso://open/new`. With
  /// `?voice=1` it starts in its text, to dictate into; with `?task=1` it
  /// is the capture sheet in Task mode instead, for one task.
  static const String newNote = '/new';

  /// The parameter of [newNote] that makes it a voice note.
  static const String voiceParameter = 'voice';

  /// The parameter of [newNote] that opens the capture sheet in Task mode.
  static const String taskParameter = 'task';

  /// Ask the notes a question, a page on a phone and sheet on a tablet.
  static const String ask = '/ask';

  /// The parameters of [ask] that limit it to a notebook: its ID and the
  /// name the scope chip shows.
  static const String askBookParameter = 'book';
  static const String askLabelParameter = 'label';

  /// The address of Ask limited to the notebook [id], called [label].
  static String askIn(String id, String label) =>
      '$ask?$askBookParameter=${Uri.encodeQueryComponent(id)}'
      '&$askLabelParameter=${Uri.encodeQueryComponent(label)}';

  /// A notebook's homepage is its address plus `/home`.
  static const String notebookHome = 'home';

  /// The notebook the graph is narrowed to: `/graph?book=`.
  static const String graphBookParameter = 'book';

  /// Agent tasks: the AI proposes changes to notes, the person approves them.
  static const String agentTasks = '/agent-tasks';

  /// The Schedule: the tasks and dated notes of a month.
  static const String schedule = '/schedule';

  /// A notebook's Timeline: `/timeline?book=`.
  static const String timeline = '/timeline';

  /// The parameter of [timeline] that names the notebook.
  static const String timelineBookParameter = 'book';

  /// The Timeline of notebook [bookId].
  static String timelineOf(String bookId) => Uri(
    path: timeline,
    queryParameters: <String, String>{timelineBookParameter: bookId},
  ).toString();

  /// People & Projects: the pages and the names Kanso suggests pages for.
  static const String people = '/people';

  /// Inbox Triage: a card for each note waiting in the Inbox.
  static const String triage = '/triage';

  /// Review flashcards, with the cards due.
  static const String flashcards = '/flashcards';

  /// Settings > Flashcards.
  static const String flashcardsSettings = '/flashcards/settings';

  /// Draft from notes, with the note IDs as `extra`.
  static const String draft = '/draft';

  /// Settings, a sheet on a tablet and a page on a phone.
  static const String settings = '/settings';

  /// Settings' categories, each a page of its own.
  static const String settingsGeneral = '/settings/general';
  static const String settingsAppearance = '/settings/appearance';
  static const String settingsJournal = '/settings/journal';
  static const String settingsCalendar = '/settings/calendar';
  static const String settingsDiscovery = '/settings/discovery';
  static const String settingsPrivacy = '/settings/privacy';
  static const String settingsAbout = '/settings/about';
  static const String settingsAi = '/settings/ai';
  static const String settingsVoice = '/settings/voice';
  static const String settingsInbox = '/settings/inbox';
  static const String settingsPeople = '/settings/people';
  static const String settingsNotebook = '/settings/notebook';
  static const String settingsTheme = '/settings/theme';
  static const String settingsIcons = '/settings/icons';
  static const String settingsFonts = '/settings/fonts';
  static const String settingsIconThemes = '/settings/icon-themes';
  static const String settingsLicences = '/settings/licences';
  static const String settingsCrashReports = '/settings/crash-reports';
  static const String settingsBackups = '/settings/backups';

  /// My feedback: the reports sent from the app and where each stands.
  static const String settingsFeedback = '/settings/feedback';

  /// Send feedback: the page a report is written on.
  static const String settingsFeedbackNew = '/settings/feedback/new';

  /// Shared with you, the notes other people shared with this account: a
  /// sheet on a tablet and a page on a phone, like Settings.
  static const String shared = '/shared';

  /// Join with a link, inside [shared].
  static const String sharedJoin = '/shared/join';

  /// Import notes, in the same shell as Settings. With `path` it reads that
  /// file or folder instead of asking for one (see [importFile]).
  static const String import = '/import';

  /// The query parameter that gives the file or folder to import.
  static const String importPathParameter = 'path';

  /// The query parameter that says which source the file is (one of the
  /// names `import_sources` lists), when that is known.
  static const String importKindParameter = 'kind';

  /// The address that imports the file or folder at [path] (a readable local
  /// path that stays where it is until the flow ends), as a [kind] when it
  /// is known. With one possible source the flow goes straight to what the
  /// file holds; with several it asks which; with none it says the file is
  /// not an export.
  static String importFile(String path, {String? kind}) {
    return Uri(
      path: import,
      queryParameters: <String, String>{
        importPathParameter: path,
        if (kind != null && kind.isNotEmpty) importKindParameter: kind,
      },
    ).toString();
  }

  /// A note's saved versions: `/history/:noteId`.
  static const String history = '/history';

  /// The open loops found in the notes.
  static const String loops = '/loops';

  /// Overview, Kanso's home: Today and This week.
  static const String overview = '/overview';

  /// `?week=1` opens Overview on This week.
  static const String overviewWeekParameter = 'week';

  /// The morning brief, now Overview's Today; kept so old links still work.
  static const String brief = '/brief';

  /// The weekly review, now Overview's This week; kept so old links still
  /// work.
  static const String review = '/review';

  /// Replace text across the library.
  static const String replace = '/replace';

  /// Record a note from the microphone (issue #38). `?note=<id>` records
  /// into that note; without it the recording makes a new one.
  static const String record = '/record';

  /// The parameter of [record] that names the note to record into.
  static const String recordNoteParameter = 'note';

  /// The linked-note graph, optionally centered on a note.
  static const String graph = '/graph';

  /// Opens the graph around [noteId].
  static String graphLocal(String noteId) => Uri(
    path: graph,
    queryParameters: <String, String>{'center': noteId, 'hops': '2'},
  ).toString();

  /// Settings › Account: the signed-in account's page.
  static const String settingsAccount = '/settings/account';

  /// Signing in and making an account.
  static const String settingsSignIn = '/settings/account/sign-in';

  /// Opening the notes of an account that is signed in on a phone with no
  /// key for them yet.
  static const String settingsUnlock = '/settings/account/unlock';

  /// Getting into an account with its recovery key.
  static const String settingsRecover = '/settings/account/recover';

  /// The recovery key to write down.
  static const String settingsRecoveryKey = '/settings/account/recovery-key';

  /// The design gallery: in the development environment only.
  static const String design = '/design';

  /// The query parameter that opens Fonts at its text size section.
  static const String fontsAtParameter = 'at';

  /// The value of [fontsAtParameter] for the text size section.
  static const String fontsAtSize = 'size';

  /// The query parameter that names the server the recovery form is for.
  static const String serverParameter = 'server';

  /// The address of the recovery form, for the account on [server] (the
  /// default server when none is given).
  static String recover({String? server}) {
    if (server == null || server.isEmpty) {
      return settingsRecover;
    }
    return Uri(
      path: settingsRecover,
      queryParameters: <String, String>{serverParameter: server},
    ).toString();
  }

  /// The address of Fonts, opened at the text size section if [atSize].
  static String fonts({bool atSize = false}) =>
      atSize ? '$settingsFonts?$fontsAtParameter=$fontsAtSize' : settingsFonts;
}
