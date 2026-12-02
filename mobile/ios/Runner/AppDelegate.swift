import AVFoundation
import Flutter
import UIKit
import UserNotifications
import WidgetKit
import kanso_background
import kanso_push

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// The Record screen holds the session in play-and-record, between
  /// `prepare` and `release`. Playing a note's recording meanwhile keeps
  /// that category: switching to playback would cut the microphone off
  /// mid-recording. Touched only on the main queue.
  private var recordingSessionActive = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The background sync's handler must be registered before launch finishes.
    KansoBackground.register()
    // A silent push launches the app, often without Dart; run the same
    // bounded native sync the background task uses and answer the OS.
    KansoPush.onWake = { done in
      Task {
        let code = await KansoBackgroundSync.run(
          budget: KansoBackgroundSync.refreshBudget)
        done(code >= 0 ? .newData : .failed)
      }
    }
    CrashDiagnostics.shared.start()
    LibraryWriteGrace.shared.start()
    // Keep any voice note a killed process left behind.
    DispatchQueue.global(qos: .utility).async {
      VoiceCaptureController.shared.sweepStalePartials()
    }
    let launched = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    UNUserNotificationCenter.current().delegate = self
    return launched
  }

  /// A reminder may be shown while Kanso is in front; other notifications
  /// keep Flutter's existing handling.
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if KansoReminders.shared.isReminder(notification) {
      completionHandler([.banner, .sound, .list])
    } else {
      super.userNotificationCenter(
        center,
        willPresent: notification,
        withCompletionHandler: completionHandler
      )
    }
  }

  /// A reminder tap or action is answered once by the reminder coordinator.
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if KansoReminders.shared.isReminder(response.notification) {
      KansoReminders.shared.respond(to: response, done: completionHandler)
    } else {
      super.userNotificationCenter(
        center,
        didReceive: response,
        withCompletionHandler: completionHandler
      )
    }
  }

  // A silent push wakes the app to sync, launching it in the background if
  // it isn't running. `KansoPush.receive` calls `KansoPush.onWake` and answers
  // the OS within 25 seconds whatever happens.
  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    KansoPush.receive(completionHandler)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KansoCrashDiagnostics") {
      CrashDiagnostics.shared.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KansoReminders") {
      KansoReminders.shared.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KansoCalendar") {
      KansoCalendar.shared.register(messenger: registrar.messenger())
    }
    registerWidgetChannel(engineBridge.pluginRegistry)
    registerRecordingChannel(engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KansoFiles") {
      KansoFiles.shared.register(with: registrar.messenger())
    }
    // `app.kanso/windows`: a note in a window of its own (NoteWindows.swift).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KansoNoteWindows") {
      NoteWindows.shared.registerMain(messenger: registrar.messenger())
    }
  }

  /// `app.kanso.kanso/widgets`: the app asks for the home-screen widgets to
  /// be drawn again once it has written their colors (`widget.json`).
  private func registerWidgetChannel(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "KansoWidgets") else { return }
    let channel = FlutterMethodChannel(
      name: "app.kanso.kanso/widgets", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "reload" else {
        result(FlutterMethodNotImplemented)
        return
      }
      WidgetCenter.shared.reloadAllTimelines()
      result(nil)
    }
  }

  /// `app.kanso.kanso/recording`: the audio session for the Record screen
  /// (issue #38). The recorder is the Rust core's (cpal), which neither asks
  /// for the microphone nor sets a category; the default one (solo ambient)
  /// has no input. `prepare` asks once, then sets play-and-record and
  /// activates it, so recording also goes on in the background (the
  /// `audio` background mode). `playback` sets the playback category for a
  /// recording in a note. `release` gives the audio back.
  private func registerRecordingChannel(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "KansoRecording") else { return }
    let channel = FlutterMethodChannel(
      name: "app.kanso.kanso/recording", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "prepare":
        AVAudioApplication.requestRecordPermission { granted in
          DispatchQueue.main.async {
            guard granted else {
              result(false)
              return
            }
            do {
              let session = AVAudioSession.sharedInstance()
              try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
              try session.setActive(true)
              self.recordingSessionActive = true
              result(true)
            } catch {
              result(false)
            }
          }
        }
      case "playback":
        // A recording in a note plays (issue #38, step 5): the playback
        // category, so it is heard with the ringer switch off, as a voice
        // memo is.
        if self.recordingSessionActive {
          // Play-and-record already plays (to the speaker), and the
          // recording goes on.
          result(true)
          return
        }
        do {
          let session = AVAudioSession.sharedInstance()
          try session.setCategory(.playback, mode: .spokenAudio)
          try session.setActive(true)
          result(true)
        } catch {
          result(false)
        }
      case "release":
        self.recordingSessionActive = false
        try? AVAudioSession.sharedInstance().setActive(
          false, options: .notifyOthersOnDeactivation)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// A note's own window is a scene with its own configuration; every other
  /// scene is the main window's.
  override func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    let name =
      NoteWindows.isNoteScene(session: connectingSceneSession, options: options)
      ? NoteWindows.configurationName : "flutter"
    return UISceneConfiguration(name: name, sessionRole: connectingSceneSession.role)
  }
}

/// Gives a save or sync that is still writing the library time to finish
/// when the app leaves the screen.
///
/// The library is in the App Group's container. iOS kills an app that is
/// suspended while it holds a lock on a file there (`0xdead10cc`, reported
/// from 0.9.4 to 0.10.13): leaving the screen flushes the editor and ends
/// the sync, and those writes were still holding SQLite's lock when the app
/// was suspended a moment later. Asking for background time keeps the app
/// running until they are done; the time is given back after
/// [LibraryWriteGrace.seconds], on coming back, or when iOS says it is up.
final class LibraryWriteGrace {
  static let shared = LibraryWriteGrace()

  /// Long enough for a flush and the end of a sync, well inside the time
  /// iOS gives an app that asks.
  static let seconds: TimeInterval = 8

  private var task: UIBackgroundTaskIdentifier = .invalid
  private var release: DispatchWorkItem?

  func start() {
    let center = NotificationCenter.default
    center.addObserver(
      forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.begin() }
    center.addObserver(
      forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.end() }
  }

  /// Called on the main queue.
  private func begin() {
    end()
    task = UIApplication.shared.beginBackgroundTask(withName: "Kanso library writes") {
      [weak self] in self?.end()
    }
    let item = DispatchWorkItem { [weak self] in self?.end() }
    release = item
    DispatchQueue.main.asyncAfter(deadline: .now() + Self.seconds, execute: item)
  }

  /// Called on the main queue.
  private func end() {
    release?.cancel()
    release = nil
    if task != .invalid {
      UIApplication.shared.endBackgroundTask(task)
      task = .invalid
    }
  }
}
