import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The app's name, shown as its title.
  ///
  /// In en, this message translates to:
  /// **'Kanso'**
  String get appName;

  /// The library row that lists every note.
  ///
  /// In en, this message translates to:
  /// **'All Notes'**
  String get libraryAllNotes;

  /// The library row for note templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get libraryTemplates;

  /// The library row for pinned notes, and the list's group of them.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get libraryPinned;

  /// The library row for recently opened notes.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get libraryRecent;

  /// The label above the list of notebooks.
  ///
  /// In en, this message translates to:
  /// **'Notebooks'**
  String get libraryNotebooks;

  /// The label above the list of tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get libraryTags;

  /// The library row for deleted notes.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get libraryTrash;

  /// What the settings button does.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// What the button that opens the library does.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get openLibrary;

  /// The hint in an empty search field.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get searchHint;

  /// What the clear button of a search field does.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Leaves the search.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get searchCancel;

  /// A search filter: everything.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchFilterAll;

  /// A search filter: only note titles.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get searchFilterTitles;

  /// A search filter: only tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get searchFilterTags;

  /// A search filter: the open notebook only.
  ///
  /// In en, this message translates to:
  /// **'This notebook'**
  String get searchFilterNotebook;

  /// How many notes match a search.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResultCount(int count);

  /// Notes found by semantic similarity to the search words.
  ///
  /// In en, this message translates to:
  /// **'Found by meaning'**
  String get searchMeaningTitle;

  /// How many notes a list holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note} other{{count} notes}}'**
  String noteListCount(int count);

  /// What the more button of the note list does.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get noteListMore;

  /// Goes back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get noteBack;

  /// Goes forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get noteForward;

  /// Opens search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get noteSearch;

  /// Shows the note rendered.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get notePreview;

  /// Shows the note as text to edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get noteEdit;

  /// Shows the note as text to edit, drawn in place: headings larger and the Markdown marks hidden off the line being edited.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get noteLive;

  /// Shows the note's details.
  ///
  /// In en, this message translates to:
  /// **'Note info'**
  String get noteInfo;

  /// Opens the menu of what can be done with the open note.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get noteMenu;

  /// Shows the open note in a window of its own, beside the app. The desktop's label.
  ///
  /// In en, this message translates to:
  /// **'Open in New Window'**
  String get noteOpenInNewWindow;

  /// What the window list and the app switcher call the window of a locked note, whose title is kept out of them.
  ///
  /// In en, this message translates to:
  /// **'Locked note'**
  String get noteWindowLockedTitle;

  /// The banner of a note window whose note was moved to the trash.
  ///
  /// In en, this message translates to:
  /// **'This note is in the trash.'**
  String get noteWindowInTrash;

  /// Makes a new note, from a note's own window: it is made in the main window.
  ///
  /// In en, this message translates to:
  /// **'New Note'**
  String get noteWindowNewNote;

  /// Searches all notes, from a note's own window: the search opens in the main window.
  ///
  /// In en, this message translates to:
  /// **'Search All Notes'**
  String get noteWindowSearch;

  /// Closes a note's own window; the note is saved and the app goes on.
  ///
  /// In en, this message translates to:
  /// **'Close Window'**
  String get noteWindowClose;

  /// Takes the note out of the trash, from the banner.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get noteWindowRestore;

  /// Explains how to enable related notes from a note's info sheet.
  ///
  /// In en, this message translates to:
  /// **'Turn on Related notes in Settings to see notes about the same things.'**
  String get noteRelatedTurnOn;

  /// The related notes section in the note information sheet.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get noteRelatedTitle;

  /// An enabled related notes section has no suggestions.
  ///
  /// In en, this message translates to:
  /// **'No related notes yet.'**
  String get noteRelatedEmpty;

  /// Suggested tags and a nearly duplicate note for this note.
  ///
  /// In en, this message translates to:
  /// **'What the meaning says'**
  String get noteMeaning;

  /// Names a note that is probably a duplicate.
  ///
  /// In en, this message translates to:
  /// **'Nearly the same as {title} — {percent}%'**
  String noteMeaningTwin(String title, int percent);

  /// Dismisses the suggested duplicate note.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get noteMeaningDismiss;

  /// Merges the suggested duplicate into the open note.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get noteMeaningMerge;

  /// Asks before merging two notes.
  ///
  /// In en, this message translates to:
  /// **'Merge notes?'**
  String get noteMeaningMergeTitle;

  /// Explains what happens to the other note when merged.
  ///
  /// In en, this message translates to:
  /// **'{title} will go to the trash. Its contents are kept in this note.'**
  String noteMeaningMergeWarning(String title);

  /// Cancels a dialog or action.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// The linked notes graph screen and library entry.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get graphTitle;

  /// Opens the graph around this note.
  ///
  /// In en, this message translates to:
  /// **'Local graph'**
  String get graphLocal;

  /// Shows the whole library graph.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get graphFilterAll;

  /// Filters the graph by notebook.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get graphFilterNotebook;

  /// Filters the graph by tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get graphFilterTag;

  /// Heading of the sheet that chooses what the graph covers.
  ///
  /// In en, this message translates to:
  /// **'Show the graph of'**
  String get graphFilterTitle;

  /// Heading over the notebooks a graph can be limited to.
  ///
  /// In en, this message translates to:
  /// **'Notebooks'**
  String get graphFilterNotebooks;

  /// Heading over the tags a graph can be limited to.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get graphFilterTags;

  /// The graph contains no linked notes.
  ///
  /// In en, this message translates to:
  /// **'No linked notes to show.'**
  String get graphEmpty;

  /// Explains that the graph could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the graph.'**
  String get graphFailed;

  /// Accessible label for the graph fit-to-content control.
  ///
  /// In en, this message translates to:
  /// **'Fit graph to view'**
  String get graphFit;

  /// Accessible label for the graph zoom-in control.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get graphZoomIn;

  /// Accessible label for the graph zoom-out control.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get graphZoomOut;

  /// The label of when a note was made.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get noteMetaCreated;

  /// The label of when a note last changed.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get noteMetaUpdated;

  /// A note's status: in progress.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// A note's status: paused.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get statusOnHold;

  /// A note's status: done.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// A note's status: given up.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get statusDropped;

  /// The collapsed row of a note's properties, with how many it has.
  ///
  /// In en, this message translates to:
  /// **'Properties · {count}'**
  String editProperties(int count);

  /// A keyboard shortcut that starts a heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get accessoryHeading;

  /// A keyboard shortcut that starts a list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get accessoryList;

  /// A keyboard shortcut that starts a task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get accessoryTask;

  /// A keyboard shortcut that makes text bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get accessoryBold;

  /// A keyboard shortcut that makes a link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get accessoryLink;

  /// A keyboard shortcut that adds an image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get accessoryImage;

  /// A keyboard shortcut that starts a link to another note.
  ///
  /// In en, this message translates to:
  /// **'Link to a note'**
  String get accessoryWikiLink;

  /// A keyboard shortcut that indents a line.
  ///
  /// In en, this message translates to:
  /// **'Indent'**
  String get accessoryIndent;

  /// A keyboard shortcut that outdents a line.
  ///
  /// In en, this message translates to:
  /// **'Outdent'**
  String get accessoryOutdent;

  /// What the undo key of the keyboard bar does when it is held, for a screen reader's list of actions.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get accessoryRedo;

  /// A keyboard shortcut that undoes the last change.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get accessoryUndo;

  /// The title of the settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Closes a page.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settingsClose;

  /// Settings: the row and page title of the category with the daily note template, task reminders and the brief and review.
  ///
  /// In en, this message translates to:
  /// **'Daily notes and reminders'**
  String get settingsJournal;

  /// Settings: system calendars shown in Overview.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get settingsCalendar;

  /// Before the operating system permission prompt for calendar access.
  ///
  /// In en, this message translates to:
  /// **'Show your calendar on Overview?'**
  String get calendarPermissionTitle;

  /// Explains the read-only system-calendar permission before asking the OS.
  ///
  /// In en, this message translates to:
  /// **'Kanso reads your events to list today\'s meetings and link them to your notes. It never changes your calendar, and events stay on this device.'**
  String get calendarPermissionCopy;

  /// Confirms that the person wants to request system-calendar permission.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get calendarAllowAccess;

  /// Privacy note beneath the system calendar switches.
  ///
  /// In en, this message translates to:
  /// **'Selected calendars are read-only. Events stay on this device and are never sent to Kanso\'s servers.'**
  String get calendarPrivacyCopy;

  /// Connects the calendars configured on this device.
  ///
  /// In en, this message translates to:
  /// **'Choose system calendars'**
  String get calendarConnect;

  /// Empty state when the operating system returns no calendars.
  ///
  /// In en, this message translates to:
  /// **'No visible calendars are configured on this device.'**
  String get calendarNoCalendars;

  /// Settings section with one switch per system calendar.
  ///
  /// In en, this message translates to:
  /// **'System calendars'**
  String get calendarSources;

  /// Settings: the row and page title of the category with crash reports, device backups and locked notes.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get settingsPrivacySecurity;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// The notebook new notes go to.
  ///
  /// In en, this message translates to:
  /// **'Default notebook'**
  String get settingsDefaultNotebook;

  /// The choice of the first notebook in the library as the one new notes go to.
  ///
  /// In en, this message translates to:
  /// **'First notebook'**
  String get defaultNotebookFirst;

  /// The note under the notebooks that can be the default one.
  ///
  /// In en, this message translates to:
  /// **'New notes go here, except those made from a notebook\'s own list. A locked notebook can\'t be chosen.'**
  String get defaultNotebookFooter;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// The colour theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// The size of text in notes.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// The size of labels, menus and other interface text.
  ///
  /// In en, this message translates to:
  /// **'Interface text size'**
  String get settingsInterfaceTextSize;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get settingsSync;

  /// The section of settings for related notes and image text recognition.
  ///
  /// In en, this message translates to:
  /// **'Discovery'**
  String get settingsDiscovery;

  /// Enables notes about the same things as the open note.
  ///
  /// In en, this message translates to:
  /// **'Related notes'**
  String get discoveryRelated;

  /// Explains local related note suggestions and the first download.
  ///
  /// In en, this message translates to:
  /// **'Lists notes about the same things as the open one, beside it. Turning this on downloads a small language model (about 30 MB) once. It runs on this device: nothing about your notes is sent anywhere.'**
  String get discoveryRelatedDetail;

  /// Retries downloading or indexing the related notes model.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get discoveryTryAgain;

  /// Enables local text recognition for attached pictures.
  ///
  /// In en, this message translates to:
  /// **'Search text in images'**
  String get discoverySearchImages;

  /// Explains local OCR and that its text syncs with its picture.
  ///
  /// In en, this message translates to:
  /// **'Reads the words in pictures you attach, on this device, so search finds the notes they\'re in. The words sync with the picture.'**
  String get discoverySearchImagesDetail;

  /// Shows how many pictures remain in the on-device OCR queue.
  ///
  /// In en, this message translates to:
  /// **'Reading images… {count} to go.'**
  String discoveryReadingImages(int count);

  /// Enables a pill above the keyboard that offers past notes about the paragraph being written.
  ///
  /// In en, this message translates to:
  /// **'Related notes while writing'**
  String get discoveryResurface;

  /// Explains the pill of related notes above the keyboard.
  ///
  /// In en, this message translates to:
  /// **'After you pause, a small pill offers up to three past notes about the paragraph you are writing. It works on this device: nothing about your notes is sent anywhere.'**
  String get discoveryResurfaceDetail;

  /// Chooses how alike a past note must be to the writing to be offered.
  ///
  /// In en, this message translates to:
  /// **'How close'**
  String get discoveryCloseness;

  /// Offers fewer, nearer notes.
  ///
  /// In en, this message translates to:
  /// **'Closer'**
  String get discoveryClosenessCloser;

  /// Offers notes of ordinary closeness.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get discoveryClosenessDefault;

  /// Offers more, looser notes.
  ///
  /// In en, this message translates to:
  /// **'Looser'**
  String get discoveryClosenessLooser;

  /// Enables listing notes written on a daily note's date in earlier years.
  ///
  /// In en, this message translates to:
  /// **'Show “On this day” on daily notes'**
  String get discoveryOnThisDay;

  /// Explains On this day.
  ///
  /// In en, this message translates to:
  /// **'A daily note lists up to three notes written on its date in earlier years. It needs no language model.'**
  String get discoveryOnThisDayDetail;

  /// The pill above the keyboard: how many past notes are about the paragraph being written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 related} other{{count} related}}'**
  String resurfacePill(int count);

  /// The section of the related notes sheet with notes about the paragraph being written.
  ///
  /// In en, this message translates to:
  /// **'About this paragraph'**
  String get resurfaceAboutParagraph;

  /// The section of the related notes sheet with notes about the whole note.
  ///
  /// In en, this message translates to:
  /// **'About this note'**
  String get resurfaceAboutNote;

  /// The section of the related notes sheet with notes written on this date in earlier years.
  ///
  /// In en, this message translates to:
  /// **'On this day'**
  String get resurfaceOnThisDay;

  /// Puts a link to the past note at the caret.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get resurfaceLink;

  /// Keeps the past note from being offered for this note again.
  ///
  /// In en, this message translates to:
  /// **'Not related'**
  String get resurfaceNotRelated;

  /// A past note's notebook and when it was written, as 'Home · March 2024'.
  ///
  /// In en, this message translates to:
  /// **'{notebook} · {when}'**
  String resurfaceNoteMeta(String notebook, String when);

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// The app's version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// Opens Kanso's website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get settingsWebsite;

  /// Opens what changed in each version of Kanso, on the website.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get settingsReleaseNotes;

  /// Opens Kanso's help page on the website.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// Opens the app's page in the App Store (or Google Play) to write a review.
  ///
  /// In en, this message translates to:
  /// **'Rate Kanso Pocket'**
  String get settingsRate;

  /// Opens the licences of what Kanso is made of.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get settingsLicences;

  /// The title of the theme page.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themesTitle;

  /// A badge on a theme that comes with Kanso.
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get themesBadgeBuiltIn;

  /// Marks the theme in use.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get themesCurrent;

  /// The title of the card shown in place of a locked note.
  ///
  /// In en, this message translates to:
  /// **'This note is locked'**
  String get lockedTitle;

  /// The title of the card shown when the session ended.
  ///
  /// In en, this message translates to:
  /// **'Signed out on this device'**
  String get errorSignedOutTitle;

  /// Says what happened and that no notes are lost.
  ///
  /// In en, this message translates to:
  /// **'Your session on this device ended. Sign in again to keep syncing; your notes stay here.'**
  String get errorSignedOutMessage;

  /// Starts signing in again.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get errorSignInAgain;

  /// Dismisses the card.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get errorNotNow;

  /// The title of the page that lists the mock screens.
  ///
  /// In en, this message translates to:
  /// **'Design proposal'**
  String get designGalleryTitle;

  /// Explains the page that lists the mock screens.
  ///
  /// In en, this message translates to:
  /// **'Static screens for review. Nothing here saves or syncs.'**
  String get designGalleryIntro;

  /// The group of mock screens drawn for a phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get designGalleryPhone;

  /// The group of mock screens drawn for a tablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get designGalleryTablet;

  /// Follow the device's light or dark setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// Always light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// Always dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// The name of a mock screen.
  ///
  /// In en, this message translates to:
  /// **'Error card'**
  String get screenError;

  /// The heading in a theme's sample Markdown; the # mark is added.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get themesSampleHeading;

  /// A line of a theme's sample Markdown with bold and italic text.
  ///
  /// In en, this message translates to:
  /// **'Some **bold** and *italic*'**
  String get themesSampleLine;

  /// A line of a theme's sample Markdown with code and a link.
  ///
  /// In en, this message translates to:
  /// **'`code`, [a link](url)'**
  String get themesSampleCode;

  /// The quote in a theme's sample Markdown; the > mark is added.
  ///
  /// In en, this message translates to:
  /// **'a quote'**
  String get themesSampleQuote;

  /// A badge on a theme from the person's own folder.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get themesBadgeYours;

  /// A badge on a theme installed from the gallery.
  ///
  /// In en, this message translates to:
  /// **'From the gallery'**
  String get themesBadgeGallery;

  /// A card that uses the interface theme for the editor or preview.
  ///
  /// In en, this message translates to:
  /// **'Same as theme'**
  String get themesSameAsTheme;

  /// The interface theme section of the theme picker.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themesSectionTheme;

  /// The Markdown and code colour section of the theme picker.
  ///
  /// In en, this message translates to:
  /// **'Editor syntax'**
  String get themesSectionSyntax;

  /// The rendered note colour section of the theme picker.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get themesSectionPreview;

  /// Explains what the Theme cards colour.
  ///
  /// In en, this message translates to:
  /// **'Colors the sidebar, the note list, menus and every control.'**
  String get themesSectionThemeDetail;

  /// Explains what the Editor syntax cards colour.
  ///
  /// In en, this message translates to:
  /// **'Markdown and code in the editor.'**
  String get themesSectionSyntaxDetail;

  /// Explains what the Preview cards colour.
  ///
  /// In en, this message translates to:
  /// **'A note after it is rendered.'**
  String get themesSectionPreviewDetail;

  /// The first word in the note preview's sample line.
  ///
  /// In en, this message translates to:
  /// **'Some'**
  String get themesThumbSome;

  /// The bold words in the note preview's sample line.
  ///
  /// In en, this message translates to:
  /// **'bold,'**
  String get themesThumbBoldComma;

  /// The linked words in the note preview's sample line.
  ///
  /// In en, this message translates to:
  /// **'a link,'**
  String get themesThumbLinkComma;

  /// The inline code in a theme preview.
  ///
  /// In en, this message translates to:
  /// **'code'**
  String get themesThumbInlineCode;

  /// The bold word in the syntax preview.
  ///
  /// In en, this message translates to:
  /// **'bold'**
  String get themesThumbBold;

  /// The word between bold and italic words in the syntax preview.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get themesThumbAnd;

  /// The italic word in the syntax preview.
  ///
  /// In en, this message translates to:
  /// **'italic'**
  String get themesThumbItalic;

  /// The linked word in the syntax preview.
  ///
  /// In en, this message translates to:
  /// **'link'**
  String get themesThumbLink;

  /// The checked task in the syntax preview.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get themesThumbDone;

  /// The settings row that opens the fonts of notes.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get settingsFonts;

  /// The settings row that opens the icon themes.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get settingsIcons;

  /// The settings row that opens the page for installed icon themes.
  ///
  /// In en, this message translates to:
  /// **'Icon themes'**
  String get settingsIconThemes;

  /// The title of the page where the icon theme is chosen.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get iconsTitle;

  /// Explains the icon themes, under the list.
  ///
  /// In en, this message translates to:
  /// **'The icon themes of the desktop app. Choosing one changes every icon at once; an icon a theme doesn’t draw stays Kanso’s own.'**
  String get iconsFooter;

  /// Who made an icon theme and under which licence, when both are known.
  ///
  /// In en, this message translates to:
  /// **'{author}, {license}'**
  String iconsCredit(String author, String license);

  /// Says to a screen reader what a row of sample icons shows.
  ///
  /// In en, this message translates to:
  /// **'Icons in {name}'**
  String iconsPreview(String name);

  /// Says to a screen reader that the icon themes are being read.
  ///
  /// In en, this message translates to:
  /// **'Loading icon themes'**
  String get iconsLoading;

  /// The title of the card shown when the icon themes could not be read.
  ///
  /// In en, this message translates to:
  /// **'The icon themes didn’t load'**
  String get iconsFailedTitle;

  /// The message of the card shown when the icon themes could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the icon themes. Try again.'**
  String get iconsFailedMessage;

  /// The title of the card shown when there are no icon themes to choose from.
  ///
  /// In en, this message translates to:
  /// **'No icon themes'**
  String get iconsEmptyTitle;

  /// The message of the card shown when there are no icon themes to choose from.
  ///
  /// In en, this message translates to:
  /// **'Kanso’s own icons are in use.'**
  String get iconsEmptyMessage;

  /// Goes back to the page before.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get settingsBack;

  /// The title of the page where the fonts of notes are chosen.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get fontsTitle;

  /// The section for downloading a font from Google Fonts.
  ///
  /// In en, this message translates to:
  /// **'Google Fonts'**
  String get googleFontSection;

  /// Explains Google Font download and offline cache behavior.
  ///
  /// In en, this message translates to:
  /// **'Enter a family from Google Fonts. Once downloaded it is used for writing and reading, shows up in every font list above, and works offline.'**
  String get googleFontFooter;

  /// Example Google Fonts family name.
  ///
  /// In en, this message translates to:
  /// **'A family, like Lora'**
  String get googleFontHint;

  /// Downloads a Google Font, uses it for notes and adds it to the font lists.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get googleFontDownload;

  /// Progress label while a Google Font is downloaded or loaded.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get googleFontLoading;

  /// Offline feedback for Google Font download.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Connect to download this font; saved fonts remain available offline.'**
  String get googleFontOffline;

  /// Failure feedback for Google Font download.
  ///
  /// In en, this message translates to:
  /// **'This font could not be loaded. Check the family name and try again.'**
  String get googleFontFailed;

  /// The section of fonts for the app's menus, lists and labels.
  ///
  /// In en, this message translates to:
  /// **'Interface font'**
  String get fontsInterfaceSection;

  /// Explains the interface font.
  ///
  /// In en, this message translates to:
  /// **'The font of menus, lists, labels and buttons.'**
  String get fontsInterfaceFooter;

  /// The section of fonts to write in.
  ///
  /// In en, this message translates to:
  /// **'Editor font'**
  String get fontsEditorSection;

  /// Explains the editor font.
  ///
  /// In en, this message translates to:
  /// **'The font you write in.'**
  String get fontsEditorFooter;

  /// The section of fonts to read notes in.
  ///
  /// In en, this message translates to:
  /// **'Preview font'**
  String get fontsPreviewSection;

  /// Explains the preview font.
  ///
  /// In en, this message translates to:
  /// **'The font a note is read in.'**
  String get fontsPreviewFooter;

  /// The setting for the size of rendered note text.
  ///
  /// In en, this message translates to:
  /// **'Preview text size'**
  String get fontsPreviewTextSizeSection;

  /// Explains that preview text size is set apart from editor text size.
  ///
  /// In en, this message translates to:
  /// **'The preview’s text, in Split and Preview.'**
  String get fontsPreviewTextSizeFooter;

  /// The section of fonts for code.
  ///
  /// In en, this message translates to:
  /// **'Code font'**
  String get fontsCodeSection;

  /// Explains the code font.
  ///
  /// In en, this message translates to:
  /// **'Used for code in notes and in theme previews.'**
  String get fontsCodeFooter;

  /// The choice that uses the font of the device, not one of Kanso’s.
  ///
  /// In en, this message translates to:
  /// **'System — your device’s font'**
  String get fontsSystemName;

  /// The short name of the device’s own font, for a summary.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get fontsSystemShort;

  /// Says which font the device’s own font is on each platform.
  ///
  /// In en, this message translates to:
  /// **'San Francisco on iOS, Roboto on Android'**
  String get fontsSystemSample;

  /// A short line shown in each font so it can be judged.
  ///
  /// In en, this message translates to:
  /// **'Calm notes, clearly written'**
  String get fontsSampleText;

  /// A short line of code shown in each code font.
  ///
  /// In en, this message translates to:
  /// **'let note = merge(a, b);'**
  String get fontsSampleCode;

  /// The section that sets how large labels, menus and other interface text are.
  ///
  /// In en, this message translates to:
  /// **'Interface text size'**
  String get fontsInterfaceTextSizeSection;

  /// Explains that interface text size is separate from note text size.
  ///
  /// In en, this message translates to:
  /// **'Changes labels, menus, buttons and the rest of Kanso. Notes keep their own text sizes.'**
  String get fontsInterfaceTextSizeFooter;

  /// A short interface line that shows the chosen interface text size.
  ///
  /// In en, this message translates to:
  /// **'Notebooks · Search · Tasks · Settings'**
  String get fontsInterfaceTextSizeSample;

  /// The accessible name of the adjustable interface text size control.
  ///
  /// In en, this message translates to:
  /// **'Interface text size'**
  String get interfaceTextSizeControlLabel;

  /// The accessible name of the button that reduces interface text size.
  ///
  /// In en, this message translates to:
  /// **'Decrease interface text size'**
  String get interfaceTextSizeDecrease;

  /// The accessible name of the button that increases interface text size.
  ///
  /// In en, this message translates to:
  /// **'Increase interface text size'**
  String get interfaceTextSizeIncrease;

  /// The section that sets how large the text of notes is.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get fontsTextSizeSection;

  /// Explains the text size.
  ///
  /// In en, this message translates to:
  /// **'Changes the text of notes only. The rest of Kanso follows your device’s text size.'**
  String get fontsTextSizeFooter;

  /// A paragraph that shows the chosen text size.
  ///
  /// In en, this message translates to:
  /// **'Calm software says less and remembers more. Every device keeps a full copy of your notes, and a change is merged on the others.'**
  String get fontsTextSizeSample;

  /// The note text scale as a percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String textSizePercent(int percent);

  /// The accessible name of the adjustable note text size control.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeControlLabel;

  /// The accessible name of the button that reduces note text size.
  ///
  /// In en, this message translates to:
  /// **'Decrease text size'**
  String get textSizeDecrease;

  /// The accessible name of the button that increases note text size.
  ///
  /// In en, this message translates to:
  /// **'Increase text size'**
  String get textSizeIncrease;

  /// What the empty title field of a note being edited says.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get editorTitleHint;

  /// Says a note was changed elsewhere while it was being edited.
  ///
  /// In en, this message translates to:
  /// **'This note was changed elsewhere while you were editing. The version you don\'t keep stays in its history.'**
  String get editorChangedMessage;

  /// Keeps the text typed here over a change made elsewhere.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get editorKeepMine;

  /// Takes a change made elsewhere over the text typed here.
  ///
  /// In en, this message translates to:
  /// **'Use theirs'**
  String get editorUseTheirs;

  /// Says a note was deleted elsewhere while it was being edited.
  ///
  /// In en, this message translates to:
  /// **'This note was deleted elsewhere while you were editing.'**
  String get editorDeletedMessage;

  /// Keeps a note that was deleted elsewhere, by saving it again.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get editorKeepIt;

  /// Lets go of a note that was deleted elsewhere.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editorDiscard;

  /// Says that saving a note failed.
  ///
  /// In en, this message translates to:
  /// **'Your changes aren\'t saved yet.'**
  String get editorSaveFailed;

  /// What a screen reader says while a note is opened for editing.
  ///
  /// In en, this message translates to:
  /// **'Opening the note'**
  String get editorOpeningLabel;

  /// Adds a property to the note.
  ///
  /// In en, this message translates to:
  /// **'Add property'**
  String get propertiesAdd;

  /// The hint of the field for the name of a new property.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get propertiesName;

  /// The hint of the field for the value of a property.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get propertiesValue;

  /// Removes a property from the note; for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String propertiesRemove(String name);

  /// Adds the property that was just named.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get propertiesConfirmAdd;

  /// Gives up on adding a property.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get propertiesCancelAdd;

  /// Says that a property of the note could not be set.
  ///
  /// In en, this message translates to:
  /// **'That property couldn\'t be set.'**
  String get propertiesFailed;

  /// The empty value of a select or person property, which opens its list.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get propertiesChoose;

  /// The empty value of a date property, which opens its calendar.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get propertiesPickDate;

  /// The empty value of a date and time property, which opens its calendar and clock.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get propertiesPickDateTime;

  /// The label of a date and time property's time zone, and the title of the list of zones.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get propertiesPickZone;

  /// The hint of the search field over the list of time zones.
  ///
  /// In en, this message translates to:
  /// **'Search time zones'**
  String get propertiesSearchZones;

  /// The row of a date and time picker that sets the time of day.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get propertiesTime;

  /// Empties a property's value from its picker.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get propertiesClear;

  /// Says that a select property's value is one its notebook no longer lists.
  ///
  /// In en, this message translates to:
  /// **'Not in the notebook\'s list'**
  String get propertiesUnlisted;

  /// Says that a picked value was not written because the note's properties changed under the picker.
  ///
  /// In en, this message translates to:
  /// **'That property changed while you were editing it.'**
  String get propertiesDropped;

  /// Shown when a search over the time zones finds none.
  ///
  /// In en, this message translates to:
  /// **'No time zone matches.'**
  String get propertiesNoZones;

  /// What the row of properties does when it is closed, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Show properties'**
  String get propertiesShow;

  /// What the row of properties does when it is open, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Hide properties'**
  String get propertiesHide;

  /// Names the switch between a rendered note and its text.
  ///
  /// In en, this message translates to:
  /// **'View mode'**
  String get noteModeLabel;

  /// Says to a screen reader that the list of notes is loading.
  ///
  /// In en, this message translates to:
  /// **'Loading notes'**
  String get noteListLoading;

  /// The title of a notebook that has no notes.
  ///
  /// In en, this message translates to:
  /// **'No notes in {notebook} yet'**
  String emptyNotebookTitle(String notebook);

  /// Says what an empty notebook will hold.
  ///
  /// In en, this message translates to:
  /// **'Notes added here will appear in this list.'**
  String get emptyNotebookMessage;

  /// The title of the area where a note is read when none is open.
  ///
  /// In en, this message translates to:
  /// **'No note selected'**
  String get noNoteSelectedTitle;

  /// Says how to open a note.
  ///
  /// In en, this message translates to:
  /// **'Choose a note from the list to read it here.'**
  String get noNoteSelectedMessage;

  /// The library row that opens the gallery of the design proposal; in development builds only.
  ///
  /// In en, this message translates to:
  /// **'Design gallery'**
  String get libraryDesignGallery;

  /// The button that tries a failed reading again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// What a screen reader says while the library's rows are read.
  ///
  /// In en, this message translates to:
  /// **'Loading the library'**
  String get libraryLoading;

  /// The title of the card shown when the notebooks and tags could not be read.
  ///
  /// In en, this message translates to:
  /// **'The library didn\'t load'**
  String get libraryFailedTitle;

  /// The message of the card shown when the notebooks and tags could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the notebooks and tags on this device. Try again.'**
  String get libraryFailedMessage;

  /// Shown under the Notebooks heading when the library has no notebooks.
  ///
  /// In en, this message translates to:
  /// **'No notebooks yet'**
  String get libraryNoNotebooks;

  /// Shown under the Tags heading when no note has a tag.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get libraryNoTags;

  /// A day in a list's header or a row's time: the day it is.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// A day in a list's header or a row's time: the day before.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// What a note with no title is called in a list.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get noteUntitled;

  /// The line of text a locked note's row shows in place of its text.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get noteListLocked;

  /// The title of the card shown when a list of notes could not be read.
  ///
  /// In en, this message translates to:
  /// **'These notes didn\'t load'**
  String get noteListFailedTitle;

  /// The message of the card shown when a list of notes could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the notes on this device. Try again.'**
  String get noteListFailedMessage;

  /// The title shown when the library has no notes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get emptyAllTitle;

  /// What the empty list of all notes says will appear there.
  ///
  /// In en, this message translates to:
  /// **'Notes will appear here.'**
  String get emptyAllMessage;

  /// The title shown when no note is pinned.
  ///
  /// In en, this message translates to:
  /// **'Nothing pinned'**
  String get emptyPinnedTitle;

  /// What the empty list of pinned notes says.
  ///
  /// In en, this message translates to:
  /// **'Pin a note by swiping it, and it will wait here.'**
  String get emptyPinnedMessage;

  /// The title shown when no note was changed lately.
  ///
  /// In en, this message translates to:
  /// **'Nothing recent'**
  String get emptyRecentTitle;

  /// What the empty list of recent notes says.
  ///
  /// In en, this message translates to:
  /// **'Notes you have changed lately will appear here.'**
  String get emptyRecentMessage;

  /// The title shown when the trash has no notes.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty'**
  String get emptyTrashTitle;

  /// What the empty trash says.
  ///
  /// In en, this message translates to:
  /// **'Notes you trash wait here until you move them out.'**
  String get emptyTrashMessage;

  /// The title shown when no note has the tag.
  ///
  /// In en, this message translates to:
  /// **'No notes tagged {tag}'**
  String emptyTagTitle(String tag);

  /// What the empty list of a tag's notes says.
  ///
  /// In en, this message translates to:
  /// **'Notes with this tag will appear in this list.'**
  String get emptyTagMessage;

  /// The title shown when the list's narrowing hides every note.
  ///
  /// In en, this message translates to:
  /// **'No notes match'**
  String get emptyNarrowedTitle;

  /// What the list says when its narrowing hides every note.
  ///
  /// In en, this message translates to:
  /// **'Try another status, or turn off Pinned Only.'**
  String get emptyNarrowedMessage;

  /// The title of the sheet that sorts and narrows a list.
  ///
  /// In en, this message translates to:
  /// **'View options'**
  String get listOptionsTitle;

  /// The heading of the choices of what to sort a list by.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get listOptionsSortBy;

  /// A way to sort a list: by when each note was last changed.
  ///
  /// In en, this message translates to:
  /// **'Date Updated'**
  String get listOptionsDateUpdated;

  /// A way to sort a list: by when each note was made.
  ///
  /// In en, this message translates to:
  /// **'Date Created'**
  String get listOptionsDateCreated;

  /// A way to sort a list: by each note's title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get listOptionsTitleSort;

  /// A direction of a list sorted by date.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get listOptionsNewestFirst;

  /// A direction of a list sorted by date.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get listOptionsOldestFirst;

  /// A direction of a list sorted by title.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get listOptionsAToZ;

  /// A direction of a list sorted by title.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get listOptionsZToA;

  /// The heading of the choices of a status to narrow a list to.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get listOptionsStatus;

  /// The choice that does not narrow a list by status.
  ///
  /// In en, this message translates to:
  /// **'Any Status'**
  String get listOptionsAnyStatus;

  /// The choice that narrows a list to pinned notes.
  ///
  /// In en, this message translates to:
  /// **'Pinned Only'**
  String get listOptionsPinnedOnly;

  /// The button that ends choosing several notes, or closes a sheet.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get noteListDone;

  /// How many notes are chosen.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String noteListSelected(int count);

  /// The action that pins the notes chosen.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get noteListPin;

  /// The action that unpins the notes chosen.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get noteListUnpin;

  /// The action that moves notes to a notebook.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get noteListMove;

  /// The action that moves notes to the trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get noteListTrash;

  /// The title of the sheet that asks which notebook to move notes to.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move 1 note to} other{Move {count} notes to}}'**
  String moveSheetTitle(int count);

  /// The button that closes a sheet without doing what it offers.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get noteListCancel;

  /// The line shown when a change to notes did not happen.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get noteListChangeFailed;

  /// The line shown when notes could not be moved into or out of a locked notebook.
  ///
  /// In en, this message translates to:
  /// **'Locked notebooks can\'t take or give up notes here yet.'**
  String get noteListChangeLocked;

  /// What the add button of the notebooks header does.
  ///
  /// In en, this message translates to:
  /// **'New notebook'**
  String get libraryNewNotebook;

  /// What the sort button of the notebooks header does: it opens the sheet of the orders the notebooks can take.
  ///
  /// In en, this message translates to:
  /// **'Sort notebooks'**
  String get libraryNotebooksSort;

  /// The heading of the choices in the sheet that orders the library's notebooks.
  ///
  /// In en, this message translates to:
  /// **'Sort notebooks by'**
  String get libraryNotebooksSortBy;

  /// A way to order the notebooks: the order they were arranged in, then by name.
  ///
  /// In en, this message translates to:
  /// **'Default order'**
  String get libraryNotebooksSortManual;

  /// A way to order the notebooks: by name, A first.
  ///
  /// In en, this message translates to:
  /// **'Name A to Z'**
  String get libraryNotebooksSortNameAsc;

  /// A way to order the notebooks: by name, Z first.
  ///
  /// In en, this message translates to:
  /// **'Name Z to A'**
  String get libraryNotebooksSortNameDesc;

  /// A way to order the notebooks: the most recently changed first.
  ///
  /// In en, this message translates to:
  /// **'Recently Updated'**
  String get libraryNotebooksSortUpdated;

  /// A way to order the notebooks: the most recently made first.
  ///
  /// In en, this message translates to:
  /// **'Recently Created'**
  String get libraryNotebooksSortCreated;

  /// The title of the sheet that makes a notebook.
  ///
  /// In en, this message translates to:
  /// **'New notebook'**
  String get newNotebookTitle;

  /// The hint, and the label, of the field for a new notebook's name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get newNotebookNameHint;

  /// The button that makes the notebook.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get newNotebookCreate;

  /// The label of the choice of what a new notebook starts as, on the sheet that makes a notebook.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get newNotebookKindLabel;

  /// The line under a starter that can't be chosen because the new notebook is inside a locked notebook, and the error if one is made anyway.
  ///
  /// In en, this message translates to:
  /// **'Starters can\'t be made inside a locked notebook. Make it at the top level, then move it in.'**
  String get newNotebookStarterLocked;

  /// The line shown when a new notebook's name is empty or not accepted.
  ///
  /// In en, this message translates to:
  /// **'Give the notebook a name.'**
  String get newNotebookInvalid;

  /// The line shown when a notebook could not be made.
  ///
  /// In en, this message translates to:
  /// **'The notebook couldn\'t be made. Try again.'**
  String get newNotebookFailed;

  /// What the add button of the note list does.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteListNewNote;

  /// What the add button of the note list does while the list shows the canvases.
  ///
  /// In en, this message translates to:
  /// **'New canvas'**
  String get noteListNewCanvas;

  /// The line shown when a new note was asked for in a notebook that is locked.
  ///
  /// In en, this message translates to:
  /// **'Unlock this notebook to add notes to it.'**
  String get noteListNewNoteLocked;

  /// The line shown when a new note could not be made.
  ///
  /// In en, this message translates to:
  /// **'The note couldn\'t be made. Try again.'**
  String get noteListNewNoteFailed;

  /// The button that closes the line that says a change did not happen.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get noteListDismiss;

  /// The button on the notice that follows a change to notes and takes the change back.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoNoticeUndo;

  /// What a screen reader says while a note is read.
  ///
  /// In en, this message translates to:
  /// **'Loading the note'**
  String get noteLoading;

  /// The title shown when a note that was asked for does not exist.
  ///
  /// In en, this message translates to:
  /// **'This note isn\'t here'**
  String get noteNotFoundTitle;

  /// What the screen of a note that is not there says.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted, or it hasn\'t reached this device yet.'**
  String get noteNotFoundMessage;

  /// The title of the card shown when a note could not be read.
  ///
  /// In en, this message translates to:
  /// **'This note didn\'t load'**
  String get noteFailedTitle;

  /// The message of the card shown when a note could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the note on this device. Try again.'**
  String get noteFailedMessage;

  /// What the card of a locked note says about its text.
  ///
  /// In en, this message translates to:
  /// **'Its text stays sealed. Only its title can be shown here.'**
  String get lockedMessageSealed;

  /// The button of a text field's menu that cuts the selected text.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get menuCut;

  /// The button of a text field's menu that copies the selected text.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get menuCopy;

  /// The button of a text field's menu that pastes what was copied.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get menuPaste;

  /// The button of a text field's menu that selects all of its text.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get menuSelectAll;

  /// The button of the spelling menu that deletes the misspelled word.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get menuDelete;

  /// The button of the editor's menu that opens the link the caret is in.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get menuOpenLink;

  /// What a screen reader says when suggestions for a link or a tag appear: how many, and which one is selected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion} other{{count} suggestions}}, {label} selected'**
  String completionAnnouncement(int count, String label);

  /// The word at the end of the hint above the keyboard that shows the date found in a task; tapping the hint writes it into the task.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get whenHintAction;

  /// What a screen reader says for the hint above the keyboard that shows the date found at the end of a task.
  ///
  /// In en, this message translates to:
  /// **'{date}. Double tap to write this date into the task.'**
  String whenHintSemantics(String date);

  /// The title shown under an empty search.
  ///
  /// In en, this message translates to:
  /// **'Search your notes'**
  String get searchIdleTitle;

  /// What an empty search says it finds.
  ///
  /// In en, this message translates to:
  /// **'Find words in titles and text, or a tag.'**
  String get searchIdleMessage;

  /// The title shown when a search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No notes match'**
  String get searchNoResultsTitle;

  /// What a search that finds nothing says.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched “{query}”. Try fewer or different words.'**
  String searchNoResultsMessage(String query);

  /// The title of the card shown when a search failed.
  ///
  /// In en, this message translates to:
  /// **'The search didn\'t run'**
  String get searchFailedTitle;

  /// The message of the card shown when a search failed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong searching the notes on this device. Try again.'**
  String get searchFailedMessage;

  /// What a screen reader says while the notes are searched.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get searchLoading;

  /// The Theme row's value while the light and the dark theme follow the system: the names of both.
  ///
  /// In en, this message translates to:
  /// **'{light}, {dark}'**
  String settingsThemeBoth(String light, String dark);

  /// The label of the row that shows the state of sync.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get settingsSyncStatus;

  /// The state of sync while no account is signed in.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsSyncOff;

  /// The state of sync when an account is signed in and nothing has been synced yet.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsSyncOn;

  /// The state of sync while it runs.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get settingsSyncSyncing;

  /// The state of sync when it has finished.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get settingsSyncSynced;

  /// The state of sync when it could not finish.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get settingsSyncAttention;

  /// Says under Sync that device backups do not hold the notes.
  ///
  /// In en, this message translates to:
  /// **'The notes on this device aren’t included in device backups.'**
  String get settingsSyncBackupFooter;

  /// The label of the switch that lets the server wake this phone to sync when a note changes on another device.
  ///
  /// In en, this message translates to:
  /// **'Wake this device when notes change elsewhere'**
  String get settingsPushWake;

  /// Says under the wake switch what it does and what Apple or Google (the push services) can learn.
  ///
  /// In en, this message translates to:
  /// **'Kanso syncs in the background when a note changes on another device. Apple or Google only learn that something changed.'**
  String get settingsPushWakeNote;

  /// Says under the wake switch that this device can't be woken by the server.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device. Kanso syncs when you open it.'**
  String get settingsPushUnavailable;

  /// The notice when the wake switch could not be turned on or off.
  ///
  /// In en, this message translates to:
  /// **'That couldn’t be changed. Try again in a moment.'**
  String get settingsPushChangeFailed;

  /// The button that closes the notice about the wake switch.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get settingsPushDismiss;

  /// The app's version and the number of its build.
  ///
  /// In en, this message translates to:
  /// **'{version} ({build})'**
  String settingsVersionValue(String version, String build);

  /// Says to a screen reader that the licences are being read.
  ///
  /// In en, this message translates to:
  /// **'Loading licences'**
  String get licencesLoading;

  /// The title of the card shown when the licences could not be read.
  ///
  /// In en, this message translates to:
  /// **'The licences didn’t load'**
  String get licencesFailedTitle;

  /// The message of the card shown when the licences could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the licences. Try again.'**
  String get licencesFailedMessage;

  /// The title shown when there are no licences to list.
  ///
  /// In en, this message translates to:
  /// **'No licences'**
  String get licencesEmptyTitle;

  /// Says what the empty list of licences will hold.
  ///
  /// In en, this message translates to:
  /// **'The packages Kanso is made of will be listed here.'**
  String get licencesEmptyMessage;

  /// How many licences a package comes under.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 licence} other{{count} licences}}'**
  String licencesCount(int count);

  /// The switch that makes the interface follow the system's light or dark mode.
  ///
  /// In en, this message translates to:
  /// **'Switch between a light and a dark theme with the system'**
  String get themesFollowSystem;

  /// Says what following the system does, while it is on.
  ///
  /// In en, this message translates to:
  /// **'Showing the light theme in light mode and the dark one in dark mode.'**
  String get themesFollowSystemOn;

  /// Says what happens while following the system is off.
  ///
  /// In en, this message translates to:
  /// **'Off: the theme stays as picked whatever the system’s mode.'**
  String get themesFollowSystemOff;

  /// The title of the card shown when the themes could not be read.
  ///
  /// In en, this message translates to:
  /// **'The themes didn’t load'**
  String get themesFailedTitle;

  /// The message of the card shown when the themes could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the themes. Try again.'**
  String get themesFailedMessage;

  /// Says to a screen reader that the themes are being read.
  ///
  /// In en, this message translates to:
  /// **'Loading themes'**
  String get themesLoading;

  /// The section for importing a theme file and theme notices.
  ///
  /// In en, this message translates to:
  /// **'Theme files'**
  String get themesFiles;

  /// Explains which theme files can be imported.
  ///
  /// In en, this message translates to:
  /// **'A theme package (its folder or .tgz) or a Zed theme (.json), converted into the themes folder.'**
  String get themesImportDetail;

  /// The row that opens the file picker to import a theme.
  ///
  /// In en, this message translates to:
  /// **'Import theme'**
  String get themesImport;

  /// The import button while a theme is being read.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get themesImporting;

  /// Opens the file picker to choose a theme.
  ///
  /// In en, this message translates to:
  /// **'Import Theme…'**
  String get themesImportButton;

  /// Says which theme was imported.
  ///
  /// In en, this message translates to:
  /// **'Imported {names}.'**
  String themesImportedOne(String names);

  /// Says why a theme file could not be imported.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t import the theme. {message}'**
  String themesImportFailed(String message);

  /// The settings section for preview text.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsPreview;

  /// The appearance section for the Mermaid diagram renderer.
  ///
  /// In en, this message translates to:
  /// **'Diagrams'**
  String get settingsDiagrams;

  /// Explains the diagram renderer choices in the same words as desktop settings.
  ///
  /// In en, this message translates to:
  /// **'What draws Mermaid diagrams, here and in exports. Pele, Obsidian\'s renderer, lays them out tidily in the theme\'s colors; Kanso\'s own also draws ZenUML.'**
  String get settingsDiagramsDetail;

  /// The setting that draws Mermaid diagrams with Pele.
  ///
  /// In en, this message translates to:
  /// **'Pele'**
  String get diagramRendererPele;

  /// The setting that draws Mermaid diagrams with Kanso.
  ///
  /// In en, this message translates to:
  /// **'Kanso'**
  String get diagramRendererKanso;

  /// Who made an icon theme.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String iconThemeAuthor(String author);

  /// The title of the page for installed icon themes.
  ///
  /// In en, this message translates to:
  /// **'Icon themes'**
  String get iconThemesTitle;

  /// The title shown when installed icon themes could not be read.
  ///
  /// In en, this message translates to:
  /// **'The icon themes didn’t load'**
  String get iconThemesFailedTitle;

  /// Says what to do when installed icon themes could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the icon themes. Try again.'**
  String get iconThemesFailedMessage;

  /// The title shown before an icon theme is imported.
  ///
  /// In en, this message translates to:
  /// **'No icon themes yet'**
  String get iconThemesEmptyTitle;

  /// Explains what to do when there are no installed icon themes.
  ///
  /// In en, this message translates to:
  /// **'Import one to see it here.'**
  String get iconThemesEmptyMessage;

  /// The list of icon themes already installed.
  ///
  /// In en, this message translates to:
  /// **'Installed icon themes'**
  String get iconThemesListSection;

  /// The section that imports an icon theme.
  ///
  /// In en, this message translates to:
  /// **'Add an icon theme'**
  String get iconThemesSection;

  /// Explains which icon theme files can be imported.
  ///
  /// In en, this message translates to:
  /// **'A Zed icon theme (its extension folder or .tar.gz), a theme package carrying one, or a Kanso icon theme folder, converted into the icon themes folder.'**
  String get iconThemesImportDetail;

  /// The row that opens the file picker for an icon theme.
  ///
  /// In en, this message translates to:
  /// **'Import icon theme'**
  String get iconThemesImport;

  /// Opens the file picker to choose an icon theme.
  ///
  /// In en, this message translates to:
  /// **'Import…'**
  String get iconThemesImportButton;

  /// Says which icon theme was imported and what it contains.
  ///
  /// In en, this message translates to:
  /// **'Imported {names}. {summary}'**
  String iconThemesImported(String names, String summary);

  /// Says why an icon theme file could not be imported.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t import the icon theme. {message}'**
  String iconThemesImportFailed(String message);

  /// The title of the one-time notice about the anonymous usage count.
  ///
  /// In en, this message translates to:
  /// **'Kanso counts, it doesn’t watch'**
  String get metricsNoticeTitle;

  /// Says exactly what the anonymous usage count sends and what it never sends.
  ///
  /// In en, this message translates to:
  /// **'To know how many people use Kanso and on which devices, Kanso sends a small anonymous count every hour while it is open, when you open it and when you close it: the kind of device, Kanso’s version, your language, theme and editor mode as a plain label, how many notes, notebooks and plugins you have and how much room attachments take as ranges, how long it was open, and how often features were used, as ranges. Never your notes, titles, tags, files, name or anything you type, and never the name of a theme or plugin. Devices signed in to the same account count as one person, with an ID that can’t be traced back to the account.'**
  String get metricsNoticeMessage;

  /// Opens the page that lists exactly what the usage count sends.
  ///
  /// In en, this message translates to:
  /// **'What’s sent, and what isn’t'**
  String get metricsNoticeWhat;

  /// Opens the source and rules for the usage count.
  ///
  /// In en, this message translates to:
  /// **'The code'**
  String get metricsNoticeCode;

  /// Acknowledges the anonymous usage notice and starts counting.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get metricsNoticeOk;

  /// The title of the card that says the notes are not in device backups.
  ///
  /// In en, this message translates to:
  /// **'Notes stay on this device'**
  String get backupNoticeTitle;

  /// Says that device backups do not hold the notes.
  ///
  /// In en, this message translates to:
  /// **'The notes on this device aren’t included in device backups, so losing or resetting the device takes them with it.'**
  String get backupNoticeMessage;

  /// Dismisses the notice about device backups.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get backupNoticeOk;

  /// The app's version, the number of its build and the number of the Shorebird patch it is running.
  ///
  /// In en, this message translates to:
  /// **'{version} ({build}), patch {patch}'**
  String settingsVersionPatchValue(String version, String build, int patch);

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// Says under Privacy that nothing is sent on its own.
  ///
  /// In en, this message translates to:
  /// **'Kanso sends a crash report only when you choose to.'**
  String get settingsPrivacyFooter;

  /// The settings row and the page that list the crash reports waiting on the device.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get crashReportsTitle;

  /// Says to a screen reader that the crash reports are being read.
  ///
  /// In en, this message translates to:
  /// **'Loading crash reports'**
  String get crashReportsLoading;

  /// The title of the page when no crash report is waiting.
  ///
  /// In en, this message translates to:
  /// **'No crash reports'**
  String get crashReportsEmptyTitle;

  /// Says what will appear on the Crash reports page.
  ///
  /// In en, this message translates to:
  /// **'If Kanso closes unexpectedly, a report waits here until you decide whether to send it.'**
  String get crashReportsEmptyMessage;

  /// Explains, above the list, what a crash report holds.
  ///
  /// In en, this message translates to:
  /// **'A report holds only where in Kanso’s code something went wrong. It never holds note text, titles or file names. Nothing is sent unless you send it.'**
  String get crashReportsIntro;

  /// Sends every crash report waiting.
  ///
  /// In en, this message translates to:
  /// **'Send all'**
  String get crashReportsSendAll;

  /// A crash report's row: the day, and where it came from.
  ///
  /// In en, this message translates to:
  /// **'{day} · {kind}'**
  String crashReportSubtitle(String day, String kind);

  /// Sends one crash report.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get crashReportSend;

  /// Deletes one crash report without sending it.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get crashReportDelete;

  /// Shows the exact text of a crash report.
  ///
  /// In en, this message translates to:
  /// **'Show report'**
  String get crashReportShow;

  /// Hides the text of a crash report.
  ///
  /// In en, this message translates to:
  /// **'Hide report'**
  String get crashReportHide;

  /// Says a crash report is being sent.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get crashReportSending;

  /// The origin of a crash report: an error in Kanso's own code.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get crashKindDart;

  /// The origin of a crash report: a crash the system recorded on iPhone or iPad.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get crashKindIosNative;

  /// The origin of a crash report: a crash in native code on Android.
  ///
  /// In en, this message translates to:
  /// **'Android native'**
  String get crashKindAndroidNative;

  /// The origin of a crash report: the app stopped responding on Android.
  ///
  /// In en, this message translates to:
  /// **'Android not responding'**
  String get crashKindAndroidAnr;

  /// The origin of a crash report: an uncaught exception on Android.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get crashKindAndroidJvm;

  /// The title of the card shown after a launch that found crash reports.
  ///
  /// In en, this message translates to:
  /// **'Kanso closed unexpectedly'**
  String get crashNoticeTitle;

  /// Asks whether to send crash reports and says what they hold.
  ///
  /// In en, this message translates to:
  /// **'Send a crash report? It holds only where in Kanso’s code it happened, never note text, titles or file names.'**
  String get crashNoticeMessage;

  /// Sends the crash reports.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get crashNoticeSend;

  /// Deletes the crash reports without sending them.
  ///
  /// In en, this message translates to:
  /// **'Don’t send'**
  String get crashNoticeDiscard;

  /// Said after a crash report was sent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Thank you.'**
  String get crashOutcomeSent;

  /// Said when the server did not accept a crash report.
  ///
  /// In en, this message translates to:
  /// **'The report couldn’t be sent.'**
  String get crashOutcomeRejected;

  /// Said when the server asked to wait.
  ///
  /// In en, this message translates to:
  /// **'Too many reports just now. Try again later.'**
  String get crashOutcomeTryLater;

  /// Said when a crash report could not be sent for lack of a connection.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach Kanso. Try again later.'**
  String get crashOutcomeUnreachable;

  /// The message of the card shown when the crash reports could not be read.
  ///
  /// In en, this message translates to:
  /// **'The crash reports couldn’t be read.'**
  String get crashReportsFailedMessage;

  /// The name of a mock screen.
  ///
  /// In en, this message translates to:
  /// **'Note, edit'**
  String get screenNoteEdit;

  /// The library row for tasks across the notes, and the title of their list.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get libraryTasks;

  /// Says how many tasks are overdue, on the Tasks row (read by a screen reader).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 overdue task} other{{count} overdue tasks}}'**
  String libraryTasksOverdue(int count);

  /// How many tasks the list holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String tasksCount(int count);

  /// The button that opens which notebook's tasks to show.
  ///
  /// In en, this message translates to:
  /// **'Filter tasks'**
  String get tasksFilter;

  /// The title of the sheet that narrows the tasks.
  ///
  /// In en, this message translates to:
  /// **'Filter tasks'**
  String get tasksFilterTitle;

  /// The choice that shows the tasks of every notebook.
  ///
  /// In en, this message translates to:
  /// **'All notebooks'**
  String get tasksAllNotebooks;

  /// The switch that shows done tasks too.
  ///
  /// In en, this message translates to:
  /// **'Show Completed'**
  String get tasksShowCompleted;

  /// The heading above the notebooks a task list can be narrowed to.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get tasksNotebooksHeader;

  /// The title when no note has a task.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmptyTitle;

  /// Says how to make a task.
  ///
  /// In en, this message translates to:
  /// **'Write “- [ ] Call Sam @2026-10-25” in any note, and it shows here.'**
  String get tasksEmptyMessage;

  /// The title when the notebook picked has no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks in {notebook}'**
  String tasksEmptyNotebookTitle(String notebook);

  /// The title when every task is ticked off.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get tasksAllDoneTitle;

  /// Says every task is done.
  ///
  /// In en, this message translates to:
  /// **'Every task is ticked off.'**
  String get tasksAllDoneMessage;

  /// Says to a screen reader that the tasks are loading.
  ///
  /// In en, this message translates to:
  /// **'Loading tasks'**
  String get tasksLoading;

  /// The title of the card shown when the tasks could not be read.
  ///
  /// In en, this message translates to:
  /// **'The tasks didn\'t load'**
  String get tasksFailedTitle;

  /// The message of the card shown when the tasks could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the tasks on this device. Try again.'**
  String get tasksFailedMessage;

  /// Says a task was changed in its note before it could be ticked.
  ///
  /// In en, this message translates to:
  /// **'That task changed in its note. The list is up to date now.'**
  String get tasksMoved;

  /// Says ticking a task did not happen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the task. Try again.'**
  String get tasksChangeFailed;

  /// The action that ticks a task off, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Tick off'**
  String get tasksTickOff;

  /// The action that clears a ticked task, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Mark not done'**
  String get tasksTickBack;

  /// The action that opens the note a task is in, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Open note'**
  String get tasksOpenNote;

  /// The quiet line under a task: its note and its notebook.
  ///
  /// In en, this message translates to:
  /// **'{note} · {notebook}'**
  String tasksRowContext(String note, String notebook);

  /// A task's due date, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Due {due}'**
  String tasksRowDue(String due);

  /// Read by a screen reader for the note's rendered page.
  ///
  /// In en, this message translates to:
  /// **'The note\'s preview'**
  String get previewLabel;

  /// Shown instead of a note's rendered page when it could not be made.
  ///
  /// In en, this message translates to:
  /// **'The preview couldn\'t be drawn.'**
  String get previewFailed;

  /// Read by a screen reader for the button that copies a code block in a note's preview.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get previewCopyCode;

  /// Read by a screen reader for a task's box in a note's preview, with whether it is ticked.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get previewTask;

  /// In the menu a repeating task's date chip opens in a note's preview: removes the task's repeat and keeps its date.
  ///
  /// In en, this message translates to:
  /// **'Stop repeating'**
  String get previewStopRepeating;

  /// Title of the sheet that lists the highlights a note holds for its PDFs.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get pdfNotesTitle;

  /// Shown in the highlights sheet when the note has no highlights.
  ///
  /// In en, this message translates to:
  /// **'This note has no highlights.'**
  String get pdfNotesEmpty;

  /// The page of a PDF a highlight is on.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pdfNotesPage(int page);

  /// Said under a PDF's name in the highlights sheet: how many of its scanned pages have words that a computer read, so search finds them on the phone too.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scanned page was read on a computer and is searchable} other{{count} scanned pages were read on a computer and are searchable}}'**
  String pdfNotesScanned(int count);

  /// Said of a highlight whose quote is no longer in the note's text.
  ///
  /// In en, this message translates to:
  /// **'Not in the note'**
  String get pdfNotesNotInNote;

  /// Shown above a PDF's highlights when the data that holds them in the note can't be read.
  ///
  /// In en, this message translates to:
  /// **'These highlights can\'t be changed here: the note\'s highlight data can\'t be read.'**
  String get pdfNotesReadOnly;

  /// Placeholder of the field for a highlight's comment.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get pdfNotesCommentHint;

  /// Button that saves a highlight's comment.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get pdfNotesSaveNote;

  /// Button that puts a highlight's quote back into the note's text.
  ///
  /// In en, this message translates to:
  /// **'Add quote to the note'**
  String get pdfNotesAddToNote;

  /// Button that removes a highlight; its quote stays in the note.
  ///
  /// In en, this message translates to:
  /// **'Delete highlight'**
  String get pdfNotesDelete;

  /// Read by a screen reader for a highlight colour choice.
  ///
  /// In en, this message translates to:
  /// **'{color, select, yellow{Yellow} green{Green} blue{Blue} pink{Pink} other{Colour}}'**
  String pdfNotesColor(String color);

  /// Read by a screen reader for the line in a note's preview that opens its PDF highlights.
  ///
  /// In en, this message translates to:
  /// **'{summary}. Show the highlights.'**
  String pdfNotesOpen(String summary);

  /// Button that closes the PDF reader.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pdfReaderClose;

  /// The page in view of a PDF's pages, under the title.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String pdfReaderPageOf(int page, int pages);

  /// Read by a screen reader for the page chip at the foot of the PDF reader.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}. Go to a page.'**
  String pdfReaderPageChip(int page, int pages);

  /// Shown while a PDF is being read.
  ///
  /// In en, this message translates to:
  /// **'Opening the PDF…'**
  String get pdfReaderLoading;

  /// Shown when a PDF fails to open for a reason the app has no words for.
  ///
  /// In en, this message translates to:
  /// **'The PDF couldn\'t be opened.'**
  String get pdfReaderOpenFailed;

  /// Button that opens the PDF again after a failure.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pdfReaderTryAgain;

  /// Title of the message shown when a PDF is unavailable.
  ///
  /// In en, this message translates to:
  /// **'This PDF can\'t be opened'**
  String get pdfReaderUnavailableTitle;

  /// Title of the message shown for a PDF in a locked note.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get pdfReaderLockedTitle;

  /// Title of the message shown when the reader refuses a PDF.
  ///
  /// In en, this message translates to:
  /// **'This PDF was refused'**
  String get pdfReaderRefusedTitle;

  /// Title of the message shown when an attachment is not a PDF.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a PDF'**
  String get pdfReaderNotPdfTitle;

  /// Message shown when an attachment is not a PDF.
  ///
  /// In en, this message translates to:
  /// **'The attachment isn\'t a PDF, or its bytes can\'t be read as one.'**
  String get pdfReaderNotPdfMessage;

  /// Title of the panel asking for an encrypted PDF's password.
  ///
  /// In en, this message translates to:
  /// **'This PDF is password-protected'**
  String get pdfReaderPasswordTitle;

  /// Message under the password panel's title.
  ///
  /// In en, this message translates to:
  /// **'Enter its password to read it.'**
  String get pdfReaderPasswordMessage;

  /// Label of the password field of an encrypted PDF.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get pdfReaderPasswordHint;

  /// Shown under the password field when the password was wrong.
  ///
  /// In en, this message translates to:
  /// **'That password doesn\'t open this PDF.'**
  String get pdfReaderWrongPassword;

  /// Button that opens an encrypted PDF with the typed password.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pdfReaderUnlock;

  /// Button that opens the PDF's search bar.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get pdfReaderSearch;

  /// Placeholder of the PDF's search field.
  ///
  /// In en, this message translates to:
  /// **'Search this PDF'**
  String get pdfReaderSearchHint;

  /// Read by a screen reader for the button that empties the PDF's search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get pdfReaderSearchClear;

  /// Shown while the PDF's text is searched.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get pdfReaderSearchSearching;

  /// Shown when the PDF's search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get pdfReaderSearchNone;

  /// The hit of a PDF search shown, of the hits found.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String pdfReaderSearchCount(int index, int total);

  /// Said of pages the PDF search could not read, such as scanned pages.
  ///
  /// In en, this message translates to:
  /// **'{pages, plural, =1{1 page has no text} other{{pages} pages have no text}}'**
  String pdfReaderSearchNoText(int pages);

  /// Read by a screen reader for the button that shows the hit before this one.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get pdfReaderPreviousMatch;

  /// Read by a screen reader for the button that shows the next hit.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get pdfReaderNextMatch;

  /// Title of the PDF reader's zoom sheet.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get pdfReaderZoom;

  /// Shows the PDF page with its original colours instead of the dark rendering.
  ///
  /// In en, this message translates to:
  /// **'Show the page as printed'**
  String get pdfReaderOriginalPage;

  /// Draws the PDF page light on dark for the current dark theme.
  ///
  /// In en, this message translates to:
  /// **'Invert for dark mode'**
  String get pdfReaderInvertPage;

  /// The zoom that makes a page as wide as the screen.
  ///
  /// In en, this message translates to:
  /// **'Fit width'**
  String get pdfReaderZoomFitWidth;

  /// A page width as a percentage of the screen's.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String pdfReaderZoomPercent(int percent);

  /// Title of the sheet that lists a PDF's highlights, and the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get pdfReaderHighlights;

  /// A highlight's page in the PDF reader's highlights sheet.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pdfReaderHighlightPage(int page);

  /// Shown when the note the PDF belongs to cannot take a new highlight.
  ///
  /// In en, this message translates to:
  /// **'This note\'s highlights can\'t be changed here.'**
  String get pdfReaderNotEditable;

  /// Choice that puts the selected words into the note with the highlight.
  ///
  /// In en, this message translates to:
  /// **'Add quote to note'**
  String get pdfReaderAddQuote;

  /// Button that copies the selected words.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get pdfReaderSelectionCopy;

  /// Shown after the selected words are copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get pdfReaderCopied;

  /// The highlight button while the highlight is being saved.
  ///
  /// In en, this message translates to:
  /// **'Highlighting…'**
  String get pdfReaderHighlighting;

  /// Button that highlights the selected words.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get pdfReaderHighlightAction;

  /// Shown in a PDF page's place when its picture cannot be drawn.
  ///
  /// In en, this message translates to:
  /// **'This page couldn\'t be drawn.'**
  String get pdfReaderPageFailed;

  /// Title of the sheet that asks for a page number.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get pdfReaderJumpToPage;

  /// Label of the field for a page number.
  ///
  /// In en, this message translates to:
  /// **'Page number'**
  String get pdfReaderPageNumber;

  /// Shown when the typed page number is not in the document.
  ///
  /// In en, this message translates to:
  /// **'Enter a page from 1 to {pages}.'**
  String pdfReaderInvalidPage(int pages);

  /// Button that goes to the typed page.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get pdfReaderGo;

  /// Shown in a note's preview for a drawing with nothing in it yet.
  ///
  /// In en, this message translates to:
  /// **'An empty drawing'**
  String get previewEmptyDrawing;

  /// Shown in a note's preview where it embeds a canvas that is locked. Nothing of the canvas is drawn.
  ///
  /// In en, this message translates to:
  /// **'Locked canvas'**
  String get previewCanvasLocked;

  /// Shown in a note's preview where it embeds a canvas that no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Canvas not found'**
  String get previewCanvasMissing;

  /// Shown in a note's preview where an embedded canvas names a note that is not a canvas.
  ///
  /// In en, this message translates to:
  /// **'This note isn\'t a canvas'**
  String get previewCanvasNotCanvas;

  /// Shown in a note's preview where an embedded canvas can't be drawn.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t draw this canvas'**
  String get previewCanvasInvalid;

  /// A quiet banner under an embedded canvas that is very large because the embed names no group.
  ///
  /// In en, this message translates to:
  /// **'This embeds the whole canvas. Name a group to embed less.'**
  String get previewCanvasWholeCanvas;

  /// A quiet note under an embedded canvas whose named group no longer exists.
  ///
  /// In en, this message translates to:
  /// **'That group is gone, so this shows the whole canvas.'**
  String get previewCanvasGroupMissing;

  /// Screen-reader label of an embedded canvas in a note's preview; tapping it opens the canvas.
  ///
  /// In en, this message translates to:
  /// **'Open canvas'**
  String get previewCanvasOpen;

  /// Shown under a query view's headings in a note's preview when no note matches it.
  ///
  /// In en, this message translates to:
  /// **'No notes match.'**
  String get previewQueryEmpty;

  /// The badge over a query view's text in a note's preview when the query can't be read.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get previewQueryBadge;

  /// Said when a tap on a link in the preview did nothing.
  ///
  /// In en, this message translates to:
  /// **'That link couldn\'t be opened.'**
  String get previewLinkFailed;

  /// Said when a tap in the preview leads to a locked note or notebook.
  ///
  /// In en, this message translates to:
  /// **'Unlock your notes to open that.'**
  String get previewLinkLocked;

  /// Closes an attachment's sheet or full-screen image.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get attachmentDone;

  /// Hands an attachment to the system's share sheet, to open, save or send it.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get attachmentShare;

  /// An attachment's file type and size.
  ///
  /// In en, this message translates to:
  /// **'{type} · {size}'**
  String attachmentDetails(String type, String size);

  /// The Settings row that signs in to sync.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsSyncSignIn;

  /// The Settings row for an account that is signed in but whose notes this device can't open yet.
  ///
  /// In en, this message translates to:
  /// **'Open your notes on this device'**
  String get settingsSyncOpenNotes;

  /// The Settings row that syncs at once.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsSyncNow;

  /// The label of the Settings row of the signed-in account, under its name.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSyncAccount;

  /// Stops waiting or puts a form away.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accountCancel;

  /// Finishes a screen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get accountDone;

  /// Asks for the same thing again after a failure.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get accountRetry;

  /// Copies a code or a key.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get accountCopy;

  /// Says the code or key was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get accountCopied;

  /// Said when an account task failed in a way the app has no words for.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again in a moment.'**
  String get accountSomethingWrong;

  /// Said when the server ended this device's session.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out. Sign in again.'**
  String get accountSignedOutError;

  /// Says to a screen reader that something is being read.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get accountLoading;

  /// The label of the username field.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get accountUsername;

  /// The label of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// The label of the field that repeats a new password.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get accountRepeatPassword;

  /// The label of the field for a new password.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountNewPassword;

  /// The label of the field for the password in use.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accountCurrentPassword;

  /// Said when a username breaks the rules.
  ///
  /// In en, this message translates to:
  /// **'Use 3–32 lowercase letters, digits, - or _, starting and ending with a letter or digit.'**
  String get formProblemUsernameInvalid;

  /// Said when a username is one nobody can sign up with.
  ///
  /// In en, this message translates to:
  /// **'That username is reserved. Try another.'**
  String get formProblemUsernameReserved;

  /// Said when a password is too short.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters. A few random words work well.'**
  String get formProblemPasswordTooShort;

  /// Said when a password is too long.
  ///
  /// In en, this message translates to:
  /// **'Use at most 256 characters.'**
  String get formProblemPasswordTooLong;

  /// Said when a password is the username.
  ///
  /// In en, this message translates to:
  /// **'Choose a password that isn’t your username.'**
  String get formProblemPasswordSameAsUsername;

  /// Said when a new password and its repeat differ.
  ///
  /// In en, this message translates to:
  /// **'The passwords don’t match.'**
  String get formProblemPasswordsDiffer;

  /// Said when a sign-in can't be right.
  ///
  /// In en, this message translates to:
  /// **'That username and password don’t match.'**
  String get formProblemCredentialsDontMatch;

  /// Said when no recovery key was typed.
  ///
  /// In en, this message translates to:
  /// **'A recovery key has 28 letters and digits, in groups of four.'**
  String get formProblemRecoveryKeyMissing;

  /// The label of the row that names the sync server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get accountServerLabel;

  /// The name of the default sync server.
  ///
  /// In en, this message translates to:
  /// **'Kanso sync'**
  String get accountServerDefault;

  /// Opens the field for the address of another sync server.
  ///
  /// In en, this message translates to:
  /// **'Use another server'**
  String get accountServerChange;

  /// The label of the field for the address of a sync server.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get accountServerAddress;

  /// The hint in the field for the address of a sync server.
  ///
  /// In en, this message translates to:
  /// **'https://sync.example.com'**
  String get accountServerAddressHint;

  /// Takes the address typed as the sync server.
  ///
  /// In en, this message translates to:
  /// **'Use this server'**
  String get accountServerUse;

  /// Goes back to the default sync server.
  ///
  /// In en, this message translates to:
  /// **'Use Kanso sync'**
  String get accountServerUseDefault;

  /// Says the server is being asked how it lets people in.
  ///
  /// In en, this message translates to:
  /// **'Checking the server…'**
  String get accountServerChecking;

  /// Said under the create account form when the server is closed to new accounts.
  ///
  /// In en, this message translates to:
  /// **'This server isn’t taking new accounts.'**
  String get accountServerNoSignups;

  /// Said when a server offers no sign-in method the app can use.
  ///
  /// In en, this message translates to:
  /// **'This server offers no way to sign in that this app can use.'**
  String get accountServerNoMethods;

  /// The title of the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInTitle;

  /// The heading of the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Kanso'**
  String get accountSignInHeading;

  /// Signs in with Apple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get accountContinueWithApple;

  /// Signs in with Google.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get accountContinueWithGoogle;

  /// Signs in with GitHub.
  ///
  /// In en, this message translates to:
  /// **'Continue with GitHub'**
  String get accountContinueWithGithub;

  /// Signs in with a passkey.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a passkey'**
  String get accountSignInWithPasskey;

  /// Between the one-tap ways to sign in and the username form.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get accountOr;

  /// Signs in with the username and password typed.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInButton;

  /// Goes to the form that makes an account.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get accountCreateAccountLink;

  /// Goes to the form that signs in with the recovery key.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Use your recovery key'**
  String get accountForgotPassword;

  /// Said on the button while signing in.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get accountSigningIn;

  /// The title of the screen that makes an account.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get accountCreateTitle;

  /// Makes the account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreateButton;

  /// Said on the button while the account is made.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get accountCreatingButton;

  /// Makes an account with a passkey.
  ///
  /// In en, this message translates to:
  /// **'Create with a passkey'**
  String get accountCreateWithPasskey;

  /// Says under the create account form that a recovery key comes next.
  ///
  /// In en, this message translates to:
  /// **'Kanso can’t reset your password; you’ll get a recovery key instead.'**
  String get accountCreateRecoveryNote;

  /// Goes back from creating an account to signing in.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get accountSignInInstead;

  /// The title of the screen that shows the code to type at GitHub.
  ///
  /// In en, this message translates to:
  /// **'Continue with GitHub'**
  String get accountGithubTitle;

  /// Says what the code is for.
  ///
  /// In en, this message translates to:
  /// **'Type this code at GitHub to sign in.'**
  String get accountGithubExplain;

  /// Opens GitHub's page for the code.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub'**
  String get accountGithubOpen;

  /// Said while GitHub's page is waited on.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you to finish at GitHub…'**
  String get accountGithubWaiting;

  /// Stops signing in with a provider.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accountProviderCancel;

  /// Said while a provider's page is open.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in in the page that opened. Kanso opens again when you’re done.'**
  String get accountProviderWaiting;

  /// The title of the screen that asks for a username for a new identity.
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get accountUsernameTitle;

  /// Says what the username is for.
  ///
  /// In en, this message translates to:
  /// **'Your account is made with this name. You can change it before creating the account.'**
  String get accountUsernameExplain;

  /// The title of the screen that shows the recovery key.
  ///
  /// In en, this message translates to:
  /// **'Your recovery key'**
  String get accountRecoveryKeyTitle;

  /// Explains the recovery key.
  ///
  /// In en, this message translates to:
  /// **'If you forget your password, this key and your username are the only way back into your account. Kanso and the server’s owner can’t reset it. Anyone with it can take over your account and read your notes, so keep it somewhere safe, like a password manager or on paper. Each time it’s used, Kanso gives you a new one.'**
  String get accountRecoveryKeyText;

  /// Copies the recovery key.
  ///
  /// In en, this message translates to:
  /// **'Copy recovery key'**
  String get accountRecoveryKeyCopy;

  /// The box that says the recovery key was saved.
  ///
  /// In en, this message translates to:
  /// **'I’ve saved my recovery key somewhere safe'**
  String get accountRecoveryKeyConfirm;

  /// The title of the card shown when there is no recovery key waiting to be saved.
  ///
  /// In en, this message translates to:
  /// **'Nothing to save'**
  String get accountRecoveryKeyNoneTitle;

  /// Says there is no recovery key waiting to be saved.
  ///
  /// In en, this message translates to:
  /// **'There’s no recovery key waiting to be saved.'**
  String get accountRecoveryKeyNoneMessage;

  /// The title of the card shown when the recovery key could not be read.
  ///
  /// In en, this message translates to:
  /// **'The recovery key didn’t load'**
  String get accountRecoveryKeyFailedTitle;

  /// The message of the card shown when the recovery key could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the recovery key. Try again.'**
  String get accountRecoveryKeyFailedMessage;

  /// Uploads the notes on this phone to the account.
  ///
  /// In en, this message translates to:
  /// **'Add them to the account'**
  String get bindingAdd;

  /// Says what adding the notes does.
  ///
  /// In en, this message translates to:
  /// **'They’re encrypted and uploaded. A note deleted in the account but still on this device comes back, and a note changed on both sides keeps both versions.'**
  String get bindingAddNote;

  /// Replaces the notes on this phone with the account's.
  ///
  /// In en, this message translates to:
  /// **'Replace them with the account’s notes'**
  String get bindingReplace;

  /// Says what replacing the notes does.
  ///
  /// In en, this message translates to:
  /// **'Kanso saves a backup of this device’s library first, then downloads the account’s notes.'**
  String get bindingReplaceNote;

  /// Leaves the notes and the account as they were.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get bindingCancel;

  /// The title of the screen for a signed-in account whose notes this device can't open yet.
  ///
  /// In en, this message translates to:
  /// **'Open your notes on this device'**
  String get accountUnlockTitle;

  /// Explains why the notes are closed.
  ///
  /// In en, this message translates to:
  /// **'You’re signed in as {username}, but this device can’t read your notes yet.'**
  String accountUnlockExplain(String username);

  /// Opens the notes with the password typed.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get accountUnlockButton;

  /// Asks a device that is already signed in to let this one in.
  ///
  /// In en, this message translates to:
  /// **'Approve from another device'**
  String get accountApproveFromDevice;

  /// Goes to the form that opens the notes with the recovery key.
  ///
  /// In en, this message translates to:
  /// **'Use your recovery key'**
  String get accountUseRecoveryKey;

  /// Signs this device out of the account.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// The title of the screen that waits for another device to approve this one.
  ///
  /// In en, this message translates to:
  /// **'Approve this device'**
  String get accountApprovalTitle;

  /// Says what to do while waiting.
  ///
  /// In en, this message translates to:
  /// **'Open Kanso on a device that’s already signed in and approve this one.'**
  String get accountApprovalIntro;

  /// Said while the request is sent.
  ///
  /// In en, this message translates to:
  /// **'Asking another device…'**
  String get accountApprovalRequesting;

  /// Said while no device has answered.
  ///
  /// In en, this message translates to:
  /// **'Waiting for another device…'**
  String get accountApprovalWaiting;

  /// Said while the notes are being opened after an approval.
  ///
  /// In en, this message translates to:
  /// **'Approved. Unlocking this device…'**
  String get accountApprovalUnlocking;

  /// Said when the approval went through.
  ///
  /// In en, this message translates to:
  /// **'This device is unlocked.'**
  String get accountApprovalApproved;

  /// Said when no device answered.
  ///
  /// In en, this message translates to:
  /// **'No other device answered. Use your recovery key to open this device.'**
  String get accountApprovalNoDevices;

  /// Said when the request was cancelled.
  ///
  /// In en, this message translates to:
  /// **'That request was cancelled.'**
  String get accountApprovalCancelled;

  /// Said when the request ran out of time.
  ///
  /// In en, this message translates to:
  /// **'That request expired.'**
  String get accountApprovalExpired;

  /// Said when the server could not be reached while waiting.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the server. Your notes are safe on this device.'**
  String get accountApprovalFailed;

  /// Says to compare the code with the other device.
  ///
  /// In en, this message translates to:
  /// **'On your other device, approve the request only if it shows this code.'**
  String get accountApprovalCompare;

  /// Opens the notes with the recovery key instead of waiting.
  ///
  /// In en, this message translates to:
  /// **'Use your recovery key instead'**
  String get accountApprovalRecoveryInstead;

  /// Reads out the approval code to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String accountApprovalCode(String code);

  /// The title of the screen that signs in with the recovery key.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get accountRecoverTitle;

  /// Explains what recovering does.
  ///
  /// In en, this message translates to:
  /// **'Enter your recovery key and choose a new password. Your other devices sign out and ask for it, and you get a new recovery key to save.'**
  String get accountRecoverExplain;

  /// The label of the field for the recovery key.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get accountRecoveryKeyField;

  /// The hint in the field for the recovery key.
  ///
  /// In en, this message translates to:
  /// **'The key you saved, in groups of four.'**
  String get accountRecoveryKeyHint;

  /// Signs in with the recovery key and sets the new password.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get accountRecoverButton;

  /// Said on the button while recovering.
  ///
  /// In en, this message translates to:
  /// **'Resetting…'**
  String get accountRecoveringButton;

  /// The title of the Account screen.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// Says who is signed in.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {username}'**
  String accountSignedInAs(String username);

  /// The title of the card shown when the account could not be read.
  ///
  /// In en, this message translates to:
  /// **'Your account didn’t load'**
  String get accountLoadFailedTitle;

  /// The message of the card shown when the account could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading your account. Try again.'**
  String get accountLoadFailedMessage;

  /// Says a recovery key is waiting to be saved.
  ///
  /// In en, this message translates to:
  /// **'Your new recovery key isn’t saved yet'**
  String get accountRecoveryKeyUnsavedTitle;

  /// Says why the new recovery key matters.
  ///
  /// In en, this message translates to:
  /// **'Save it now: the one you had before no longer works.'**
  String get accountRecoveryKeyUnsavedMessage;

  /// Shows the recovery key that is waiting to be saved.
  ///
  /// In en, this message translates to:
  /// **'Show it'**
  String get accountRecoveryKeyShow;

  /// The label above the account's devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get accountDevices;

  /// Marks the device in hand in the list of devices.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get accountThisDevice;

  /// When a device last synced.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date}'**
  String accountLastSeen(String date);

  /// Signs another device out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountDeviceSignOut;

  /// The label above the ways to sign in to the account.
  ///
  /// In en, this message translates to:
  /// **'Ways to sign in'**
  String get accountWaysToSignIn;

  /// The row for the account's password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPasswordRow;

  /// Changes the password.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get accountPasswordChange;

  /// Says the account has no password.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get accountPasswordNotSet;

  /// The label above the passkeys of the account.
  ///
  /// In en, this message translates to:
  /// **'Passkeys'**
  String get accountPasskeys;

  /// Adds a passkey to the account.
  ///
  /// In en, this message translates to:
  /// **'Add a passkey'**
  String get accountPasskeyAdd;

  /// Removes a passkey.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get accountPasskeyRemove;

  /// When a passkey was added.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String accountPasskeyAdded(String date);

  /// When a passkey was added and last used.
  ///
  /// In en, this message translates to:
  /// **'Added {added} · Last used {used}'**
  String accountPasskeyUsed(String added, String used);

  /// Says a passkey signs in and opens the notes.
  ///
  /// In en, this message translates to:
  /// **'Can unlock a new device'**
  String get accountPasskeyCanUnlock;

  /// Says a passkey signs in but doesn't open the notes.
  ///
  /// In en, this message translates to:
  /// **'Signs in only'**
  String get accountPasskeySignsInOnly;

  /// The name of Apple as a way to sign in.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get accountProviderApple;

  /// The name of Google as a way to sign in.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get accountProviderGoogle;

  /// The name of GitHub as a way to sign in.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get accountProviderGithub;

  /// Says the account can sign in with the provider.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get accountProviderLinked;

  /// Says the account can't sign in with the provider.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get accountProviderNotLinked;

  /// Links the provider.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get accountProviderLink;

  /// Unlinks the provider.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get accountProviderUnlink;

  /// Says changes need the password, which this account doesn't have.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you with your password. This device can’t use another way for this account yet.'**
  String get accountNoProofHere;

  /// The label above the recovery key row.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get accountRecoveryKeySection;

  /// Makes a new recovery key.
  ///
  /// In en, this message translates to:
  /// **'Make a new one'**
  String get accountRecoveryKeyNew;

  /// Says what the recovery key is for.
  ///
  /// In en, this message translates to:
  /// **'Your recovery key still works if you lose your other ways in.'**
  String get accountRecoveryKeyFooter;

  /// The row that says how much of the account's space is used.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get accountStorage;

  /// The row that says Kanso is free and how much sync space is used.
  ///
  /// In en, this message translates to:
  /// **'What Kanso costs'**
  String get accountCost;

  /// Opens the Price page from the cost row.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get accountCostLearnMore;

  /// Deletes the account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteAccount;

  /// Said while a change is made.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get accountWorking;

  /// The title of the question before signing another device out.
  ///
  /// In en, this message translates to:
  /// **'Sign out {name}?'**
  String accountRevokeTitle(String name);

  /// Says what signing another device out does.
  ///
  /// In en, this message translates to:
  /// **'It stops syncing until someone signs in on it again. Its notes stay on it.'**
  String get accountRevokeMessage;

  /// The title of the question before signing out.
  ///
  /// In en, this message translates to:
  /// **'Sign out of {username}?'**
  String accountSignOutTitle(String username);

  /// Says what signing out does.
  ///
  /// In en, this message translates to:
  /// **'Notes stay on this device. Sync stops until you sign in again.'**
  String get accountSignOutMessage;

  /// Warns that signing out loses a recovery key not yet saved.
  ///
  /// In en, this message translates to:
  /// **'Your new recovery key hasn’t been saved yet; signing out deletes it.'**
  String get accountSignOutUnsavedKey;

  /// The title of the form that changes the password.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accountChangePasswordTitle;

  /// Says what changing the password does.
  ///
  /// In en, this message translates to:
  /// **'Your other devices sign out and ask for the new password. Your recovery key changes too: the one you saved stops working, and Kanso shows the new one to save.'**
  String get accountChangePasswordMessage;

  /// The title of the form that makes a new recovery key.
  ///
  /// In en, this message translates to:
  /// **'New recovery key'**
  String get accountNewRecoveryKeyTitle;

  /// Says what making a new recovery key does.
  ///
  /// In en, this message translates to:
  /// **'The key you saved stops working, and Kanso shows the new one to save instead.'**
  String get accountNewRecoveryKeyMessage;

  /// Makes the new recovery key.
  ///
  /// In en, this message translates to:
  /// **'Make a new key'**
  String get accountNewRecoveryKeyButton;

  /// The title of the form that deletes the account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// Says what deleting the account does.
  ///
  /// In en, this message translates to:
  /// **'This deletes {username}’s encrypted notes, attachments and devices from the server. Notes on this device stay here, and other devices keep their copies. The server’s backups keep a copy for up to 30 days. This can’t be undone.'**
  String accountDeleteMessage(String username);

  /// The label of the field that asks for the username before deleting.
  ///
  /// In en, this message translates to:
  /// **'Type {username} to confirm'**
  String accountDeleteTypeUsername(String username);

  /// The title of the form that adds a passkey.
  ///
  /// In en, this message translates to:
  /// **'Add a passkey'**
  String get accountAddPasskeyTitle;

  /// Says how to add a passkey.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you with your password, then use your phone’s passkey sheet.'**
  String get accountAddPasskeyMessage;

  /// The title of the question before removing a passkey.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}?'**
  String accountRemovePasskeyTitle(String label);

  /// Says what removing a passkey does.
  ///
  /// In en, this message translates to:
  /// **'You won’t be able to sign in with it any more. Confirm it’s you with your password.'**
  String get accountRemovePasskeyMessage;

  /// Removes the passkey.
  ///
  /// In en, this message translates to:
  /// **'Remove passkey'**
  String get accountRemovePasskeyButton;

  /// The title of the form that links a provider.
  ///
  /// In en, this message translates to:
  /// **'Link {provider}'**
  String accountLinkTitle(String provider);

  /// Says how to link a provider.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you with your password, then finish in the page that opens.'**
  String get accountLinkMessage;

  /// The title of the question before unlinking a provider.
  ///
  /// In en, this message translates to:
  /// **'Unlink {provider}?'**
  String accountUnlinkTitle(String provider);

  /// Says what unlinking a provider does.
  ///
  /// In en, this message translates to:
  /// **'It no longer signs in to this account. Confirm it’s you with your password.'**
  String get accountUnlinkMessage;

  /// Confirms signing out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountConfirmSignOut;

  /// Said after another device was signed out.
  ///
  /// In en, this message translates to:
  /// **'Signed out {name}.'**
  String accountNoticeDeviceSignedOut(String name);

  /// Said after a passkey that can unlock was added.
  ///
  /// In en, this message translates to:
  /// **'Added the passkey. It can unlock: on a new device it signs in and opens your notes.'**
  String get accountNoticePasskeyAddedCanUnlock;

  /// Said after a passkey that only signs in was added.
  ///
  /// In en, this message translates to:
  /// **'Added the passkey. It signs in only: a new device will also need approval or your recovery key.'**
  String get accountNoticePasskeyAddedSignsIn;

  /// Said after a passkey was removed.
  ///
  /// In en, this message translates to:
  /// **'Removed the passkey.'**
  String get accountNoticePasskeyRemoved;

  /// Said after a provider was linked.
  ///
  /// In en, this message translates to:
  /// **'Linked. You can sign in with it now.'**
  String get accountNoticeProviderLinked;

  /// Said after a provider was unlinked.
  ///
  /// In en, this message translates to:
  /// **'Unlinked. It no longer signs in to this account.'**
  String get accountNoticeProviderUnlinked;

  /// The title of the sheet that asks to let another device in.
  ///
  /// In en, this message translates to:
  /// **'Approve a device'**
  String get approveDeviceTitle;

  /// Says who asks to join and when.
  ///
  /// In en, this message translates to:
  /// **'A device wants to join {account}: {device}, asked at {time}.'**
  String approveDeviceMessage(String account, String device, String time);

  /// What an unnamed device is called.
  ///
  /// In en, this message translates to:
  /// **'A device'**
  String get approveDeviceUnnamed;

  /// Asks to compare the code with the other device.
  ///
  /// In en, this message translates to:
  /// **'Does it show {code}? Only approve if it does.'**
  String approveDeviceCompare(String code);

  /// Said when a request is not what it was.
  ///
  /// In en, this message translates to:
  /// **'This request changed after it was made. Don’t approve.'**
  String get approveDeviceChanged;

  /// Lets the device in.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveDeviceApprove;

  /// Turns the device away.
  ///
  /// In en, this message translates to:
  /// **'Don’t approve'**
  String get approveDeviceDecline;

  /// Says how many more devices ask to join.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more request is waiting.} other{{count} more requests are waiting.}}'**
  String approveDeviceMore(int count);

  /// The title of the card shown when the server could not be asked how it lets people in.
  ///
  /// In en, this message translates to:
  /// **'This server didn’t answer'**
  String get accountServerFailedTitle;

  /// Said when the name typed to confirm deleting the account is not the account's.
  ///
  /// In en, this message translates to:
  /// **'That isn’t this account’s username.'**
  String get accountDeleteMismatch;

  /// The title of the sheet that shares a note, and the label of the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTitle;

  /// Closes the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shareClose;

  /// Says to a screen reader that a note's sharing is being read.
  ///
  /// In en, this message translates to:
  /// **'Loading sharing'**
  String get shareLoading;

  /// All the share sheet says of a locked note.
  ///
  /// In en, this message translates to:
  /// **'Locked notes, and notes in locked notebooks, can’t be shared. Remove the lock first.'**
  String get shareLockedNote;

  /// The share sheet's message while no account is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sharing lets people you choose read, comment on or edit a note with you, end-to-end encrypted. It needs a Kanso account: sign in, or create one, then share.'**
  String get shareSignedOut;

  /// Opens Settings to sign in, from the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Sign in…'**
  String get shareSignIn;

  /// The title of the card shown when a note's sharing could not be read.
  ///
  /// In en, this message translates to:
  /// **'Sharing didn’t load'**
  String get shareFailedTitle;

  /// The message of the card shown when a note's sharing could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading this note’s sharing. Try again.'**
  String get shareFailedMessage;

  /// What the share sheet says of a note that is not shared yet.
  ///
  /// In en, this message translates to:
  /// **'Invite people by their Kanso username to read, comment on or edit this note with you. It stays end-to-end encrypted: your sync server passes it on without reading it.'**
  String get shareIntro;

  /// What the share sheet says to someone a note was shared with.
  ///
  /// In en, this message translates to:
  /// **'{owner} shared this note with you. You {access}.'**
  String shareSharedWithYou(String owner, String access);

  /// What a viewer can do with a shared note, to finish 'You …'.
  ///
  /// In en, this message translates to:
  /// **'can read it'**
  String get shareAccessView;

  /// What a commenter can do with a shared note, to finish 'You …'.
  ///
  /// In en, this message translates to:
  /// **'can read it and comment on it'**
  String get shareAccessComment;

  /// What an editor can do with a shared note, to finish 'You …'.
  ///
  /// In en, this message translates to:
  /// **'can edit it'**
  String get shareAccessEdit;

  /// The hint in the field for the username of the person to invite.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get shareUsernameHint;

  /// Invites the person whose username is typed.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get shareInvite;

  /// Names the choice of role for an invitation, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'What the person you invite can do'**
  String get shareInviteRoleLabel;

  /// A person who owns a shared note.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get shareRoleOwner;

  /// A person who can edit a shared note.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get shareRoleEditor;

  /// A person who can comment on a shared note.
  ///
  /// In en, this message translates to:
  /// **'Can comment'**
  String get shareRoleCommenter;

  /// A person who can only read a shared note.
  ///
  /// In en, this message translates to:
  /// **'Can view'**
  String get shareRoleViewer;

  /// Says that a person was invited.
  ///
  /// In en, this message translates to:
  /// **'Invited {username}. The note shows for them once they accept.'**
  String shareInvited(String username);

  /// Says that the owner stopped sharing a note.
  ///
  /// In en, this message translates to:
  /// **'Sharing stopped. Everyone keeps a private copy of the note as it is.'**
  String get shareStopped;

  /// Says that the person left a shared note.
  ///
  /// In en, this message translates to:
  /// **'You left the note. Your copy of it is private now.'**
  String get shareLeft;

  /// Says that no username was typed.
  ///
  /// In en, this message translates to:
  /// **'Type the username of the person to invite.'**
  String get shareProblemNameMissing;

  /// Says that no invite link was typed.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite link first.'**
  String get shareProblemLinkMissing;

  /// Says that the sync server could not be reached while sharing.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach your sync server. Check your connection and try again.'**
  String get shareProblemOffline;

  /// Says that the account signed the device out while sharing.
  ///
  /// In en, this message translates to:
  /// **'Your account signed this device out. Sign in again to share.'**
  String get shareProblemSignedOut;

  /// Says that a step of sharing failed for no reason the person can act on.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get shareProblemUnexpected;

  /// The label above the people a note is shared with.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get sharePeople;

  /// Says that a person has not accepted their invitation.
  ///
  /// In en, this message translates to:
  /// **'Invited, hasn’t accepted yet'**
  String get shareMemberInvited;

  /// Says that a person declined their invitation.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get shareMemberDeclined;

  /// Says that a person left the note.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get shareMemberLeft;

  /// Marks the person's own row in the list of people.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get shareMemberYou;

  /// Says that a person's keys changed or could not be checked.
  ///
  /// In en, this message translates to:
  /// **'Can’t be checked'**
  String get shareMemberUnchecked;

  /// Says that a person's fingerprint was compared and matches.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint verified'**
  String get shareMemberVerified;

  /// Reviews the new keys of a person whose keys changed.
  ///
  /// In en, this message translates to:
  /// **'Accept the new key'**
  String get shareMemberAcceptKey;

  /// Removes a person from a shared note, or cancels their invitation.
  ///
  /// In en, this message translates to:
  /// **'Remove from note'**
  String get shareMemberRemove;

  /// Names the button that changes a person's role, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Change what {username} can do'**
  String shareMemberRoleLabel(String username);

  /// The label above the people who asked to join through a link.
  ///
  /// In en, this message translates to:
  /// **'Asked to join'**
  String get shareRequests;

  /// Says that a person asked to join through a link.
  ///
  /// In en, this message translates to:
  /// **'{username} asked to join'**
  String shareRequestAsked(String username);

  /// Under a request to join: the role the link gives and the person's fingerprint.
  ///
  /// In en, this message translates to:
  /// **'{role} · Fingerprint {fingerprint}'**
  String shareRequestDetail(String role, String fingerprint);

  /// Lets in a person who asked to join.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get shareApprove;

  /// Turns away a person who asked to join, or declines an invitation.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get shareDecline;

  /// The label above a note's invite links.
  ///
  /// In en, this message translates to:
  /// **'Invite links'**
  String get shareLinks;

  /// An invite link that has expired.
  ///
  /// In en, this message translates to:
  /// **'{role}, expired'**
  String shareLinkExpired(String role);

  /// An invite link and how long it still works.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{role}, for 1 more day} other{{role}, for {days} more days}}'**
  String shareLinkDaysLeft(String role, int days);

  /// Cancels an invite link.
  ///
  /// In en, this message translates to:
  /// **'Cancel link'**
  String get shareLinkCancel;

  /// Makes an invite link.
  ///
  /// In en, this message translates to:
  /// **'Make link'**
  String get shareLinkMake;

  /// Names the choice of role for a link, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'What people who join with the link can do'**
  String get shareLinkRoleLabel;

  /// Names the choice of days for a link, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'How long the link works'**
  String get shareLinkDaysLabel;

  /// How many days a link works.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String shareLinkDays(int days);

  /// Names the made link, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get shareLinkAddress;

  /// Copies the invite link.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get shareLinkCopy;

  /// Says that the invite link was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get shareLinkCopied;

  /// Sends the invite link through the system's share sheet.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get shareLinkSend;

  /// Says what an invite link does and that it can be seen once.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can ask to join; you approve each of them here. Copy it now: it can’t be shown again.'**
  String get shareLinkNote;

  /// Stops sharing a note.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get shareStop;

  /// Confirms stopping the sharing of a note.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing for everyone'**
  String get shareStopEveryone;

  /// Leaves a shared note.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get shareLeave;

  /// Confirms leaving a shared note.
  ///
  /// In en, this message translates to:
  /// **'Leave the note'**
  String get shareLeaveNote;

  /// Warns before the owner stops sharing.
  ///
  /// In en, this message translates to:
  /// **'Stopping sharing ends the note for everyone in it. Each of them keeps a private copy of it as it is now.'**
  String get shareStopWarning;

  /// Warns before the person leaves a shared note.
  ///
  /// In en, this message translates to:
  /// **'Leaving takes you out of the note. You keep a private copy of it as it is now.'**
  String get shareLeaveWarning;

  /// Cancels stopping or leaving.
  ///
  /// In en, this message translates to:
  /// **'Keep sharing'**
  String get shareKeepSharing;

  /// Goes back from a question about someone's keys.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get shareBack;

  /// Asks the person to compare a fingerprint before the first share with someone.
  ///
  /// In en, this message translates to:
  /// **'You’re sharing with {username} for the first time. Compare this fingerprint with the one they see in Settings › Account, in person or on a call. If it matches, nobody is standing between you.'**
  String shareVerifyIntro(String username);

  /// Marks a fingerprint as compared and invites the person.
  ///
  /// In en, this message translates to:
  /// **'Mark as verified and invite'**
  String get shareVerifyConfirm;

  /// Invites the person without comparing their fingerprint; it stays unverified.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get shareInviteUnverified;

  /// Warns that someone's keys changed.
  ///
  /// In en, this message translates to:
  /// **'{username}’s keys changed since you last shared with them. That happens when they set up their account again, and also when someone tries to read what you share. Ask them which fingerprint they see now before you trust it.'**
  String shareKeyChangedIntro(String username);

  /// The label above the fingerprint pinned before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get shareKeyBefore;

  /// The label above the fingerprint the server gives now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get shareKeyNow;

  /// Pins the new keys of someone whose keys changed.
  ///
  /// In en, this message translates to:
  /// **'Trust the new keys'**
  String get shareKeyTrust;

  /// Turns down inviting someone whose keys changed.
  ///
  /// In en, this message translates to:
  /// **'Don’t invite'**
  String get shareKeyDontInvite;

  /// Leaves the question about a member's new keys.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get shareKeyNotNow;

  /// Names a fingerprint, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'{username}’s fingerprint'**
  String shareFingerprintLabel(String username);

  /// The title of the screen of invitations, and the library's row for it.
  ///
  /// In en, this message translates to:
  /// **'Shared with you'**
  String get sharedWithYouTitle;

  /// The title of the empty list of invitations.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared with you'**
  String get sharedWithYouEmptyTitle;

  /// The message of the empty list of invitations.
  ///
  /// In en, this message translates to:
  /// **'When someone shares a note with you, it waits here until you accept it.'**
  String get sharedWithYouEmptyMessage;

  /// The title shown while no account is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get shared notes'**
  String get sharedWithYouSignedOutTitle;

  /// The message shown while no account is signed in.
  ///
  /// In en, this message translates to:
  /// **'Notes other people share with you reach this phone once it is signed in to a Kanso account. Sign in from Settings.'**
  String get sharedWithYouSignedOutMessage;

  /// The title of the card shown when invitations could not be read.
  ///
  /// In en, this message translates to:
  /// **'Shared notes didn’t load'**
  String get sharedWithYouFailedTitle;

  /// The message of the card shown when invitations could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong looking for notes shared with you. Try again.'**
  String get sharedWithYouFailedMessage;

  /// Says to a screen reader that invitations are being read.
  ///
  /// In en, this message translates to:
  /// **'Loading shared notes'**
  String get sharedWithYouLoading;

  /// The title of an invitation; the note's own title is sealed until it is accepted.
  ///
  /// In en, this message translates to:
  /// **'A note from {from}'**
  String sharedInvitationFrom(String from);

  /// Accepts an invitation to a shared note.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get sharedAccept;

  /// Opens the screen that joins a note with an invite link.
  ///
  /// In en, this message translates to:
  /// **'Join with a link'**
  String get sharedJoinWithLink;

  /// The title of the screen that joins a note with an invite link.
  ///
  /// In en, this message translates to:
  /// **'Join with a link'**
  String get joinTitle;

  /// Says what joining with a link does.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite link you were sent. The note’s owner lets you in, and the note comes to your library once they do.'**
  String get joinMessage;

  /// The hint in the field for an invite link.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get joinHint;

  /// Asks to join the note an invite link is for.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinButton;

  /// Says who was asked to let the person in.
  ///
  /// In en, this message translates to:
  /// **'Asked {owner} to let you in. The note shows in your library once they approve.'**
  String joinAsked(String owner);

  /// Goes back to an empty field to join another note.
  ///
  /// In en, this message translates to:
  /// **'Join another note'**
  String get joinAnother;

  /// The label above the community's themes on the theme page.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryTitle;

  /// The hint in the gallery's search field.
  ///
  /// In en, this message translates to:
  /// **'Search themes'**
  String get gallerySearchHint;

  /// Clears the gallery's search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get gallerySearchClear;

  /// Names the choice of order, to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Order of the themes'**
  String get galleryFilterLabel;

  /// Orders the gallery's themes by how many installed them.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get galleryFilterPopular;

  /// Orders the gallery's themes by when they were updated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get galleryFilterRecent;

  /// A badge on a theme made by Kanso.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get galleryBadgeOfficial;

  /// A badge on a theme made by the community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get galleryBadgeCommunity;

  /// A badge on a theme that draws icons rather than colours.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get galleryBadgeIcons;

  /// A badge on an installed theme the catalog withdrew.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get galleryBadgeWithdrawn;

  /// Who made a theme.
  ///
  /// In en, this message translates to:
  /// **'by {author}'**
  String galleryBy(String author);

  /// A theme's version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String galleryVersion(String version);

  /// How many times a theme was installed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 install} other{{count} installs}}'**
  String galleryInstalls(int count);

  /// Installs a theme from the gallery.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get galleryInstall;

  /// Says that a theme from the gallery is installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get galleryInstalled;

  /// Updates an installed theme to the gallery's newer version.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get galleryUpdate;

  /// Removes an installed theme.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get galleryRemove;

  /// Says that a theme is being installed.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get galleryInstalling;

  /// Says that a theme is being updated.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get galleryUpdating;

  /// Says that a theme is being removed.
  ///
  /// In en, this message translates to:
  /// **'Removing…'**
  String get galleryRemoving;

  /// Says that a theme can't be installed by this version.
  ///
  /// In en, this message translates to:
  /// **'Needs a newer Kanso'**
  String get galleryNeedsNewer;

  /// Says to a screen reader that the gallery is being read.
  ///
  /// In en, this message translates to:
  /// **'Loading the gallery'**
  String get galleryLoading;

  /// The title of the card shown when the gallery could not be read.
  ///
  /// In en, this message translates to:
  /// **'The gallery didn’t load'**
  String get galleryFailedTitle;

  /// The message of the card shown when the gallery could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the theme gallery. Check your connection and try again.'**
  String get galleryFailedMessage;

  /// Says that the gallery shown may be old.
  ///
  /// In en, this message translates to:
  /// **'Showing the last list. Couldn’t reach the gallery just now.'**
  String get galleryStale;

  /// Says that the gallery is being fetched again.
  ///
  /// In en, this message translates to:
  /// **'Checking for new themes…'**
  String get galleryRefreshing;

  /// The title shown when a search finds no theme.
  ///
  /// In en, this message translates to:
  /// **'No themes match'**
  String get galleryNoResultsTitle;

  /// The message shown when a search finds no theme.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the gallery matches “{query}”. Try another word.'**
  String galleryNoResultsMessage(String query);

  /// The title shown when the gallery has no themes.
  ///
  /// In en, this message translates to:
  /// **'The gallery is empty'**
  String get galleryEmptyTitle;

  /// The message shown when the gallery has no themes.
  ///
  /// In en, this message translates to:
  /// **'There are no themes to show yet.'**
  String get galleryEmptyMessage;

  /// Says that the gallery could not be reached while installing.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the gallery. Check your connection and try again.'**
  String get galleryProblemOffline;

  /// Says that installing or removing a theme failed for no reason the person can act on.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get galleryProblemUnexpected;

  /// Reads the invitations again, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'Look for new shared notes'**
  String get sharedWithYouRefresh;

  /// The title of the card that says a request to join was sent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get joinSentTitle;

  /// When something happened under a minute ago, after “Synced” or “Edited”.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// When something happened, minutes ago.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String timeMinutesAgo(int minutes);

  /// When something happened, hours ago.
  ///
  /// In en, this message translates to:
  /// **'{hours} h ago'**
  String timeHoursAgo(int hours);

  /// When something happened earlier today, more than a day ago by the clock.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get timeToday;

  /// When something happened yesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get timeYesterday;

  /// When paused sync starts again, later today, after “Sync resumes”.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String timeResumeAt(String time);

  /// When paused sync starts again, tomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String timeResumeTomorrow(String time);

  /// When paused sync starts again, on a later day.
  ///
  /// In en, this message translates to:
  /// **'on {day} at {time}'**
  String timeResumeOn(String day, String time);

  /// The Settings switch that lets Kanso sync on its own.
  ///
  /// In en, this message translates to:
  /// **'Sync automatically'**
  String get settingsSyncAutomatically;

  /// Under the Sync automatically switch: when Kanso syncs on its own.
  ///
  /// In en, this message translates to:
  /// **'In the background, and soon after you edit.'**
  String get settingsSyncAutomaticallyDetail;

  /// The Settings row that chooses how often Kanso syncs on its own.
  ///
  /// In en, this message translates to:
  /// **'Sync every'**
  String get settingsSyncEvery;

  /// The title of the sheet of how often Kanso syncs on its own.
  ///
  /// In en, this message translates to:
  /// **'Sync every'**
  String get settingsSyncEveryTitle;

  /// The title of a shared note's comments sheet.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// What the comments button in a shared note's top bar does, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Comments} =1{Comments, 1 open} other{Comments, {count} open}}'**
  String commentsButton(int count);

  /// The heading over the comments whose words were deleted.
  ///
  /// In en, this message translates to:
  /// **'Orphaned'**
  String get commentsOrphaned;

  /// Says that a note that isn't shared has no comments.
  ///
  /// In en, this message translates to:
  /// **'Comments are for shared notes'**
  String get commentsNotShared;

  /// Under the title that says comments are for shared notes.
  ///
  /// In en, this message translates to:
  /// **'Share this note to talk it over with others.'**
  String get commentsNotSharedHint;

  /// Says that nobody has commented on a shared note.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get commentsEmpty;

  /// How to comment, under No comments yet, for someone who may comment.
  ///
  /// In en, this message translates to:
  /// **'Select some words, then choose Comment.'**
  String get commentsEmptyHint;

  /// Under No comments yet, for someone who may only read the note.
  ///
  /// In en, this message translates to:
  /// **'Nobody has commented on this note yet.'**
  String get commentsEmptyHintReader;

  /// After when a comment was written, when it was edited since.
  ///
  /// In en, this message translates to:
  /// **' · Edited'**
  String get commentEditedSuffix;

  /// After when a comment was written, while it is on its way to the others.
  ///
  /// In en, this message translates to:
  /// **' · Sending…'**
  String get commentSendingSuffix;

  /// Marks a resolved comment.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get commentResolvedMark;

  /// Marks a comment as dealt with.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get commentResolve;

  /// Opens a resolved comment again.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get commentReopen;

  /// Changes the words of one of the person's comments.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commentEdit;

  /// Deletes one of the person's comments.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commentDelete;

  /// Asks once before a comment is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment? It goes for everyone in the note.'**
  String get commentDeleteWarning;

  /// The title of the sheet that changes a comment's words.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get commentEditTitle;

  /// Saves a comment's new words.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commentSave;

  /// The title of the sheet that comments on the selected words.
  ///
  /// In en, this message translates to:
  /// **'Comment on the selection'**
  String get commentNewTitle;

  /// Sends a new comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentNewAction;

  /// The hint in the empty comment field.
  ///
  /// In en, this message translates to:
  /// **'Your comment'**
  String get commentHint;

  /// The text menu's button that comments on the selected words of a shared note.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get menuComment;

  /// The first words of a shared note's status line.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get sharedStatusShared;

  /// In a shared note's status line: this account may not change the text.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get sharedStatusReadOnly;

  /// In a shared note's status line: edits cross between people within a moment.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get sharedStatusLive;

  /// In a shared note's status line: the note's room is not connected.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get sharedStatusOffline;

  /// In a shared note's status line: the note uses more than 80% of its size limit.
  ///
  /// In en, this message translates to:
  /// **'Near this shared note\'s size limit'**
  String get sharedStatusNearLimit;

  /// The status line of a note whose sharing ended while it was open.
  ///
  /// In en, this message translates to:
  /// **'Private copy · No longer shared'**
  String get sharedStatusPrivateCopy;

  /// The banner over a shared note: the newest thing that couldn't be done, and how many more there are.
  ///
  /// In en, this message translates to:
  /// **'{message} ({count, plural, =1{1 more} other{{count} more}})'**
  String sharedProblemsMore(String message, int count);

  /// Clears the banner of a shared note's problems.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get sharedProblemsDismiss;

  /// Shown while today's daily note is found or made.
  ///
  /// In en, this message translates to:
  /// **'Opening today’s note'**
  String get dailyNoteLoading;

  /// The title of the card shown when today's daily note could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Today’s note didn’t open'**
  String get dailyNoteFailedTitle;

  /// The message of the card shown when today's daily note could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong opening today’s note on this phone. Try again.'**
  String get dailyNoteFailedMessage;

  /// The row of the capture sheet that takes a photo with the camera and saves or attaches it.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get captureTakePhoto;

  /// The row of the capture sheet that picks photos from the phone's library.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get captureChoosePhotos;

  /// The row of the capture sheet that picks PDFs from the phone's files.
  ///
  /// In en, this message translates to:
  /// **'Attach PDF'**
  String get captureAttachPdf;

  /// The editor's attach sheet: writes an image's Markdown to fill in by hand.
  ///
  /// In en, this message translates to:
  /// **'Image link'**
  String get captureImageLink;

  /// Said when a picked file couldn't be attached for a reason the library didn't put in words.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t attach that file.'**
  String get captureAttachFailed;

  /// Says how a locked note is opened and when it locks.
  ///
  /// In en, this message translates to:
  /// **'Unlock it to read and edit. It locks again after {minutes} minutes or when you leave Kanso.'**
  String lockedMessage(int minutes);

  /// Unlocks a locked note with a biometric; method is Face ID, Touch ID or fingerprint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with {method}'**
  String lockedUnlockWith(String method);

  /// Unlocks a note with the lock password instead.
  ///
  /// In en, this message translates to:
  /// **'Use password'**
  String get lockedUsePassword;

  /// Said when a biometric check failed.
  ///
  /// In en, this message translates to:
  /// **'{method} didn\'t work. Use your lock password instead.'**
  String lockedBiometricFailed(String method);

  /// Said when the enrolled biometrics changed.
  ///
  /// In en, this message translates to:
  /// **'Your biometrics changed, so {method} no longer opens locked notes. Use your lock password, then turn {method} on again in Settings.'**
  String lockedInvalidated(String method);

  /// The name of Face ID.
  ///
  /// In en, this message translates to:
  /// **'Face ID'**
  String get biometricFaceId;

  /// The name of Touch ID.
  ///
  /// In en, this message translates to:
  /// **'Touch ID'**
  String get biometricTouchId;

  /// The name of Optic ID.
  ///
  /// In en, this message translates to:
  /// **'Optic ID'**
  String get biometricOpticId;

  /// The name of fingerprint unlock on Android.
  ///
  /// In en, this message translates to:
  /// **'fingerprint'**
  String get biometricFingerprint;

  /// The name of face unlock on Android.
  ///
  /// In en, this message translates to:
  /// **'face unlock'**
  String get biometricFace;

  /// The name of iris unlock on Android.
  ///
  /// In en, this message translates to:
  /// **'iris unlock'**
  String get biometricIris;

  /// The generic name of biometric unlock.
  ///
  /// In en, this message translates to:
  /// **'biometrics'**
  String get biometricGeneric;

  /// The text of the biometric prompt that unlocks notes.
  ///
  /// In en, this message translates to:
  /// **'Unlock your locked notes'**
  String get biometricReasonUnlock;

  /// The text of the biometric prompt that turns biometric unlock on.
  ///
  /// In en, this message translates to:
  /// **'Use it to unlock your locked notes on this device'**
  String get biometricReasonEnroll;

  /// The label of the lock password field.
  ///
  /// In en, this message translates to:
  /// **'Lock password'**
  String get lockFieldPassword;

  /// The hint under a new lock password.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get lockFieldPasswordHint;

  /// The label of the field that repeats a password.
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get lockFieldAgain;

  /// The label of the field for the current lock password.
  ///
  /// In en, this message translates to:
  /// **'Current lock password'**
  String get lockFieldCurrent;

  /// The label of the field for the new lock password.
  ///
  /// In en, this message translates to:
  /// **'New lock password'**
  String get lockFieldNew;

  /// Closes a lock sheet without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lockCancel;

  /// Said when the lock password is wrong.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t the lock password.'**
  String get lockWrongPassword;

  /// Said when the two typed passwords differ.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get lockMismatch;

  /// Said when the two typed new passwords differ.
  ///
  /// In en, this message translates to:
  /// **'The new passwords don\'t match.'**
  String get lockNewMismatch;

  /// Said when a new lock password is too short.
  ///
  /// In en, this message translates to:
  /// **'The lock password needs at least 8 characters.'**
  String get lockTooShort;

  /// Said when a lock action failed for a reason with no better words.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get lockActionFailed;

  /// The title of the sheet that asks for the lock password to open a note.
  ///
  /// In en, this message translates to:
  /// **'Unlock note'**
  String get lockUnlockNoteTitle;

  /// The title of the sheet that asks for the lock password to open a notebook.
  ///
  /// In en, this message translates to:
  /// **'Unlock notebook'**
  String get lockUnlockNotebookTitle;

  /// Says why a notebook asks for the lock password.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is locked. Its notes open with your lock password.'**
  String lockUnlockNotebookMessage(String name);

  /// Opens the locked notes with the password typed.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlockButton;

  /// The title of the sheet that makes the lock password.
  ///
  /// In en, this message translates to:
  /// **'Set a lock password'**
  String get lockSetTitle;

  /// Explains the lock password.
  ///
  /// In en, this message translates to:
  /// **'Locked notes open with this password, on this device and any other that syncs with it. Kanso can\'t recover it: forget it, and the notes locked with it can\'t be read.'**
  String get lockSetMessage;

  /// Sets the lock password and locks.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockSetButton;

  /// The note menu action that locks the note.
  ///
  /// In en, this message translates to:
  /// **'Lock note…'**
  String get lockNoteMenu;

  /// The title of the sheet that asks for the lock password to lock a note.
  ///
  /// In en, this message translates to:
  /// **'Lock note'**
  String get lockNoteAskTitle;

  /// The title of the sheet that confirms locking a note.
  ///
  /// In en, this message translates to:
  /// **'Lock this note?'**
  String get lockNoteConfirmTitle;

  /// Explains what locking a note does.
  ///
  /// In en, this message translates to:
  /// **'Its text is sealed, and its earlier versions are deleted. It stays open until the locked notes lock again.'**
  String get lockNoteConfirmMessage;

  /// The title of the sheet that asks for the lock password to lock a notebook.
  ///
  /// In en, this message translates to:
  /// **'Lock notebook'**
  String get lockNotebookAskTitle;

  /// The title of the sheet that confirms locking a notebook.
  ///
  /// In en, this message translates to:
  /// **'Lock this notebook?'**
  String get lockNotebookConfirmTitle;

  /// Explains what locking a notebook does.
  ///
  /// In en, this message translates to:
  /// **'Every note in it is sealed, and new notes added to it are sealed too.'**
  String get lockNotebookConfirmMessage;

  /// The notebook menu action that locks the notebook.
  ///
  /// In en, this message translates to:
  /// **'Lock Notebook…'**
  String get lockNotebookMenu;

  /// The note menu action that removes the lock.
  ///
  /// In en, this message translates to:
  /// **'Remove lock…'**
  String get lockRemoveNoteMenu;

  /// The notebook menu action that removes the lock.
  ///
  /// In en, this message translates to:
  /// **'Remove Notebook Lock…'**
  String get lockRemoveNotebookMenu;

  /// The notebook menu action that opens a locked notebook.
  ///
  /// In en, this message translates to:
  /// **'Unlock notebook…'**
  String get lockUnlockNotebookMenu;

  /// Closes every locked note.
  ///
  /// In en, this message translates to:
  /// **'Lock notes now'**
  String get lockNowMenu;

  /// The title of the sheet that confirms removing a note's lock.
  ///
  /// In en, this message translates to:
  /// **'Remove the lock?'**
  String get lockRemoveNoteTitle;

  /// Explains what removing a note's lock does.
  ///
  /// In en, this message translates to:
  /// **'The note\'s text is kept as plain text again: search, backlinks, tasks and the local API can read it. Its pictures and files are decrypted again too; one that another locked note also shows is copied, so that note keeps its sealed copy.'**
  String get lockRemoveNoteMessage;

  /// The title of the sheet that confirms removing a notebook's lock.
  ///
  /// In en, this message translates to:
  /// **'Remove the notebook\'s lock?'**
  String get lockRemoveNotebookTitle;

  /// Explains what removing a notebook's lock does.
  ///
  /// In en, this message translates to:
  /// **'Notes put in “{name}” from now on aren\'t locked. The notes in it now stay locked: remove a note\'s lock to keep its text as plain text again.'**
  String lockRemoveNotebookMessage(String name);

  /// Removes the lock.
  ///
  /// In en, this message translates to:
  /// **'Remove Lock'**
  String get lockRemoveButton;

  /// Said when a lock can't be removed because the notes are closed.
  ///
  /// In en, this message translates to:
  /// **'Unlock the notes first, then try again.'**
  String get lockRemoveClosed;

  /// What the note's menu button does.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get lockMoreMenu;

  /// The title of the note's menu.
  ///
  /// In en, this message translates to:
  /// **'Note actions'**
  String get lockMoreTitle;

  /// The title of the notebook's menu.
  ///
  /// In en, this message translates to:
  /// **'Notebook actions'**
  String get lockNotebookMenuTitle;

  /// What a screen reader says of a locked note.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get noteRowLocked;

  /// What a screen reader says of a locked note that is open.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get noteRowUnlocked;

  /// The line a locked note's row shows while it is open.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get noteListUnlocked;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Locked notes'**
  String get settingsLockedNotes;

  /// The switch to unlock notes with a biometric.
  ///
  /// In en, this message translates to:
  /// **'Unlock with {method}'**
  String settingsUnlockWith(String method);

  /// How long until the locked notes lock again.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get settingsLockAfter;

  /// A number of minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String settingsTenMinutes(int minutes);

  /// Opens the sheet that changes the lock password.
  ///
  /// In en, this message translates to:
  /// **'Change lock password…'**
  String get settingsChangeLockPassword;

  /// Closes every locked note.
  ///
  /// In en, this message translates to:
  /// **'Lock notes now'**
  String get settingsLockNow;

  /// Said when biometrics are turned on while the notes are closed.
  ///
  /// In en, this message translates to:
  /// **'Unlock a locked note with your lock password first, then turn on {method}.'**
  String settingsBiometricsClosed(String method);

  /// Said after biometric unlock was turned on.
  ///
  /// In en, this message translates to:
  /// **'{method} now unlocks your locked notes on this device.'**
  String settingsBiometricsOn(String method);

  /// Said after biometric unlock was turned off.
  ///
  /// In en, this message translates to:
  /// **'Locked notes open with the lock password again on this device.'**
  String get settingsBiometricsOff;

  /// Said when biometric unlock could not be turned on.
  ///
  /// In en, this message translates to:
  /// **'{method} could not be turned on.'**
  String settingsBiometricsFailed(String method);

  /// The title of the sheet that changes the lock password.
  ///
  /// In en, this message translates to:
  /// **'Change lock password'**
  String get lockChangeTitle;

  /// Explains changing the lock password.
  ///
  /// In en, this message translates to:
  /// **'Every locked note is sealed again with the new password. Kanso can\'t recover it.'**
  String get lockChangeMessage;

  /// Changes the lock password.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get lockChangeButton;

  /// Says how many locked items kept the old password.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 locked note or notebook didn\'t open with the current password and kept it.} other{{count} locked notes or notebooks didn\'t open with the current password and kept it.}}'**
  String lockChangeKept(int count);

  /// The title of the offer to turn on biometric unlock.
  ///
  /// In en, this message translates to:
  /// **'Use {method}?'**
  String lockOfferTitle(String method);

  /// The offer to turn on biometric unlock.
  ///
  /// In en, this message translates to:
  /// **'Use {method} to unlock your locked notes on this device? The password still works, and other devices need it.'**
  String lockOfferMessage(String method);

  /// Accepts the offer of biometric unlock.
  ///
  /// In en, this message translates to:
  /// **'Use {method}'**
  String lockOfferAccept(String method);

  /// Declines the offer of biometric unlock.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get lockOfferDecline;

  /// Closes a lock sheet that has told its result.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get lockDone;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import notes'**
  String get importTitle;

  /// No description provided for @importEmptyButton.
  ///
  /// In en, this message translates to:
  /// **'Import notes'**
  String get importEmptyButton;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'Bring notes in from another app. Kanso only reads what you choose, and importing again updates the notes it made without undoing your edits.'**
  String get importIntro;

  /// The row that opens the guide to bringing Apple Notes onto a phone or tablet.
  ///
  /// In en, this message translates to:
  /// **'Apple Notes'**
  String get importAppleNotesRow;

  /// The title of the guide to bringing Apple Notes onto a phone or tablet.
  ///
  /// In en, this message translates to:
  /// **'Import Apple Notes'**
  String get importAppleNotesTitle;

  /// Explains why there is no one-tap import of Apple Notes on a phone.
  ///
  /// In en, this message translates to:
  /// **'Apple Notes doesn’t let other apps read its library on iPhone and iPad. These are the ways across.'**
  String get importAppleNotesIntro;

  /// The first option: the Mac imports Apple Notes and sync brings the notes to the phone.
  ///
  /// In en, this message translates to:
  /// **'Import on your Mac and sync (recommended)'**
  String get importAppleNotesMacTitle;

  /// Says how to import Apple Notes on a Mac and what comes across.
  ///
  /// In en, this message translates to:
  /// **'On your Mac, open Kanso and choose File › Import… › Apple Notes. Sync brings everything here: folders, checklists, tables, scans, drawings and attachments. Locked notes can’t be read; Kanso lists them.'**
  String get importAppleNotesMacBody;

  /// The second option: sharing single notes from the Notes app to Kanso.
  ///
  /// In en, this message translates to:
  /// **'Share notes one at a time'**
  String get importAppleNotesShareTitle;

  /// Says how to share a note from Apple Notes to Kanso.
  ///
  /// In en, this message translates to:
  /// **'In Notes, open a note, tap Share, then choose Kanso. It arrives in your Inbox as a Markdown note with its checklists and images.'**
  String get importAppleNotesShareBody;

  /// The third option: notes exported from Apple Notes as files.
  ///
  /// In en, this message translates to:
  /// **'Choose exported files'**
  String get importAppleNotesFilesTitle;

  /// Says what exported files can be imported and where they go.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder or .zip of notes exported as PDF, RTF, HTML, text or Markdown. They go in an Apple Notes notebook, with the folders you had inside it.'**
  String get importAppleNotesFilesBody;

  /// The button that opens the picker for notes exported from Apple Notes.
  ///
  /// In en, this message translates to:
  /// **'Choose exported files'**
  String get importAppleNotesFilesAction;

  /// The link to the help page about bringing Apple Notes across.
  ///
  /// In en, this message translates to:
  /// **'Read more in Help'**
  String get importAppleNotesHelp;

  /// No description provided for @importSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Import from'**
  String get importSourcesLabel;

  /// No description provided for @importPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get importPickFile;

  /// No description provided for @importPickFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get importPickFolder;

  /// No description provided for @importPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from {source}'**
  String importPickTitle(Object source);

  /// No description provided for @importPicking.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your choice…'**
  String get importPicking;

  /// No description provided for @importReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading your notes'**
  String get importReadingTitle;

  /// No description provided for @importReadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing is written yet.'**
  String get importReadingMessage;

  /// No description provided for @importWritingTitle.
  ///
  /// In en, this message translates to:
  /// **'Importing'**
  String get importWritingTitle;

  /// No description provided for @importWritingMessage.
  ///
  /// In en, this message translates to:
  /// **'Keep Kanso open until it finishes.'**
  String get importWritingMessage;

  /// No description provided for @importSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get importSummaryTitle;

  /// No description provided for @importSummaryFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String importSummaryFrom(Object name);

  /// No description provided for @importSummaryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import'**
  String get importSummaryEmptyTitle;

  /// No description provided for @importSummaryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Kanso found no notes in {name}.'**
  String importSummaryEmptyMessage(Object name);

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importButton;

  /// No description provided for @importChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get importChooseAnother;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get importDoneTitle;

  /// No description provided for @importOpenFirst.
  ///
  /// In en, this message translates to:
  /// **'Open the first note'**
  String get importOpenFirst;

  /// No description provided for @importDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importDoneButton;

  /// No description provided for @importSkippedTitle.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get importSkippedTitle;

  /// No description provided for @importRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not imported'**
  String get importRejectedTitle;

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The import didn’t finish'**
  String get importFailedTitle;

  /// No description provided for @importTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get importTryAgain;

  /// No description provided for @importProblemPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t read what you chose. Try choosing it again.'**
  String get importProblemPickFailed;

  /// No description provided for @importProblemNotAnExport.
  ///
  /// In en, this message translates to:
  /// **'That file isn’t an export Kanso can read.'**
  String get importProblemNotAnExport;

  /// No description provided for @importProblemUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get importProblemUnexpected;

  /// No description provided for @openedDocumentsFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The file wasn’t opened'**
  String get openedDocumentsFailedTitle;

  /// No description provided for @openedDocumentsFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t add it to your notes. Try opening it again.'**
  String get openedDocumentsFailedMessage;

  /// No description provided for @openedDocumentsProblemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Some files weren’t opened'**
  String get openedDocumentsProblemsTitle;

  /// No description provided for @openedDocumentsOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get openedDocumentsOk;

  /// The title of the screen that lists the library's backups, and its row in Settings.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backupsTitle;

  /// The daily backup schedule and retention shown beside Backups in Settings.
  ///
  /// In en, this message translates to:
  /// **'Once a day · last 14'**
  String get backupsSchedule;

  /// How many backups there are, as the value of the Backups row in Settings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None yet} =1{1 backup} other{{count} backups}}'**
  String backupsCount(int count);

  /// Says how the backups work, at the top of the Backups screen. The same words as the engine's phone summary.
  ///
  /// In en, this message translates to:
  /// **'Kanso backs up its database on this device once a day and keeps the last 14. A backup made with Back up now is kept until you delete it here.'**
  String get backupsSummary;

  /// The button that makes a backup right away.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupsBackUpNow;

  /// What the Back up now button says while it works.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backupsBackingUp;

  /// The header over the list of backups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backupsListHeader;

  /// Says a backup was made by the daily schedule, which keeps the last 14.
  ///
  /// In en, this message translates to:
  /// **'Daily backup'**
  String get backupsKindDaily;

  /// Says a backup was made on request and is kept until it is deleted.
  ///
  /// In en, this message translates to:
  /// **'Made with Back up now'**
  String get backupsKindManual;

  /// A backup's second line: how it was made and how big it is.
  ///
  /// In en, this message translates to:
  /// **'{kind} · {size}'**
  String backupsKindManualKept(String kind, String size);

  /// The label of the button that deletes a backup made on request.
  ///
  /// In en, this message translates to:
  /// **'Delete backup'**
  String get backupsDelete;

  /// The title of the empty list of backups.
  ///
  /// In en, this message translates to:
  /// **'No backups yet'**
  String get backupsEmptyTitle;

  /// What the empty list of backups says to do.
  ///
  /// In en, this message translates to:
  /// **'Back up now makes one right away.'**
  String get backupsEmptyMessage;

  /// What a screen reader says while the backups are read.
  ///
  /// In en, this message translates to:
  /// **'Reading the backups'**
  String get backupsLoading;

  /// The title of the card shown when the backups could not be listed.
  ///
  /// In en, this message translates to:
  /// **'The backups couldn’t be read'**
  String get backupsFailedTitle;

  /// The message of the card shown when the backups could not be listed.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get backupsFailedMessage;

  /// Says a backup was made on request.
  ///
  /// In en, this message translates to:
  /// **'The backup was made.'**
  String get backupsNoticeMadeNow;

  /// Says a backup made on request was deleted.
  ///
  /// In en, this message translates to:
  /// **'The backup was deleted.'**
  String get backupsNoticeDeleted;

  /// Says the daily backup, made when the app opened, failed.
  ///
  /// In en, this message translates to:
  /// **'Today’s backup couldn’t be made.'**
  String get backupsProblemDaily;

  /// Says Back up now failed.
  ///
  /// In en, this message translates to:
  /// **'The backup couldn’t be made.'**
  String get backupsProblemBackUp;

  /// Says deleting a backup failed.
  ///
  /// In en, this message translates to:
  /// **'The backup couldn’t be deleted.'**
  String get backupsProblemDelete;

  /// Says the list could not be read again; the one shown is the last that was read.
  ///
  /// In en, this message translates to:
  /// **'The list of backups couldn’t be updated.'**
  String get backupsProblemList;

  /// The title of the sheet that asks to confirm deleting a backup.
  ///
  /// In en, this message translates to:
  /// **'Delete this backup?'**
  String get backupsDeleteTitle;

  /// What the sheet that confirms deleting a backup says; {when} is the day and time it was made.
  ///
  /// In en, this message translates to:
  /// **'The backup made {when} is deleted from this device. This can’t be undone.'**
  String backupsDeleteMessage(String when);

  /// The button that deletes the backup.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get backupsDeleteConfirm;

  /// The button that keeps the backup.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backupsDeleteCancel;

  /// A size in bytes.
  ///
  /// In en, this message translates to:
  /// **'{size} B'**
  String fileSizeBytes(String size);

  /// A size in kilobytes.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String fileSizeKilobytes(String size);

  /// A size in megabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String fileSizeMegabytes(String size);

  /// A size in gigabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} GB'**
  String fileSizeGigabytes(String size);

  /// The row of a note's info sheet that opens the note's earlier versions.
  ///
  /// In en, this message translates to:
  /// **'Show history'**
  String get noteInfoHistory;

  /// The title of the screen that lists a note's earlier versions.
  ///
  /// In en, this message translates to:
  /// **'Note history'**
  String get historyTitle;

  /// Closes the history.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get historyClose;

  /// What a screen reader says while a note's history is read.
  ///
  /// In en, this message translates to:
  /// **'Reading the history'**
  String get historyLoading;

  /// The title shown when a note has no saved versions.
  ///
  /// In en, this message translates to:
  /// **'No earlier versions yet'**
  String get historyEmptyTitle;

  /// What the empty history says about when versions are kept.
  ///
  /// In en, this message translates to:
  /// **'Kanso keeps one every few minutes while you edit, and one before every change made elsewhere.'**
  String get historyEmptyMessage;

  /// The title of the card shown when a note's history could not be read.
  ///
  /// In en, this message translates to:
  /// **'The history couldn’t be read'**
  String get historyFailedTitle;

  /// The message of the card shown when a note's history could not be read.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get historyFailedMessage;

  /// The title shown for the history of a locked note that is closed.
  ///
  /// In en, this message translates to:
  /// **'This note is locked'**
  String get historyLockedTitle;

  /// What the history of a closed locked note says.
  ///
  /// In en, this message translates to:
  /// **'Its earlier versions stay sealed until you unlock it.'**
  String get historyLockedMessage;

  /// The title shown when the note whose history was asked for is gone.
  ///
  /// In en, this message translates to:
  /// **'This note isn’t here any more'**
  String get historyNotFoundTitle;

  /// What the history of a note that is gone says.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted on another device.'**
  String get historyNotFoundMessage;

  /// The label of the control that chooses which earlier version to look at.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get historyVersionLabel;

  /// The title of the sheet that lists the earlier versions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get historyVersionsTitle;

  /// The note as it is now, beside its versions.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get historyNow;

  /// Why a version was kept, from what replaced it.
  ///
  /// In en, this message translates to:
  /// **'{origin, select, ui{Edited in Kanso} api{Replaced through the API} sync{Replaced by sync} import{Replaced by an import} collab{Edited in a shared note} agent{Suggested by an agent, applied by you} plugin{Changed by a plugin} other{Saved version}}'**
  String historyOrigin(String origin);

  /// The tab that shows what changed from a version to the note now.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get historyPaneChanges;

  /// The tab that shows a version's own text.
  ///
  /// In en, this message translates to:
  /// **'This version'**
  String get historyPaneVersion;

  /// The label of the control that switches between the changes and the version.
  ///
  /// In en, this message translates to:
  /// **'What to show of the version'**
  String get historyPaneLabel;

  /// Says a version has the same text as the note.
  ///
  /// In en, this message translates to:
  /// **'This version’s text is the same as the note’s now.'**
  String get historyNoChanges;

  /// The heading of a changed section that is one line of the version.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String historyHunkLine(int line);

  /// The heading of a changed section of several lines of the version.
  ///
  /// In en, this message translates to:
  /// **'Lines {first}–{last}'**
  String historyHunkLines(int first, int last);

  /// The heading of a changed section that the version has no lines for.
  ///
  /// In en, this message translates to:
  /// **'New lines'**
  String get historyHunkNew;

  /// Says how many lines the note has now that the version did not (read by a screen reader).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line added} other{{count} lines added}}'**
  String historyAdded(int count);

  /// Says how many lines the version had that the note has not now (read by a screen reader).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line removed} other{{count} lines removed}}'**
  String historyRemoved(int count);

  /// A screen reader's word for a line the note has now and the version did not.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get historyLineAdded;

  /// A screen reader's word for a line the version had and the note has not now.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get historyLineRemoved;

  /// The button that copies a changed section as the version has it.
  ///
  /// In en, this message translates to:
  /// **'Copy section'**
  String get historyCopySection;

  /// What the copy button says once the section is copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get historyCopied;

  /// The button that sets the note's text to the version's.
  ///
  /// In en, this message translates to:
  /// **'Restore this version'**
  String get historyRestore;

  /// Confirms that the selected saved version was restored.
  ///
  /// In en, this message translates to:
  /// **'This version was restored.'**
  String get historyRestoreDone;

  /// What the restore button says while it works.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get historyRestoring;

  /// What a screen reader says while the changes since a version are worked out.
  ///
  /// In en, this message translates to:
  /// **'Working out what changed'**
  String get historyDiffLoading;

  /// Says a restore was refused because the note changed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'The note changed while its history was open. The history is shown again; choose the version once more.'**
  String get historyProblemChanged;

  /// Says the version chosen is gone.
  ///
  /// In en, this message translates to:
  /// **'That version isn’t kept any more.'**
  String get historyProblemGone;

  /// Says a restore failed.
  ///
  /// In en, this message translates to:
  /// **'The version couldn’t be restored.'**
  String get historyProblemRestore;

  /// Says the changes since a version could not be worked out.
  ///
  /// In en, this message translates to:
  /// **'What changed couldn’t be worked out.'**
  String get historyProblemDiff;

  /// Who changed a shared note, as the library words it ("by Ada, Sam").
  ///
  /// In en, this message translates to:
  /// **'{authors}'**
  String historyAuthors(String authors);

  /// The library row that opens Replace in all notes.
  ///
  /// In en, this message translates to:
  /// **'Replace in all notes'**
  String get libraryReplace;

  /// The title of the screen that finds text in every note and replaces it.
  ///
  /// In en, this message translates to:
  /// **'Replace in all notes'**
  String get replaceTitle;

  /// Closes Replace in all notes.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get replaceClose;

  /// The label of the field for the text to find.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get replaceFind;

  /// The label of the field for the text to put instead.
  ///
  /// In en, this message translates to:
  /// **'Replace with'**
  String get replaceWith;

  /// The toggle that makes the search case sensitive.
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get replaceMatchCase;

  /// The toggle that matches whole words only.
  ///
  /// In en, this message translates to:
  /// **'Whole word'**
  String get replaceWholeWord;

  /// The toggle that makes the text to find a regular expression.
  ///
  /// In en, this message translates to:
  /// **'Regular expression (\$1 in the replacement for a group)'**
  String get replaceRegex;

  /// The toggle that leaves matches in code blocks alone.
  ///
  /// In en, this message translates to:
  /// **'Skip code blocks'**
  String get replaceSkipCode;

  /// The toggle that also searches the notes in the Trash.
  ///
  /// In en, this message translates to:
  /// **'Include notes in the Trash'**
  String get replaceIncludeTrash;

  /// The label of the row of toggles.
  ///
  /// In en, this message translates to:
  /// **'Search options'**
  String get replaceOptionsLabel;

  /// Says what to do before there is anything to preview.
  ///
  /// In en, this message translates to:
  /// **'Type what to find.'**
  String get replaceTypeToFind;

  /// Says nothing matched.
  ///
  /// In en, this message translates to:
  /// **'No matches.'**
  String get replaceNoMatches;

  /// What a screen reader says while the notes are searched.
  ///
  /// In en, this message translates to:
  /// **'Searching the notes'**
  String get replaceSearching;

  /// How many matches the preview found and in how many notes.
  ///
  /// In en, this message translates to:
  /// **'{matches, plural, =1{1 match} other{{matches} matches}} in {notes, plural, =1{1 note} other{{notes} notes}}'**
  String replaceFound(int matches, int notes);

  /// The header over the matches.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get replacePreviewHeader;

  /// Says a note in the preview is in the Trash.
  ///
  /// In en, this message translates to:
  /// **'In Trash'**
  String get replaceInTrash;

  /// What a note with no title is called in the preview.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get replaceUntitled;

  /// Says how many more matches a note has than the preview lists.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String replaceMore(int count);

  /// A screen reader's words for the line number of a match.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String replaceLine(int line);

  /// The label of a note's checkbox in the preview.
  ///
  /// In en, this message translates to:
  /// **'Include {title} in the replace'**
  String replaceIncludeNote(String title);

  /// The Replace button: how many matches in how many notes.
  ///
  /// In en, this message translates to:
  /// **'{matches, plural, =1{Replace 1} other{Replace {matches}}} in {notes, plural, =1{1 note} other{{notes} notes}}'**
  String replaceApply(int matches, int notes);

  /// The Replace button when there is nothing to replace yet.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceApplyIdle;

  /// What the Replace button says while it works.
  ///
  /// In en, this message translates to:
  /// **'Replacing…'**
  String get replaceApplying;

  /// What the screen says after replacing.
  ///
  /// In en, this message translates to:
  /// **'Replaced {matches, plural, =1{1 match} other{{matches} matches}} in {notes, plural, =1{1 note} other{{notes} notes}}.'**
  String replaceDone(int matches, int notes);

  /// What the screen adds when notes were left alone because they changed since the preview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note changed elsewhere since the preview and was left alone.} other{{count} notes changed elsewhere since the preview and were left alone.}}'**
  String replaceSkipped(int count);

  /// The button that puts the replaced notes back.
  ///
  /// In en, this message translates to:
  /// **'Undo replace'**
  String get replaceUndo;

  /// What the undo button says while it works.
  ///
  /// In en, this message translates to:
  /// **'Putting back…'**
  String get replaceUndoing;

  /// What the screen says after undoing a replace.
  ///
  /// In en, this message translates to:
  /// **'Put back {count, plural, =1{1 note} other{{count} notes}}.'**
  String replaceUndone(int count);

  /// What the screen adds when undoing left notes that were edited since.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note was edited since and kept its changes.} other{{count} notes were edited since and kept their changes.}}'**
  String replaceUndoSkipped(int count);

  /// Hides what the last replace did.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get replaceDismiss;

  /// Says a replace was refused because the pattern does not parse.
  ///
  /// In en, this message translates to:
  /// **'The text to find can’t be used as a regular expression.'**
  String get replaceProblemBadPattern;

  /// Says a replace failed.
  ///
  /// In en, this message translates to:
  /// **'The notes couldn’t be changed.'**
  String get replaceProblemApply;

  /// Says undoing a replace failed.
  ///
  /// In en, this message translates to:
  /// **'The notes couldn’t be put back.'**
  String get replaceProblemUndo;

  /// Says the preview could not be made.
  ///
  /// In en, this message translates to:
  /// **'The notes couldn’t be searched.'**
  String get replaceProblemSearch;

  /// What the button that opens the day before a daily note does.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get journalPreviousDay;

  /// What the button that opens the day after a daily note does.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get journalNextDay;

  /// The button, and the sheet's menu row, that open the journal's calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get journalCalendar;

  /// The menu row that opens today's daily note.
  ///
  /// In en, this message translates to:
  /// **'Today’s note'**
  String get journalTodaysNote;

  /// The title of the calendar sheet.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalCalendarTitle;

  /// The line shown when a daily note, or a note from a template, could not be made.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t make that note. Try again.'**
  String get journalFailed;

  /// What the calendar's back button does.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// What the calendar's forward button does.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// The calendar button that shows today's month.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// The note under the calendar.
  ///
  /// In en, this message translates to:
  /// **'A dot marks a day with a note. Tap a day to open it, or to start it from the daily template.'**
  String get calendarHint;

  /// The line shown when the calendar's month could not be read.
  ///
  /// In en, this message translates to:
  /// **'The calendar couldn’t be read.'**
  String get calendarFailed;

  /// What a screen reader says for a day of the calendar.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String calendarDayLabel(String date);

  /// What a screen reader says for a day of the calendar that has a note.
  ///
  /// In en, this message translates to:
  /// **'{date}, has a note'**
  String calendarDayWithNote(String date);

  /// What a screen reader says for today in the calendar.
  ///
  /// In en, this message translates to:
  /// **'{date}, today'**
  String calendarDayToday(String date);

  /// What a screen reader says for today in the calendar when it has a note.
  ///
  /// In en, this message translates to:
  /// **'{date}, today, has a note'**
  String calendarDayTodayWithNote(String date);

  /// The title of the sheet opened by the new button of a list.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newMenuTitle;

  /// What the new button of a list does.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newMenuLabel;

  /// The menu row that makes a note from a template.
  ///
  /// In en, this message translates to:
  /// **'New from template…'**
  String get newFromTemplate;

  /// The menu row that makes a template.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get newTemplate;

  /// The title of the sheet that lists the templates.
  ///
  /// In en, this message translates to:
  /// **'New from template'**
  String get templatePickerTitle;

  /// The heading over the templates the current notebook names, in the list of templates.
  ///
  /// In en, this message translates to:
  /// **'In this notebook'**
  String get templatesInNotebook;

  /// The heading over the templates the current notebook does not name.
  ///
  /// In en, this message translates to:
  /// **'Other templates'**
  String get templatesOthers;

  /// The title shown when the Templates notebook has no notes.
  ///
  /// In en, this message translates to:
  /// **'No templates yet'**
  String get templatesEmptyTitle;

  /// Says what the template list will hold.
  ///
  /// In en, this message translates to:
  /// **'Notes in the Templates notebook show here. New template makes one.'**
  String get templatesEmptyMessage;

  /// The line shown when the templates could not be read.
  ///
  /// In en, this message translates to:
  /// **'The templates couldn’t be read.'**
  String get templatesFailed;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Daily notes'**
  String get settingsDailyNotes;

  /// The settings row that chooses the template new daily notes start from.
  ///
  /// In en, this message translates to:
  /// **'Daily template'**
  String get settingsDailyTemplate;

  /// The daily template choice that starts daily notes empty.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dailyTemplateNone;

  /// The note under the daily template row when there are templates.
  ///
  /// In en, this message translates to:
  /// **'New daily notes start from this template, with {date}, {time} and {cursor} filled in.'**
  String dailyTemplateDetail(String date, String time, String cursor);

  /// The note under the daily template row when there are no templates.
  ///
  /// In en, this message translates to:
  /// **'New daily notes start empty. Notes in the Templates notebook can be chosen here; New template makes one.'**
  String get dailyTemplateDetailEmpty;

  /// The line shown when the daily template could not be set.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t set the daily template.'**
  String get dailyTemplateFailed;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// The settings row that turns task reminders on and off.
  ///
  /// In en, this message translates to:
  /// **'Remind me of tasks'**
  String get settingsRemindMe;

  /// The note under the reminders row.
  ///
  /// In en, this message translates to:
  /// **'A notification when a task with a time comes due, like “- [ ] Call Sam @2026-10-25T09:00”.'**
  String get settingsRemindersDetail;

  /// The note under the reminders row when the system does not let Kanso show notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Kanso. Allow them in your device’s settings to get reminders.'**
  String get settingsRemindersDenied;

  /// The line shown when the reminders switch could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that setting.'**
  String get settingsRemindersFailed;

  /// The row of the list menu that shows the list as a board.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get listOptionsBoard;

  /// The title of the board page.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get boardTitle;

  /// The board choice that lays notes out by status.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get boardNotes;

  /// The board choice that lays tasks out as To do and Done.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get boardTasks;

  /// Names the control that switches between the notes and the tasks board.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get boardKindLabel;

  /// What the board's close button does.
  ///
  /// In en, this message translates to:
  /// **'Close board'**
  String get boardClose;

  /// The board column of notes with no status.
  ///
  /// In en, this message translates to:
  /// **'No status'**
  String get boardLaneNoStatus;

  /// The board column of tasks not yet done.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get boardLaneTodo;

  /// The board column of tasks that are done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get boardLaneDone;

  /// The title of a notes board with no notes.
  ///
  /// In en, this message translates to:
  /// **'No notes here'**
  String get boardEmptyNotesTitle;

  /// Says what the notes board will hold.
  ///
  /// In en, this message translates to:
  /// **'Notes in this list show here, a column for each status.'**
  String get boardEmptyNotesMessage;

  /// The title of a tasks board with no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks in these notes'**
  String get boardEmptyTasksTitle;

  /// Says what the tasks board will hold.
  ///
  /// In en, this message translates to:
  /// **'Write “- [ ] Call Sam” in a note, and it shows here.'**
  String get boardEmptyTasksMessage;

  /// The hint under a notes board on a phone.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a card to move it to another status.'**
  String get boardHintNotes;

  /// The hint under a tasks board on a phone.
  ///
  /// In en, this message translates to:
  /// **'Tick a task to do it, or touch and hold it to move it.'**
  String get boardHintTasks;

  /// The hint under a notes board on a tablet.
  ///
  /// In en, this message translates to:
  /// **'Drag a card to change its status.'**
  String get boardHintNotesDrag;

  /// The hint under a tasks board on a tablet.
  ///
  /// In en, this message translates to:
  /// **'Drag a task to Done to tick it off.'**
  String get boardHintTasksDrag;

  /// The action that moves a board card to another column.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get boardMoveTo;

  /// The title of the sheet that lists the columns to move a card to.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get boardMoveSheetTitle;

  /// The line shown when moving a board card failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t move the card.'**
  String get boardMoveFailed;

  /// The line shown when a task moved in its note while it was being moved on the board.
  ///
  /// In en, this message translates to:
  /// **'That task changed in its note. The board is up to date now.'**
  String get boardChangedInNote;

  /// The title of the card shown when the board could not be read.
  ///
  /// In en, this message translates to:
  /// **'The board didn’t load'**
  String get boardFailedTitle;

  /// The message of the card shown when the board could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the notes on this device. Try again.'**
  String get boardFailedMessage;

  /// A note card's count of the tasks it has done.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} tasks'**
  String boardTaskCount(int done, int total);

  /// What a screen reader says for a board column.
  ///
  /// In en, this message translates to:
  /// **'{lane}, {count, plural, =1{1 card} other{{count} cards}}'**
  String boardColumnLabel(String lane, int count);

  /// What the checkbox of a task card does when the task is not done.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get boardTickTask;

  /// What the checkbox of a task card does when the task is done.
  ///
  /// In en, this message translates to:
  /// **'Mark not done'**
  String get boardUntickTask;

  /// What a screen reader says for a task card's due time.
  ///
  /// In en, this message translates to:
  /// **'Due {when}'**
  String boardTaskDue(String when);

  /// Closes a notice on the board.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get boardNoticeDismiss;

  /// The label above the notes' statuses, and what a status is called when it has no notes.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get libraryStatuses;

  /// The title shown when no note has the status.
  ///
  /// In en, this message translates to:
  /// **'No notes marked {status}'**
  String emptyStatusTitle(String status);

  /// What the empty list of a status's notes says.
  ///
  /// In en, this message translates to:
  /// **'Notes with this status will appear in this list.'**
  String get emptyStatusMessage;

  /// The note's menu row that writes it as a PDF to share.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get noteExportPdf;

  /// What is shown while a note is being written as a PDF.
  ///
  /// In en, this message translates to:
  /// **'Preparing the PDF'**
  String get noteExportPreparing;

  /// The note's menu row that writes it as one HTML file to share.
  ///
  /// In en, this message translates to:
  /// **'Export as web page'**
  String get noteExportHtml;

  /// The note's menu row that shows it full screen as slides.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get notePresent;

  /// The button that leaves a note's full-screen slides.
  ///
  /// In en, this message translates to:
  /// **'End presentation'**
  String get presentationClose;

  /// Shown full screen when the presented note has no text.
  ///
  /// In en, this message translates to:
  /// **'Nothing to present yet'**
  String get presentationEmpty;

  /// Which slide is on show, out of how many.
  ///
  /// In en, this message translates to:
  /// **'{position} / {count}'**
  String presentationPosition(int position, int count);

  /// What is shown while a note is being written as a web page.
  ///
  /// In en, this message translates to:
  /// **'Preparing the web page'**
  String get noteExportPreparingPage;

  /// Said when a note could not be written as a PDF or a web page.
  ///
  /// In en, this message translates to:
  /// **'The note could not be exported.'**
  String get noteExportFailed;

  /// A notebook's menu item that makes a notebook inside it.
  ///
  /// In en, this message translates to:
  /// **'New Sub-notebook'**
  String get libraryNewSubNotebook;

  /// A notebook's menu item that renames it.
  ///
  /// In en, this message translates to:
  /// **'Rename…'**
  String get libraryRenameNotebook;

  /// A notebook's menu item that chooses its icon.
  ///
  /// In en, this message translates to:
  /// **'Change Icon…'**
  String get libraryChangeNotebookIcon;

  /// A notebook's menu item that chooses the color its row is washed in.
  ///
  /// In en, this message translates to:
  /// **'Change Color…'**
  String get libraryChangeNotebookColor;

  /// A notebook's menu item that deletes it.
  ///
  /// In en, this message translates to:
  /// **'Delete Notebook…'**
  String get libraryDeleteNotebook;

  /// Asks whether to delete the notebook {name}.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String libraryDeleteNotebookTitle(Object name);

  /// Says what deleting a notebook does to its notes.
  ///
  /// In en, this message translates to:
  /// **'Its notes and the notes in its sub-notebooks move to the trash.'**
  String get libraryDeleteNotebookMessage;

  /// The title of the sheet that renames a notebook.
  ///
  /// In en, this message translates to:
  /// **'Rename Notebook'**
  String get libraryRenameNotebookTitle;

  /// The hint of the field that names a notebook or a tag.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get libraryNotebookNameHint;

  /// Confirms a rename.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get librarySaveAction;

  /// Confirms deleting something.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDeleteAction;

  /// The title of the sheet that chooses a notebook's icon.
  ///
  /// In en, this message translates to:
  /// **'Change Icon'**
  String get libraryChangeIconTitle;

  /// The hint of the field that searches notebook icons.
  ///
  /// In en, this message translates to:
  /// **'Search icons'**
  String get libraryIconSearchHint;

  /// The first icon choice, which keeps no icon of its own.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get libraryIconDefault;

  /// The title of the sheet that chooses a notebook's color.
  ///
  /// In en, this message translates to:
  /// **'Change Color'**
  String get libraryChangeColorTitle;

  /// The hint of the field that types a color as hex.
  ///
  /// In en, this message translates to:
  /// **'Hex, such as #2185d0'**
  String get libraryColorHexHint;

  /// The swatch that keeps no color of its own.
  ///
  /// In en, this message translates to:
  /// **'No color'**
  String get libraryColorDefault;

  /// Says typed text is not a color.
  ///
  /// In en, this message translates to:
  /// **'That isn’t a color.'**
  String get libraryColorInvalid;

  /// The title of the sheet that makes a tag.
  ///
  /// In en, this message translates to:
  /// **'New Tag'**
  String get libraryNewTag;

  /// Confirms making a tag.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get libraryCreateTag;

  /// The hint of the field that names a tag.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get libraryTagNameHint;

  /// The title of the sheet that renames a tag.
  ///
  /// In en, this message translates to:
  /// **'Rename Tag'**
  String get libraryRenameTagTitle;

  /// A tag's menu item that renames it.
  ///
  /// In en, this message translates to:
  /// **'Rename…'**
  String get libraryRenameTag;

  /// A tag's submenu of colors.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get libraryTagColor;

  /// A tag's menu item that deletes it.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag…'**
  String get libraryDeleteTag;

  /// Asks whether to delete the tag {name}.
  ///
  /// In en, this message translates to:
  /// **'Delete the tag “{name}”?'**
  String libraryDeleteTagTitle(Object name);

  /// Says what deleting a tag does to the notes that had it.
  ///
  /// In en, this message translates to:
  /// **'Notes keep their content; the tag is removed from them.'**
  String get libraryDeleteTagMessage;

  /// The Trash row's menu item that deletes everything in it.
  ///
  /// In en, this message translates to:
  /// **'Empty Trash…'**
  String get libraryEmptyTrash;

  /// Asks whether to empty the trash, naming how many notes it holds.
  ///
  /// In en, this message translates to:
  /// **'Delete {count, plural, =1{1 note} other{{count} notes}} in the trash permanently?'**
  String libraryEmptyTrashTitle(num count);

  /// Asks whether to empty the trash when it holds locked notes: names how many notes it holds and how many of them are locked, and says their sealed attachments are deleted too.
  ///
  /// In en, this message translates to:
  /// **'Delete {count, plural, =1{1 note} other{{count} notes}} permanently, including {locked, plural, =1{1 locked note and its sealed attachments} other{{locked} locked notes and their sealed attachments}}?'**
  String libraryEmptyTrashLockedTitle(int count, int locked);

  /// Says emptying the trash cannot be undone.
  ///
  /// In en, this message translates to:
  /// **'They can’t be restored afterwards.'**
  String get libraryEmptyTrashMessage;

  /// Confirms emptying the trash.
  ///
  /// In en, this message translates to:
  /// **'Empty Trash'**
  String get libraryEmptyTrashConfirm;

  /// Says changing the library did not work.
  ///
  /// In en, this message translates to:
  /// **'That didn’t work. Try again.'**
  String get libraryActionFailed;

  /// A note's menu item that pins it.
  ///
  /// In en, this message translates to:
  /// **'Pin Note'**
  String get noteActionPin;

  /// A note's menu item that unpins it.
  ///
  /// In en, this message translates to:
  /// **'Unpin Note'**
  String get noteActionUnpin;

  /// A note's menu item that copies it.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get noteActionDuplicate;

  /// A note's menu item that copies its wikilink.
  ///
  /// In en, this message translates to:
  /// **'Copy Note Link'**
  String get noteActionCopyLink;

  /// A note's menu item that copies Kanso's own link to it.
  ///
  /// In en, this message translates to:
  /// **'Copy Kanso Link'**
  String get noteActionCopyKansoLink;

  /// A note's submenu of statuses.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get noteActionStatus;

  /// A note's menu item that moves it to the trash.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get noteActionMoveToTrash;

  /// A trashed note's menu item that moves it out of the trash.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get noteActionRestore;

  /// A trashed note's menu item that deletes it for good.
  ///
  /// In en, this message translates to:
  /// **'Delete Forever'**
  String get noteActionDeleteForever;

  /// Asks whether to delete a note for good.
  ///
  /// In en, this message translates to:
  /// **'Delete this note forever?'**
  String get noteActionDeleteForeverTitle;

  /// Says a note deleted for good cannot be restored.
  ///
  /// In en, this message translates to:
  /// **'It can’t be restored afterwards.'**
  String get noteActionDeleteForeverMessage;

  /// Shows what else can be done with the notes chosen.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get noteActionMore;

  /// Says a note's link was copied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get noteActionLinkCopied;

  /// Shows every tag as a chip, not only the most used few.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get libraryTagsMore;

  /// Shows only the most used tags as chips.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get libraryTagsFewer;

  /// The accessibility label of the row of tabs above a note on a tablet.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get tabsBarLabel;

  /// The menu item that closes a tab (the desktop calls it this too).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tabClose;

  /// The menu item that closes every tab but this one.
  ///
  /// In en, this message translates to:
  /// **'Close Others'**
  String get tabCloseOthers;

  /// The menu item that closes the tabs after this one.
  ///
  /// In en, this message translates to:
  /// **'Close Tabs to the Right'**
  String get tabCloseRight;

  /// The menu item that opens a tab's note in a window of its own.
  ///
  /// In en, this message translates to:
  /// **'Open in New Window'**
  String get tabOpenInNewWindow;

  /// The menu item and the drop hint that open a note in a new tab.
  ///
  /// In en, this message translates to:
  /// **'Open in New Tab'**
  String get tabOpenInNewTab;

  /// The accessibility label and tooltip of the close button of a tab.
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get tabCloseTooltip;

  /// The accessibility label and tooltip of the button that lists every open tab.
  ///
  /// In en, this message translates to:
  /// **'All tabs'**
  String get tabsAll;

  /// A tab's accessibility label for a locked note.
  ///
  /// In en, this message translates to:
  /// **'{title}, locked'**
  String tabLocked(String title);

  /// Opens the publish sheet for a note.
  ///
  /// In en, this message translates to:
  /// **'Publish…'**
  String get publishNoteMenu;

  /// Opens the publish sheet for a notebook site.
  ///
  /// In en, this message translates to:
  /// **'Publish notebook…'**
  String get publishNotebookMenu;

  /// Title of the note publish sheet.
  ///
  /// In en, this message translates to:
  /// **'Publish note'**
  String get publishNoteTitle;

  /// Title of the notebook publish sheet.
  ///
  /// In en, this message translates to:
  /// **'Publish notebook as a site'**
  String get publishNotebookTitle;

  /// A count of the words in the note that will be published.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No words} one{{count} word} other{{count} words}}'**
  String publishNoteContentSummary(int count);

  /// Heading above link expiry choices.
  ///
  /// In en, this message translates to:
  /// **'Link expiry'**
  String get publishExpiryHeading;

  /// Status shown while a note or notebook site is being published.
  ///
  /// In en, this message translates to:
  /// **'Publishing…'**
  String get publishWorking;

  /// Publishes a note.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishPublish;

  /// Updates a note already published at its link.
  ///
  /// In en, this message translates to:
  /// **'Update published note'**
  String get publishUpdate;

  /// Publishes a notebook as a site.
  ///
  /// In en, this message translates to:
  /// **'Publish site'**
  String get publishPublishSite;

  /// Updates a published notebook site.
  ///
  /// In en, this message translates to:
  /// **'Update site'**
  String get publishUpdateSite;

  /// Copies the published link.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get publishCopyLink;

  /// Removes a published link.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get publishUnpublish;

  /// Confirms that a publish link was copied.
  ///
  /// In en, this message translates to:
  /// **'Publish link copied.'**
  String get publishCopied;

  /// Explains a link without an expiry.
  ///
  /// In en, this message translates to:
  /// **'This link does not expire.'**
  String get publishNeverExpires;

  /// The date a published link expires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String publishExpiresOn(String date);

  /// Explains that update replaces an expired link.
  ///
  /// In en, this message translates to:
  /// **'This link has expired. Update to create a new link.'**
  String get publishExpired;

  /// The command palette's field, before anything is typed.
  ///
  /// In en, this message translates to:
  /// **'Search or run a command'**
  String get paletteHint;

  /// The command palette's empty state heading.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get paletteEmptyTitle;

  /// The command palette's empty state, under the heading.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter word, or another name.'**
  String get paletteEmptyMessage;

  /// The title of the sheet that picks a tag to add to a note.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get paletteAddTag;

  /// The sheet of a note's headings.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get noteOutline;

  /// The outline's empty state heading.
  ///
  /// In en, this message translates to:
  /// **'No headings'**
  String get noteOutlineEmptyTitle;

  /// The outline's empty state, under the heading.
  ///
  /// In en, this message translates to:
  /// **'Headings in the note show up here.'**
  String get noteOutlineEmptyMessage;

  /// The sheet of the notes that name the open note.
  ///
  /// In en, this message translates to:
  /// **'Backlinks'**
  String get noteBacklinks;

  /// The backlinks section of notes that link to this one.
  ///
  /// In en, this message translates to:
  /// **'Linked from'**
  String get noteBacklinksLinked;

  /// The backlinks section of notes that name this one without a link.
  ///
  /// In en, this message translates to:
  /// **'Unlinked mentions'**
  String get noteBacklinksUnlinked;

  /// The backlinks' empty state heading.
  ///
  /// In en, this message translates to:
  /// **'Nothing links here'**
  String get noteBacklinksEmptyTitle;

  /// The backlinks' empty state, under the heading.
  ///
  /// In en, this message translates to:
  /// **'A note that links to this one shows up here.'**
  String get noteBacklinksEmptyMessage;

  /// The library's way into the command palette.
  ///
  /// In en, this message translates to:
  /// **'Commands'**
  String get paletteCommands;

  /// Tablet note bar button: put the library and the note list away so the note has the whole width.
  ///
  /// In en, this message translates to:
  /// **'Hide sidebar and list'**
  String get notePanesHide;

  /// Tablet note bar button: bring back the library and the note list.
  ///
  /// In en, this message translates to:
  /// **'Show sidebar and list'**
  String get notePanesShow;

  /// Leaves focus mode and brings back the sidebar and bars.
  ///
  /// In en, this message translates to:
  /// **'Leave focus mode'**
  String get focusModeExit;

  /// No description provided for @editorWritingSection.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get editorWritingSection;

  /// No description provided for @editorDefaultWordGoal.
  ///
  /// In en, this message translates to:
  /// **'Default word goal'**
  String get editorDefaultWordGoal;

  /// No description provided for @editorDefaultWordGoalDetail.
  ///
  /// In en, this message translates to:
  /// **'Notes without their own goal use this. A note’s progress appears in its editor footer.'**
  String get editorDefaultWordGoalDetail;

  /// Settings row: whether ticking a task also ticks the tasks indented under it.
  ///
  /// In en, this message translates to:
  /// **'Tick nested tasks together'**
  String get editorTickNested;

  /// No description provided for @editorTickNestedDetail.
  ///
  /// In en, this message translates to:
  /// **'Ticking a task also ticks the tasks indented under it, and ticking the last of them ticks the parent. Clearing one reopens the parents above it.'**
  String get editorTickNestedDetail;

  /// No description provided for @tickNestedAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get tickNestedAsk;

  /// No description provided for @tickNestedAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get tickNestedAlways;

  /// No description provided for @tickNestedNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get tickNestedNever;

  /// No description provided for @tickNestedNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get tickNestedNotNow;

  /// No description provided for @tickNestedQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Tick the tasks under it too?'**
  String get tickNestedQuestionTitle;

  /// No description provided for @tickNestedQuestionBody.
  ///
  /// In en, this message translates to:
  /// **'Ticking a task can tick the tasks nested under it, and the parent once its last one is done. You can change this in Settings under Editor.'**
  String get tickNestedQuestionBody;

  /// Turns on showing the open note in Live while focus mode is on.
  ///
  /// In en, this message translates to:
  /// **'Live Preview in focus mode'**
  String get editorFocusLivePreview;

  /// Explains that the switch to Live lasts only while focus mode is on.
  ///
  /// In en, this message translates to:
  /// **'Focus mode shows the note in Live, and leaving it goes back to the mode you were in.'**
  String get editorFocusLivePreviewDetail;

  /// No description provided for @editorWordGoalNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get editorWordGoalNone;

  /// No description provided for @editorWordGoalLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get editorWordGoalLoading;

  /// No description provided for @editorWordGoalUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get editorWordGoalUnavailable;

  /// No description provided for @editorWordGoalWords.
  ///
  /// In en, this message translates to:
  /// **'{words} words'**
  String editorWordGoalWords(String words);

  /// No description provided for @editorWordGoalAim.
  ///
  /// In en, this message translates to:
  /// **'Aim for {words}'**
  String editorWordGoalAim(String words);

  /// No description provided for @editorWordGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {goal} words'**
  String editorWordGoalProgress(String current, String goal);

  /// No description provided for @editorWordGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Set word goal'**
  String get editorWordGoalSet;

  /// No description provided for @editorWordGoalForNote.
  ///
  /// In en, this message translates to:
  /// **'Word goal for this note'**
  String get editorWordGoalForNote;

  /// No description provided for @editorWordGoalDefault.
  ///
  /// In en, this message translates to:
  /// **'Default ({words} words)'**
  String editorWordGoalDefault(String words);

  /// No description provided for @editorWordGoalNoGoalForNote.
  ///
  /// In en, this message translates to:
  /// **'No goal for this note'**
  String get editorWordGoalNoGoalForNote;

  /// No description provided for @editorWordGoalCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get editorWordGoalCustom;

  /// No description provided for @editorWordGoalCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom word goal'**
  String get editorWordGoalCustomTitle;

  /// No description provided for @editorWordGoalCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Words, such as 1,500 or 1.5k'**
  String get editorWordGoalCustomHint;

  /// No description provided for @editorWordGoalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a word goal from 1 to 1,000,000.'**
  String get editorWordGoalInvalid;

  /// No description provided for @editorWordGoalCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get editorWordGoalCancel;

  /// No description provided for @editorWordGoalSave.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get editorWordGoalSave;

  /// The settings row that opens the AI settings.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get settingsAi;

  /// The value of the AI settings row while AI is on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsAiOn;

  /// The value of the AI settings row while AI is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsAiOff;

  /// The title of the AI settings page.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiTitle;

  /// The switch that turns the AI features on.
  ///
  /// In en, this message translates to:
  /// **'Use AI'**
  String get aiEnabled;

  /// The note under the AI switch.
  ///
  /// In en, this message translates to:
  /// **'Ask your notes, rewrite a selection and summarize a note. AI is off until you turn it on.'**
  String get aiEnabledFooter;

  /// The heading above the provider and its address, model and key.
  ///
  /// In en, this message translates to:
  /// **'Answers come from'**
  String get aiProviderSection;

  /// The row that opens the list of places answers can come from.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get aiProvider;

  /// The title of the list of providers.
  ///
  /// In en, this message translates to:
  /// **'Choose a provider'**
  String get aiProviderSheetTitle;

  /// The label of the server address field.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get aiAddress;

  /// The label of the model name field.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiModel;

  /// The label of the region field, for the providers that use one.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get aiRegion;

  /// The label of the API key field.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiApiKey;

  /// The label of the API key field for a provider that does not need one.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get aiApiKeyOptional;

  /// The hint in the empty API key field.
  ///
  /// In en, this message translates to:
  /// **'Paste the key'**
  String get aiKeyHint;

  /// The button that saves the typed API key.
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get aiKeySave;

  /// Says that an API key is saved. The key itself is never shown.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get aiKeySaved;

  /// The button that removes the saved API key.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get aiKeyRemove;

  /// The note under the API key.
  ///
  /// In en, this message translates to:
  /// **'Kept in secure storage on this device and never shown again.'**
  String get aiKeyFooter;

  /// The button that checks the address, model and key.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get aiTest;

  /// The note under the Test button.
  ///
  /// In en, this message translates to:
  /// **'Sends one short question to check the address, model and key. No notes are sent.'**
  String get aiTestHint;

  /// Shown while the test question is on its way.
  ///
  /// In en, this message translates to:
  /// **'Asking the model…'**
  String get aiTestRunning;

  /// Says that the test worked and what the model answered.
  ///
  /// In en, this message translates to:
  /// **'Ready. The model said “{said}”.'**
  String aiTestOk(String said);

  /// The title of the card shown when the AI settings could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open AI settings'**
  String get aiLoadFailedTitle;

  /// The message of that card.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading them. Try again.'**
  String get aiLoadFailedMessage;

  /// Says that a change to the AI settings could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that. Try again.'**
  String get aiSaveFailed;

  /// The title of the Ask page and its library row.
  ///
  /// In en, this message translates to:
  /// **'Ask your notes'**
  String get askTitle;

  /// The button that forgets the conversation.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get askClear;

  /// The hint in the empty question field.
  ///
  /// In en, this message translates to:
  /// **'Ask about your notes…'**
  String get askHint;

  /// The button that sends the question.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get askSend;

  /// The button that stops an answer being written.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get askStop;

  /// Says what Ask does, above an empty conversation.
  ///
  /// In en, this message translates to:
  /// **'A question is answered from your own notes, with links to the notes it used. The answer isn’t saved and no note is changed.'**
  String get askEmptyMessage;

  /// Shown while the notes are searched for a question.
  ///
  /// In en, this message translates to:
  /// **'Searching your notes…'**
  String get askSearching;

  /// Shown while the model works on an answer.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get askThinking;

  /// Says that no note matches the question.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your notes matches this question.'**
  String get askNothingMatches;

  /// Says that the model stopped before the answer was complete.
  ///
  /// In en, this message translates to:
  /// **'The answer was cut off before it finished.'**
  String get askCutOff;

  /// Says that the person stopped the answer.
  ///
  /// In en, this message translates to:
  /// **'Stopped.'**
  String get askStopped;

  /// The title of the card shown when a question failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t answer'**
  String get askFailedTitle;

  /// The message of that card when the core has no better words.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get askFailedMessage;

  /// The heading of the list of notes an answer was written from.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Used 1 note} other{Used {count} notes}}'**
  String askUsedNotes(int count);

  /// What a note without a title is called in a list of notes.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get askUntitled;

  /// The title shown on the Ask page while AI is off.
  ///
  /// In en, this message translates to:
  /// **'AI is off'**
  String get askOffTitle;

  /// The message shown on the Ask page while AI is off.
  ///
  /// In en, this message translates to:
  /// **'Turn on AI in Settings to ask questions of your notes.'**
  String get askOffMessage;

  /// The button that opens the AI settings.
  ///
  /// In en, this message translates to:
  /// **'Open AI settings'**
  String get askOpenSettings;

  /// The title of the assistant sheet, and of the selection menu item that opens it.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get assistTitle;

  /// The item in the text selection menu that opens the assistant.
  ///
  /// In en, this message translates to:
  /// **'Ask AI…'**
  String get assistSelectionAction;

  /// What a screen reader says for the assistant key above the keyboard.
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get assistAccessoryLabel;

  /// The title of the sheet that shows a note’s summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get assistSummary;

  /// The note menu item that summarizes the open note.
  ///
  /// In en, this message translates to:
  /// **'Summarize this note'**
  String get assistSummarizeNote;

  /// Shown while the assistant works on a suggestion.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get assistThinking;

  /// The button that stops a suggestion being written.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get assistStop;

  /// The button that puts the suggestion in the note.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get assistAccept;

  /// Says that the assistant answered with nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing came back.'**
  String get assistNothing;

  /// The button that throws a suggestion away.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get assistDiscard;

  /// The button that copies the suggestion.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get assistCopy;

  /// Says that the suggestion was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get assistCopied;

  /// The button that closes the assistant sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get assistClose;

  /// Says that the note is locked, in the trash or tagged #ai-exclude, so nothing was sent.
  ///
  /// In en, this message translates to:
  /// **'This note is kept out of AI.'**
  String get assistKeptOut;

  /// Says that an assistant rewrite needs text selected.
  ///
  /// In en, this message translates to:
  /// **'Select some text first.'**
  String get assistSelectText;

  /// Says that Continue Writing needs a paragraph before the cursor.
  ///
  /// In en, this message translates to:
  /// **'Put the cursor after some text to continue it.'**
  String get assistContinueAfterText;

  /// Says that the assistant cannot change a shared note that is read only.
  ///
  /// In en, this message translates to:
  /// **'This note can’t be edited.'**
  String get assistReadOnly;

  /// Says that a stopped suggestion is not offered.
  ///
  /// In en, this message translates to:
  /// **'Stopped. A partial rewrite can’t be applied.'**
  String get assistStopped;

  /// Says that the assistant failed.
  ///
  /// In en, this message translates to:
  /// **'The suggestion couldn’t be made. Try again.'**
  String get assistFailed;

  /// Says that the note changed while the suggestion was written.
  ///
  /// In en, this message translates to:
  /// **'The text changed, so the suggestion wasn’t applied.'**
  String get assistChanged;

  /// The library row that opens Ask your notes.
  ///
  /// In en, this message translates to:
  /// **'Ask your notes'**
  String get libraryAsk;

  /// The accessory bar's microphone key, for a screen reader: starts dictating into the note.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictationKey;

  /// The accessory bar's microphone key while it listens, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Stop dictating'**
  String get dictationKeyStop;

  /// Shown while the microphone is open and nothing has been heard yet.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get dictationListening;

  /// Stops dictating and keeps the words.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get dictationStop;

  /// The title of the page that makes a note from speech.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get dictationVoiceNoteTitle;

  /// Tells the person how to begin a voice note.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and start talking.'**
  String get dictationVoiceNoteHint;

  /// The placeholder of the live transcript before anything is heard.
  ///
  /// In en, this message translates to:
  /// **'What you say will appear here.'**
  String get dictationTranscriptEmpty;

  /// Says what the large microphone button does while it is off.
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get dictationMicStart;

  /// Says what the large microphone button does while it listens.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get dictationMicStop;

  /// Saves the voice note as a new note.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dictationDone;

  /// Leaves the voice note without saving it.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dictationCancel;

  /// Says to a screen reader that the voice note is being saved.
  ///
  /// In en, this message translates to:
  /// **'Saving the note'**
  String get dictationSaving;

  /// The title of the card shown when a voice note could not be saved.
  ///
  /// In en, this message translates to:
  /// **'The note wasn\'t saved'**
  String get dictationSaveFailedTitle;

  /// Says that nothing was lost when saving a voice note failed.
  ///
  /// In en, this message translates to:
  /// **'Your words are still here. Try again.'**
  String get dictationSaveFailedMessage;

  /// Tries again after a failure.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dictationTryAgain;

  /// The title of the card shown when speech can't be recognized on this device.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn\'t available'**
  String get dictationUnavailableTitle;

  /// Says why dictation is unavailable when the language has no recognizer on the device.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t turn speech into text by itself in this language, and Kanso never sends your voice anywhere else.'**
  String get dictationUnavailableNotOnDevice;

  /// Says why dictation is unavailable when the phone has no speech recognizer.
  ///
  /// In en, this message translates to:
  /// **'This phone has no speech recognizer. Install or turn on one in the phone\'s settings.'**
  String get dictationUnavailableNoRecognizer;

  /// Says why dictation is unavailable when the language is unknown to the recognizer.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition doesn\'t support this language.'**
  String get dictationUnavailableLanguage;

  /// The title of the card shown when the microphone or speech recognition is refused.
  ///
  /// In en, this message translates to:
  /// **'Kanso can\'t hear you'**
  String get dictationDeniedTitle;

  /// Says how to allow dictation after it was refused.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone and speech recognition for Kanso in Settings to dictate.'**
  String get dictationDeniedMessage;

  /// Says that the device restricts dictation.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s rules keep Kanso from using the microphone or speech recognition.'**
  String get dictationRestrictedMessage;

  /// What a screen reader says for the handle of a sheet that can be dragged down to close it.
  ///
  /// In en, this message translates to:
  /// **'Dismiss sheet'**
  String get sheetDismiss;

  /// Opens the phone's settings page for Kanso.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get dictationOpenSettings;

  /// The title of the card shown when dictation failed.
  ///
  /// In en, this message translates to:
  /// **'Dictation stopped'**
  String get dictationErrorTitle;

  /// Says that the microphone was interrupted.
  ///
  /// In en, this message translates to:
  /// **'Something interrupted the microphone. Try again.'**
  String get dictationErrorMessage;

  /// Says that no speech was heard.
  ///
  /// In en, this message translates to:
  /// **'Nothing was heard. Tap the mic and try again.'**
  String get dictationNoSpeech;

  /// Dismisses the notice that dictation could not run.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dictationDismiss;

  /// The title of the voice settings page and of its row in Settings.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get dictationSettingsTitle;

  /// The heading of the voice input rows.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get dictationSettingsInputSection;

  /// The label of the row that says how dictation works.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get dictationSettingsInput;

  /// Says how dictation works on the phone.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic above the keyboard, speak, and tap it again: what you said goes in at the cursor. A voice note makes a new note from what you say.'**
  String get dictationSettingsInputDetail;

  /// The label of the switch for spoken punctuation and commands.
  ///
  /// In en, this message translates to:
  /// **'Spoken punctuation and commands'**
  String get dictationSettingsCommands;

  /// Explains the spoken commands.
  ///
  /// In en, this message translates to:
  /// **'Say \"comma\", \"full stop\", \"new line\", \"new paragraph\", \"bullet point\" or \"new to-do\" on their own, with a short pause either side, and they\'re written. \"Delete that\" takes out the last thing you said, and \"undo that\" the last step.'**
  String get dictationSettingsCommandsDetail;

  /// The heading of the row that says whether speech is recognized on the phone.
  ///
  /// In en, this message translates to:
  /// **'Recognition'**
  String get dictationSettingsRecognitionSection;

  /// Says that speech is turned into text on the phone itself, for the language.
  ///
  /// In en, this message translates to:
  /// **'On-device recognition is available for {language}'**
  String dictationRecognizerReady(String language);

  /// Says that the phone's speech service, not the phone alone, recognizes the language.
  ///
  /// In en, this message translates to:
  /// **'{language} is recognized by the phone\'s speech service, which may use the network.'**
  String dictationRecognizerSystem(String language);

  /// Says that speech cannot be turned into text on the phone for the language.
  ///
  /// In en, this message translates to:
  /// **'On-device recognition isn\'t available for {language}'**
  String dictationRecognizerUnavailable(String language);

  /// The label of the row shown when the microphone or speech recognition is refused.
  ///
  /// In en, this message translates to:
  /// **'Kanso can\'t use the microphone'**
  String get dictationSettingsMicDenied;

  /// The bar above the Inbox's notes: how many wait to be filed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note to file} other{{count} notes to file}}'**
  String triageBarCount(int count);

  /// The button on that bar that opens the Triage pager.
  ///
  /// In en, this message translates to:
  /// **'Triage'**
  String get triageBarOpen;

  /// The title of the page that goes through the Inbox's notes.
  ///
  /// In en, this message translates to:
  /// **'Triage'**
  String get triageTitle;

  /// The line under the Triage title: how many notes are left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to file} other{{count} to file}}'**
  String triageSubtitle(int count);

  /// Said when no note is left to file.
  ///
  /// In en, this message translates to:
  /// **'Your Inbox is clear'**
  String get triageEmpty;

  /// The button that leaves Triage.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get triageClose;

  /// The label of the menu on the Triage page.
  ///
  /// In en, this message translates to:
  /// **'Triage options'**
  String get triageMenu;

  /// The menu item that ticks every suggested notebook on every card.
  ///
  /// In en, this message translates to:
  /// **'Accept all suggested notebooks'**
  String get triageAcceptAllNotebooks;

  /// The menu item that ticks every suggested tag on every card.
  ///
  /// In en, this message translates to:
  /// **'Accept all suggested tags'**
  String get triageAcceptAllTags;

  /// The label of a card's suggested notebook.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get triageFieldNotebook;

  /// The label of a card's suggested tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get triageFieldTags;

  /// The label of a card's suggested title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get triageFieldTitle;

  /// The label of a card's suggested links to other notes.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get triageFieldLinks;

  /// The button that accepts every suggestion on the card.
  ///
  /// In en, this message translates to:
  /// **'Accept all'**
  String get triageAcceptAll;

  /// The button that files every card with something accepted.
  ///
  /// In en, this message translates to:
  /// **'File all accepted ({count})'**
  String triageFileAllAccepted(int count);

  /// The button that files a card with what is accepted on it.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get triageFile;

  /// The button that hides a card for now.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get triageSkip;

  /// The button that opens the card's note.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get triageOpen;

  /// What a screen reader says for the tick on a suggestion.
  ///
  /// In en, this message translates to:
  /// **'Accept {label}'**
  String triageAcceptChip(String label);

  /// What a screen reader says for the cross on a suggestion.
  ///
  /// In en, this message translates to:
  /// **'Reject {label}'**
  String triageRejectChip(String label);

  /// What a screen reader says for a suggestion that can be changed.
  ///
  /// In en, this message translates to:
  /// **'Edit {label}'**
  String triageEditChip(String label);

  /// Names the notes that a suggestion came from.
  ///
  /// In en, this message translates to:
  /// **'because: near {titles}'**
  String triageBecause(String titles);

  /// The mark on a tag suggestion that does not exist yet.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get triageNewTag;

  /// Said on a card with no suggestions.
  ///
  /// In en, this message translates to:
  /// **'Nothing to suggest for this note.'**
  String get triageNoSuggestions;

  /// Said on a card whose note has not been embedded yet.
  ///
  /// In en, this message translates to:
  /// **'Notebook and tag suggestions come once this note is read.'**
  String get triageNotRead;

  /// Said at the top of Triage while the person's AI is not used.
  ///
  /// In en, this message translates to:
  /// **'Suggestions come from your notes. Set up AI in Settings for better titles.'**
  String get triageNoAi;

  /// Said when Related notes are off, so there are no notebook and tag suggestions.
  ///
  /// In en, this message translates to:
  /// **'Turn on Related notes to get notebook and tag suggestions'**
  String get triageRelatedOff;

  /// The button that turns Related notes on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get triageTurnOn;

  /// Said on a card when the model could not be asked.
  ///
  /// In en, this message translates to:
  /// **'{reason} Showing suggestions from your notes.'**
  String triageAiUnavailable(String reason);

  /// Said on a card whose note changed elsewhere; it is read again before it can be filed.
  ///
  /// In en, this message translates to:
  /// **'Changed on another device'**
  String get triageChanged;

  /// The question before every accepted card is filed at once.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{File 1 note?} other{File {count} notes?}}'**
  String triageConfirmTitle(int count);

  /// The hint of the field where a suggestion is changed.
  ///
  /// In en, this message translates to:
  /// **'Type a value'**
  String get triageEditHint;

  /// The button that takes the changed suggestion.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get triageEditUse;

  /// The title of the Inbox settings.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get triageSettingsTitle;

  /// The setting that shows the bar above the Inbox's notes.
  ///
  /// In en, this message translates to:
  /// **'Show Triage bar'**
  String get triageSettingsShowBar;

  /// Explains the Show Triage bar setting.
  ///
  /// In en, this message translates to:
  /// **'Above the Inbox\'s notes: how many wait to be filed, and a button to go through them.'**
  String get triageSettingsShowBarHelp;

  /// The setting that suggests titles.
  ///
  /// In en, this message translates to:
  /// **'Suggest titles'**
  String get triageSettingsTitles;

  /// Explains the Suggest titles setting.
  ///
  /// In en, this message translates to:
  /// **'Offers the first sentence as the title when a note\'s own is empty, a date, “Untitled” or cut short.'**
  String get triageSettingsTitlesHelp;

  /// The setting that suggests links to other notes.
  ///
  /// In en, this message translates to:
  /// **'Suggest links'**
  String get triageSettingsLinks;

  /// Explains the Suggest links setting.
  ///
  /// In en, this message translates to:
  /// **'Offers links to notes the text names, and to near notes, as a Related line at the end of the note.'**
  String get triageSettingsLinksHelp;

  /// The setting for how many tags a card suggests.
  ///
  /// In en, this message translates to:
  /// **'Maximum tags per note'**
  String get triageSettingsMaxTags;

  /// The setting that lets the person's AI rank Inbox suggestions.
  ///
  /// In en, this message translates to:
  /// **'Use AI for Inbox suggestions'**
  String get triageSettingsUseAi;

  /// Explains the Use AI for Inbox suggestions setting.
  ///
  /// In en, this message translates to:
  /// **'Sends the note and the names of likely notebooks and tags to your AI provider.'**
  String get triageSettingsUseAiHelp;

  /// The settings row that opens the Inbox settings.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get triageSettingsOpen;

  /// The title of the page that lists open loops: promises found in the notes.
  ///
  /// In en, this message translates to:
  /// **'Open loops'**
  String get digestLoopsTitle;

  /// How many open loops the list holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open loop} other{{count} open loops}}'**
  String digestLoopsCount(int count);

  /// The title of the empty list of open loops.
  ///
  /// In en, this message translates to:
  /// **'No open loops'**
  String get digestLoopsEmptyTitle;

  /// What the empty list of open loops says will appear in it.
  ///
  /// In en, this message translates to:
  /// **'When you write things like “I\'ll send the deck”, “waiting on Rudo” or “need to check the lease”, Kanso notices and lists them here, so nothing slips.'**
  String get digestLoopsEmptyMessage;

  /// The title shown when the open loops detector is turned off.
  ///
  /// In en, this message translates to:
  /// **'Open loops are off'**
  String get digestLoopsOffTitle;

  /// How to turn the open loops detector back on.
  ///
  /// In en, this message translates to:
  /// **'Turn them on in Settings, under Brief and review.'**
  String get digestLoopsOffMessage;

  /// The heading of open loops that the writer will do.
  ///
  /// In en, this message translates to:
  /// **'I will'**
  String get digestKindMine;

  /// The heading of open loops that somebody else owes the writer.
  ///
  /// In en, this message translates to:
  /// **'Waiting on'**
  String get digestKindWaiting;

  /// The heading of open loops that are questions to answer.
  ///
  /// In en, this message translates to:
  /// **'To find out'**
  String get digestKindQuestion;

  /// The action that closes an open loop as done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get digestLoopDone;

  /// The action that hides a sentence that was wrongly taken for an open loop.
  ///
  /// In en, this message translates to:
  /// **'Not a loop'**
  String get digestLoopNotALoop;

  /// The action that turns an open loop into a task in its note.
  ///
  /// In en, this message translates to:
  /// **'Make task'**
  String get digestLoopMakeTask;

  /// The action that opens the note an open loop is in.
  ///
  /// In en, this message translates to:
  /// **'Open note'**
  String get digestLoopOpenNote;

  /// The label of an open loop an AI pass found and the person approved.
  ///
  /// In en, this message translates to:
  /// **'Found by AI'**
  String get digestLoopFromAi;

  /// What is said when an open loop was already gone from its note.
  ///
  /// In en, this message translates to:
  /// **'That sentence is not in the note any more.'**
  String get digestLoopGone;

  /// The button that reads a page of open loops again.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get digestLoopsRefresh;

  /// The title of the page that shows what is due today and what is open.
  ///
  /// In en, this message translates to:
  /// **'Morning brief'**
  String get digestBriefTitle;

  /// The title shown when the morning brief has nothing in it.
  ///
  /// In en, this message translates to:
  /// **'You\'re all clear'**
  String get digestBriefEmptyTitle;

  /// What the empty morning brief says will appear in it.
  ///
  /// In en, this message translates to:
  /// **'Each morning this page gathers what\'s due, the open loops in your notes, today\'s reminders and notes worth another look. Nothing needs you right now.'**
  String get digestBriefEmptyMessage;

  /// The heading of tasks due today or earlier in the morning brief.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get digestBriefDue;

  /// The heading of timed tasks due later today in the morning brief.
  ///
  /// In en, this message translates to:
  /// **'Later today'**
  String get digestBriefLater;

  /// The heading of open loops in the morning brief.
  ///
  /// In en, this message translates to:
  /// **'Open loops'**
  String get digestBriefLoops;

  /// The button that opens every open loop from the morning brief.
  ///
  /// In en, this message translates to:
  /// **'See all {count} open loops'**
  String digestBriefMoreLoops(int count);

  /// The heading of past notes the morning brief suggests.
  ///
  /// In en, this message translates to:
  /// **'From your notes'**
  String get digestBriefRelevant;

  /// A line of counts for yesterday in the morning brief.
  ///
  /// In en, this message translates to:
  /// **'Yesterday: {wrote, plural, =1{1 note written} other{{wrote} notes written}}, {finished} finished'**
  String digestBriefYesterday(int wrote, int finished);

  /// The title of the page that reviews the last seven days.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get digestReviewTitle;

  /// The name of a week in the weekly review, like Week 2026-W45.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String digestReviewWeek(String week);

  /// The button that shows the review of the week before.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get digestReviewPrevious;

  /// The button that shows the review of the week after.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get digestReviewNext;

  /// The heading of notes written or changed in the reviewed week.
  ///
  /// In en, this message translates to:
  /// **'Written'**
  String get digestReviewWritten;

  /// The heading of tasks and loops finished in the reviewed week.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get digestReviewFinished;

  /// The heading of open loops still open in the weekly review.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get digestReviewStillOpen;

  /// The heading of overdue tasks in the weekly review.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get digestReviewOverdue;

  /// The heading of recurring words and tags in the weekly review.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get digestReviewThemes;

  /// A recurring theme and how many notes it was in.
  ///
  /// In en, this message translates to:
  /// **'{term} · {count, plural, =1{1 note} other{{count} notes}}'**
  String digestReviewThemeNotes(String term, int count);

  /// The heading of tasks due in the week after the reviewed one.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get digestReviewNextWeek;

  /// What the weekly review says when the week has nothing in it.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show for this week.'**
  String get digestReviewNothing;

  /// The button that saves the weekly review as a note in the Journal.
  ///
  /// In en, this message translates to:
  /// **'Save as note'**
  String get digestReviewSave;

  /// What is said after the weekly review was saved as a note.
  ///
  /// In en, this message translates to:
  /// **'Saved to the Journal'**
  String get digestReviewSaved;

  /// The button that opens the note the weekly review was saved as.
  ///
  /// In en, this message translates to:
  /// **'Open saved note'**
  String get digestReviewOpenSaved;

  /// The title of the question asked when this week's review is already saved.
  ///
  /// In en, this message translates to:
  /// **'Replace the saved review?'**
  String get digestReviewReplaceTitle;

  /// What replacing a saved weekly review does.
  ///
  /// In en, this message translates to:
  /// **'This week\'s review is already saved in the Journal. Replacing it writes the current review over that note.'**
  String get digestReviewReplaceMessage;

  /// The button that replaces a saved weekly review.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get digestReviewReplace;

  /// What is said when the review could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the review. Try again.'**
  String get digestReviewError;

  /// What is said when a page of the brief or the loops could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this. Try again.'**
  String get digestError;

  /// The button that retries after a failure.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get digestRetry;

  /// A section of settings.
  ///
  /// In en, this message translates to:
  /// **'Brief and review'**
  String get settingsBrief;

  /// The settings row that turns the open loops detector on and off.
  ///
  /// In en, this message translates to:
  /// **'Find open loops'**
  String get settingsBriefLoops;

  /// The settings row that turns the morning brief notification on and off.
  ///
  /// In en, this message translates to:
  /// **'Morning brief'**
  String get settingsBriefMorning;

  /// The settings row that limits the morning brief to Monday to Friday.
  ///
  /// In en, this message translates to:
  /// **'Weekdays only'**
  String get settingsBriefMorningWeekdays;

  /// The settings row that turns the weekly review notification on and off.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get settingsBriefReview;

  /// The settings row that chooses the day of the weekly review.
  ///
  /// In en, this message translates to:
  /// **'Review day'**
  String get settingsBriefDay;

  /// The label of a time in the brief settings.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsBriefTime;

  /// The settings row that adds a tick after a sentence when its loop is done.
  ///
  /// In en, this message translates to:
  /// **'Mark done loops in the note'**
  String get settingsBriefMarkDone;

  /// What the brief and review settings do.
  ///
  /// In en, this message translates to:
  /// **'Finds things your notes say you will do, wait for or check, like “I\'ll send the deck”. Nothing leaves this phone. The notifications say only how much is due and open.'**
  String get settingsBriefDetail;

  /// What marking done loops in the note does.
  ///
  /// In en, this message translates to:
  /// **'Adds a tick after a sentence when you mark its loop done. Off, Kanso remembers it without touching your text.'**
  String get settingsBriefMarkDoneDetail;

  /// The button that moves a time 15 minutes earlier.
  ///
  /// In en, this message translates to:
  /// **'15 minutes earlier'**
  String get settingsBriefEarlier;

  /// The button that moves a time 15 minutes later.
  ///
  /// In en, this message translates to:
  /// **'15 minutes later'**
  String get settingsBriefLater;

  /// The name of a brief notification's tap.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get briefNotificationOpen;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// A day of the week.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// The button that asks the AI to read recent notes for promises the rules missed.
  ///
  /// In en, this message translates to:
  /// **'Find more open loops…'**
  String get digestFindLoops;

  /// The question before the AI reads recent notes.
  ///
  /// In en, this message translates to:
  /// **'Find more open loops?'**
  String get digestFindTitle;

  /// What reading the notes means.
  ///
  /// In en, this message translates to:
  /// **'Read your notes from the last {days} days with the model at {host} to find promises the rules missed? Locked notes and notes tagged #ai-exclude are left out.'**
  String digestFindMessage(int days, String host);

  /// The button that starts reading the notes.
  ///
  /// In en, this message translates to:
  /// **'Find loops'**
  String get digestFindConfirm;

  /// Shown while the AI reads the notes.
  ///
  /// In en, this message translates to:
  /// **'Reading your notes…'**
  String get digestFinding;

  /// The title of the sheet that lists what the AI found.
  ///
  /// In en, this message translates to:
  /// **'Open loops found'**
  String get digestFoundTitle;

  /// Said when the AI found nothing new.
  ///
  /// In en, this message translates to:
  /// **'No more open loops found.'**
  String get digestFoundNone;

  /// The button that keeps the ticked proposals.
  ///
  /// In en, this message translates to:
  /// **'Keep selected'**
  String get digestFoundKeep;

  /// Said after keeping proposals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Kept 1 open loop.} other{Kept {count} open loops.}}'**
  String digestFoundKept(int count);

  /// The button that asks the AI for a short paragraph.
  ///
  /// In en, this message translates to:
  /// **'Summarise'**
  String get digestSummarise;

  /// Shown while the AI writes a summary.
  ///
  /// In en, this message translates to:
  /// **'Writing…'**
  String get digestSummarising;

  /// The label over a summary the AI wrote.
  ///
  /// In en, this message translates to:
  /// **'Summary by AI'**
  String get digestSummaryLabel;

  /// The button that stops the AI.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get digestStop;

  /// The title of the card over today's note.
  ///
  /// In en, this message translates to:
  /// **'Your morning brief'**
  String get digestMorningBrief;

  /// The line on the card over today's note.
  ///
  /// In en, this message translates to:
  /// **'{due, plural, =0{Nothing due} =1{1 due} other{{due} due}}, {loops, plural, =0{no open loops} =1{1 open loop} other{{loops} open loops}}'**
  String digestMorningBriefCounts(int due, int loops);

  /// Under the title when no note waits in the Inbox.
  ///
  /// In en, this message translates to:
  /// **'Triage files the notes that land in your Inbox. For each one it suggests a notebook, tags, a title and links, and nothing changes until you accept. New captures will wait here.'**
  String get triageEmptyMessage;

  /// Title when the weekly review has nothing to show.
  ///
  /// In en, this message translates to:
  /// **'A quiet week'**
  String get digestReviewEmptyTitle;

  /// Under the title when the weekly review has nothing to show.
  ///
  /// In en, this message translates to:
  /// **'The weekly review gathers the notes you wrote, the tasks you finished, the loops still open and what\'s due next. Nothing happened this week yet: write something or tick a task off and it shows up here.'**
  String get digestReviewEmptyMessage;

  /// An AI request was refused for its key.
  ///
  /// In en, this message translates to:
  /// **'Your model turned the key down. The API key was refused. Check it in Settings › AI, then try again.'**
  String get aiTroubleKey;

  /// An AI request was rate limited.
  ///
  /// In en, this message translates to:
  /// **'Your model is busy. It\'s limiting requests right now. Wait a moment, then try again.'**
  String get aiTroubleBusy;

  /// An AI request timed out.
  ///
  /// In en, this message translates to:
  /// **'Your model took too long. It didn\'t answer in time. Try again, or pick a smaller model in Settings › AI.'**
  String get aiTroubleSlow;

  /// The configured model was not found.
  ///
  /// In en, this message translates to:
  /// **'Your model wasn\'t found. The model named in Settings › AI isn\'t available. Choose another, then try again.'**
  String get aiTroubleMissing;

  /// A local model server could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your model. Is {app} running? Start it, then try again.'**
  String aiTroubleReachLocal(String app);

  /// A model could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your model. Check your connection and the address in Settings › AI, then try again.'**
  String get aiTroubleReach;

  /// AI is not configured.
  ///
  /// In en, this message translates to:
  /// **'AI isn\'t set up yet. Choose a model in Settings › AI to use this.'**
  String get aiTroubleSetup;

  /// Any other AI failure.
  ///
  /// In en, this message translates to:
  /// **'Your model ran into a problem. Try again. If it keeps happening, check Settings › AI.'**
  String get aiTroubleOther;

  /// An AI request needs an API key and none is saved.
  ///
  /// In en, this message translates to:
  /// **'No API key is saved. Add one in Settings › AI: choose your provider, then paste the key into API key.'**
  String get aiTroubleMissingKey;

  /// No model name is set.
  ///
  /// In en, this message translates to:
  /// **'No model is chosen. Pick a model in Settings › AI, then try again.'**
  String get aiTroubleMissingModel;

  /// The model server's address is empty.
  ///
  /// In en, this message translates to:
  /// **'No server address is set. Enter the server\'s address in Settings › AI, then try again.'**
  String get aiTroubleMissingUrl;

  /// No agent is chosen.
  ///
  /// In en, this message translates to:
  /// **'No agent is set up. Choose an agent in Settings › AI, or type the command of your own. Then try again.'**
  String get aiTroubleNoAgent;

  /// The chosen agent is not on the computer.
  ///
  /// In en, this message translates to:
  /// **'Your agent isn\'t installed. Install it, or choose another agent in Settings › AI and use Find to check again.'**
  String get aiTroubleAgentNotInstalled;

  /// The chosen agent needs a newer Node.
  ///
  /// In en, this message translates to:
  /// **'Your agent needs a newer Node. Install the Node version it asks for, then use Find again in Settings › AI.'**
  String get aiTroubleAgentNeedsNode;

  /// A task needs a model that can use tools.
  ///
  /// In en, this message translates to:
  /// **'This model can\'t use tools. Pick a model that supports tools in Settings › AI.'**
  String get aiTroubleNoTools;

  /// The model's server answered with a 5xx error.
  ///
  /// In en, this message translates to:
  /// **'Your model\'s server had a problem. That\'s on its side. Wait a moment, then try again.'**
  String get aiTroubleServerDown;

  /// A proxy, gateway, firewall or region limit refused an AI request before it reached the provider.
  ///
  /// In en, this message translates to:
  /// **'Something blocked the request. A proxy, firewall or region limit turned it away before it reached your model, so it isn\'t your API key. Check your network and the address in Settings › AI, then try again.'**
  String get aiTroubleBlocked;

  /// A local model server could not be reached, and the error doesn't say which app serves it.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach your model. Is Ollama or LM Studio running? Start it, then try again.'**
  String get aiTroubleReachLocalModel;

  /// Retries the AI action that failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get aiTroubleRetry;

  /// Opens the AI settings from a failure.
  ///
  /// In en, this message translates to:
  /// **'AI settings'**
  String get aiTroubleSettings;

  /// The title of the Agent tasks page.
  ///
  /// In en, this message translates to:
  /// **'Agent tasks'**
  String get agentTasksTitle;

  /// The row in the AI sheet that opens Agent tasks.
  ///
  /// In en, this message translates to:
  /// **'Agent task'**
  String get agentTasksEntry;

  /// The action that gives an agent the chosen notes to work on.
  ///
  /// In en, this message translates to:
  /// **'Ask an agent'**
  String get noteListAskAgent;

  /// The label of the goal field.
  ///
  /// In en, this message translates to:
  /// **'What should the AI do?'**
  String get agentTasksGoalLabel;

  /// An example goal in the goal field.
  ///
  /// In en, this message translates to:
  /// **'Merge my Lisbon trip notes into one plan'**
  String get agentTasksGoalHint;

  /// The button that starts an agent task.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get agentTasksStart;

  /// Says how many notes the task is limited to.
  ///
  /// In en, this message translates to:
  /// **'Working on {count, plural, =1{1 chosen note} other{{count} chosen notes}}'**
  String agentTasksChosenNotes(int count);

  /// The title shown with no agent tasks.
  ///
  /// In en, this message translates to:
  /// **'No agent tasks yet'**
  String get agentTasksEmptyTitle;

  /// The text shown with no agent tasks.
  ///
  /// In en, this message translates to:
  /// **'Give the AI a goal. It reads your notes and proposes changes. Nothing is written until you review and apply them.'**
  String get agentTasksEmptyMessage;

  /// Said of a task the AI is working on.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get agentTaskWorking;

  /// Said of a task waiting for another to finish.
  ///
  /// In en, this message translates to:
  /// **'Waiting its turn'**
  String get agentTaskWaiting;

  /// Said of a task that proposed no changes.
  ///
  /// In en, this message translates to:
  /// **'The AI found nothing to change.'**
  String get agentTaskNothing;

  /// Said of a task with changes waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change to review} other{{count} changes to review}}'**
  String agentTaskReady(int count);

  /// Said of a task whose changes were applied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Applied 1 change} other{Applied {count} changes}}'**
  String agentTaskApplied(int count);

  /// Said of a task whose changes were taken back.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get agentTaskUndone;

  /// How many notes the AI has read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note read} other{{count} notes read}}'**
  String agentTaskNotesRead(int count);

  /// The button that stops a task.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get agentTaskStop;

  /// The button that opens the changes of a task.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get agentTaskReview;

  /// The button that answers the AI's question.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get agentTaskAnswer;

  /// The button that sends the answer.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get agentTaskSend;

  /// The button that removes a task from the list.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get agentTaskDismiss;

  /// The title shown when an agent task failed to start.
  ///
  /// In en, this message translates to:
  /// **'The AI couldn\'t do that'**
  String get agentTroubleTitle;

  /// Shown when agent tasks are turned off.
  ///
  /// In en, this message translates to:
  /// **'Agent tasks are turned off. You can turn them on in Settings.'**
  String get agentTroubleOff;

  /// Shown when AI is turned off.
  ///
  /// In en, this message translates to:
  /// **'AI is turned off. You can turn it on in Settings.'**
  String get agentTroubleAiOff;

  /// Shown when an agent task could not run.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reaching the AI. Check your connection and the AI settings, then try again.'**
  String get agentTroubleGeneric;

  /// The button that retries.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get agentTroubleTryAgain;

  /// The button that opens the AI settings.
  ///
  /// In en, this message translates to:
  /// **'AI settings'**
  String get agentTroubleSettings;

  /// The title of the page that reviews an agent's changes.
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get agentReviewTitle;

  /// The button that applies the chosen changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply} =1{Apply 1 change} other{Apply {count} changes}}'**
  String agentReviewApply(int count);

  /// Which change of how many is shown.
  ///
  /// In en, this message translates to:
  /// **'{number} of {total}'**
  String agentReviewPosition(int number, int total);

  /// The switch that stops a merge from trashing the notes it combined.
  ///
  /// In en, this message translates to:
  /// **'Keep the original notes'**
  String get agentReviewKeep;

  /// Said of a merge that trashes its sources.
  ///
  /// In en, this message translates to:
  /// **'The original notes move to the Trash.'**
  String get agentReviewTrashed;

  /// Said of a merge that keeps its sources.
  ///
  /// In en, this message translates to:
  /// **'The original notes stay where they are.'**
  String get agentReviewKept;

  /// Warning on a change to a note that changed.
  ///
  /// In en, this message translates to:
  /// **'This note changed since the AI read it. Ticking it applies the change over yours.'**
  String get agentReviewChangedSince;

  /// Warning on a change to a note outside the chosen ones.
  ///
  /// In en, this message translates to:
  /// **'Not one of the notes you chose'**
  String get agentReviewOutside;

  /// Warning on a change to a published note.
  ///
  /// In en, this message translates to:
  /// **'This note is published'**
  String get agentReviewPublished;

  /// The kind of a change that makes a note.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get agentReviewKindCreate;

  /// The kind of a change that edits a note.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get agentReviewKindEdit;

  /// The kind of a change that moves a note.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get agentReviewKindMove;

  /// The kind of a change that merges notes.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get agentReviewKindMerge;

  /// The heading over the AI's last message.
  ///
  /// In en, this message translates to:
  /// **'From the AI'**
  String get agentReviewFromAgent;

  /// Shown when a review has no changes.
  ///
  /// In en, this message translates to:
  /// **'The AI didn\'t propose any changes.'**
  String get agentReviewNothing;

  /// The button that takes back the applied changes.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get agentReviewUndo;

  /// The heading of the agent tasks settings.
  ///
  /// In en, this message translates to:
  /// **'Agent tasks'**
  String get agentSettingsTitle;

  /// The switch that turns agent tasks on.
  ///
  /// In en, this message translates to:
  /// **'Allow agent tasks'**
  String get agentSettingsEnabled;

  /// The heading over what an agent may propose.
  ///
  /// In en, this message translates to:
  /// **'The AI may propose'**
  String get agentSettingsMayPropose;

  /// A thing an agent may propose.
  ///
  /// In en, this message translates to:
  /// **'New notes'**
  String get agentSettingsNewNotes;

  /// A thing an agent may propose.
  ///
  /// In en, this message translates to:
  /// **'Edits to notes'**
  String get agentSettingsEdits;

  /// A thing an agent may propose.
  ///
  /// In en, this message translates to:
  /// **'Moves to another notebook'**
  String get agentSettingsMoves;

  /// A thing an agent may propose.
  ///
  /// In en, this message translates to:
  /// **'Merging notes'**
  String get agentSettingsMerges;

  /// The heading over how long one agent task may run.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get agentSettingsTimeLimit;

  /// A time limit choice, in minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String agentSettingsMinutes(int minutes);

  /// The heading over how many notes one agent task may read.
  ///
  /// In en, this message translates to:
  /// **'Notes it may read'**
  String get agentSettingsMaxNotes;

  /// The switch that makes a task that reads every notebook ask first.
  ///
  /// In en, this message translates to:
  /// **'Ask before reading all notebooks'**
  String get agentSettingsAskAll;

  /// The label of the notebook the agent puts new notes in.
  ///
  /// In en, this message translates to:
  /// **'New notes go in'**
  String get agentTasksNewNotesIn;

  /// The default notebook for the notes an agent makes.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get agentTasksInbox;

  /// The title of the question before a task that can read every notebook.
  ///
  /// In en, this message translates to:
  /// **'Let the AI read all your notebooks?'**
  String get agentTasksReadAllTitle;

  /// The question before a task that can read every notebook.
  ///
  /// In en, this message translates to:
  /// **'No notes were chosen, so this task may read every notebook that is not locked. Locked notes and notes tagged #ai-exclude stay out of reach.'**
  String get agentTasksReadAllBody;

  /// The button that agrees to a task reading every notebook.
  ///
  /// In en, this message translates to:
  /// **'Read all notebooks'**
  String get agentTasksReadAllConfirm;

  /// The button that does not start the task.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get agentTasksReadAllCancel;

  /// The note under the agent task settings.
  ///
  /// In en, this message translates to:
  /// **'An agent reads only notes that are not locked, not in the Trash and not tagged #ai-exclude. It never writes; you approve every change.'**
  String get agentSettingsFooter;

  /// Button on a voice note that asks the person's own AI to tidy it.
  ///
  /// In en, this message translates to:
  /// **'Tidy'**
  String get voiceTidy;

  /// The strip over a voice note that can be tidied.
  ///
  /// In en, this message translates to:
  /// **'Tidy this voice note: a title, short paragraphs and tasks. The transcript stays.'**
  String get voiceTidyOffer;

  /// Shown while the AI tidies a voice note.
  ///
  /// In en, this message translates to:
  /// **'Tidying…'**
  String get voiceTidyWorking;

  /// Why tidying a voice note failed; the note is unchanged.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t tidy this note: {reason}.'**
  String voiceTidyFailed(String reason);

  /// The note menu's action that summarises a recording with the person's own AI.
  ///
  /// In en, this message translates to:
  /// **'Summarise recording'**
  String get recordingSummaryMenu;

  /// Title of the sheet that summarises a recording.
  ///
  /// In en, this message translates to:
  /// **'Summarise recording'**
  String get recordingSummaryTitle;

  /// Closes the summarise recording sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get recordingSummaryClose;

  /// Said when Summarise recording can't be used on this note.
  ///
  /// In en, this message translates to:
  /// **'To summarise a recording, turn on AI in Settings and open a note that holds the transcript of a recording. Locked notes, notes in the trash and notes tagged #ai-exclude are never sent.'**
  String get recordingSummaryUnavailable;

  /// Under the question that asks where the transcript goes.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent until you choose Send. You will see the summary and the action items before anything is written.'**
  String get recordingSummaryNothingYet;

  /// Said when the note already holds a summary.
  ///
  /// In en, this message translates to:
  /// **'This note already has a summary. A new one replaces it.'**
  String get recordingSummaryReplacesNote;

  /// Shown while the AI summarises a recording.
  ///
  /// In en, this message translates to:
  /// **'Summarising the transcript…'**
  String get recordingSummaryWorking;

  /// Under the working line.
  ///
  /// In en, this message translates to:
  /// **'Cancel stops the request. The note is not changed.'**
  String get recordingSummaryCancelHint;

  /// Said after a summary failed.
  ///
  /// In en, this message translates to:
  /// **'The note is not changed.'**
  String get recordingSummaryUnchanged;

  /// Sends the transcript to the person's AI.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get recordingSummarySend;

  /// Stops summarising.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recordingSummaryCancel;

  /// Throws the summary away without writing it.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recordingSummaryDiscard;

  /// Writes the summary and the ticked action items into the note.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get recordingSummaryApply;

  /// Asks the AI for the summary again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get recordingSummaryTryAgain;

  /// Heading of the summary points.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get recordingSummarySectionSummary;

  /// Heading of the decisions.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get recordingSummarySectionDecisions;

  /// Heading of the action items.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get recordingSummarySectionActions;

  /// Under the Action items heading.
  ///
  /// In en, this message translates to:
  /// **'Only the ticked ones are written into the note.'**
  String get recordingSummaryActionsHint;

  /// Said when a very long transcript was cut.
  ///
  /// In en, this message translates to:
  /// **'The transcript was long, so only its first part was summarised.'**
  String get recordingSummaryCut;

  /// Notice after a summary was written, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Summary added above the transcript.'**
  String get recordingSummaryAdded;

  /// Notice after a summary replaced an earlier one, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Summary replaced.'**
  String get recordingSummaryReplaced;

  /// Said when asking the AI for a summary failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t summarise this recording. {reason}'**
  String recordingSummaryFailed(String reason);

  /// Said under the review when Apply could not write the summary (the note was locked, changed or lost its transcript meanwhile).
  ///
  /// In en, this message translates to:
  /// **'Nothing was written. {reason}'**
  String recordingSummaryApplyFailed(String reason);

  /// Said when the AI gave items the transcript does not back.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One item was left out for want of a quote from the recording.} other{{count} items were left out for want of a quote from the recording.}}'**
  String recordingSummaryDropped(int count);

  /// Button that tries tidying a voice note again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get voiceTidyTryAgain;

  /// Settings section for voice capture.
  ///
  /// In en, this message translates to:
  /// **'Voice notes'**
  String get voiceSettingsCaptureSection;

  /// Settings row: whether voice notes are tidied by AI.
  ///
  /// In en, this message translates to:
  /// **'Tidy voice notes'**
  String get voiceSettingsTidy;

  /// Tidy voice notes: never.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get voiceSettingsTidyOff;

  /// Tidy voice notes: a Tidy button is offered each time.
  ///
  /// In en, this message translates to:
  /// **'Ask each time'**
  String get voiceSettingsTidyAsk;

  /// Tidy voice notes: every capture is tidied.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get voiceSettingsTidyAlways;

  /// Explains tidying voice notes.
  ///
  /// In en, this message translates to:
  /// **'Your own AI gives a voice note a title, short paragraphs and tasks for what was said you would do. Only the words are sent. The transcript stays in the note, folded under it.'**
  String get voiceSettingsTidyHelp;

  /// Says tidying needs AI to be set up.
  ///
  /// In en, this message translates to:
  /// **'Set up AI in Settings › AI to tidy notes.'**
  String get voiceSettingsTidyNeedsAi;

  /// Settings row: recordings over three minutes are meetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get voiceSettingsMeetings;

  /// Explains the meetings switch.
  ///
  /// In en, this message translates to:
  /// **'Treat recordings longer than 3 minutes as meetings. Tidy gives them a Summary, Decisions, Action items and Notes, and their audio is kept.'**
  String get voiceSettingsMeetingsHelp;

  /// Settings row: keep the recording's audio with the note.
  ///
  /// In en, this message translates to:
  /// **'Keep audio'**
  String get voiceSettingsKeepAudio;

  /// Explains the keep audio switch.
  ///
  /// In en, this message translates to:
  /// **'Attach the recording to the voice note. Audio over 10 MB isn\'t kept; the transcript always is.'**
  String get voiceSettingsKeepAudioHelp;

  /// Settings row: allow the system's server recognizer.
  ///
  /// In en, this message translates to:
  /// **'Use the speech server when needed'**
  String get voiceSettingsServer;

  /// Explains the server recognizer switch and its privacy cost.
  ///
  /// In en, this message translates to:
  /// **'When this phone can\'t turn a recording into text by itself, it can send the audio to the system\'s speech service to be transcribed. Off, such a recording waits here, untouched.'**
  String get voiceSettingsServerHelp;

  /// How many recordings wait.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording is waiting to be transcribed} other{{count} recordings are waiting to be transcribed}}'**
  String voiceSettingsWaiting(int count);

  /// Notice after a voice note was tidied; Undo puts it back as it was.
  ///
  /// In en, this message translates to:
  /// **'Tidied this voice note'**
  String get voiceTidyDone;

  /// Flashcards, Quiz Me and drafting: review title.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get flashcardsReviewTitle;

  /// Flashcards, Quiz Me and drafting: show answer.
  ///
  /// In en, this message translates to:
  /// **'Show Answer'**
  String get flashcardsShowAnswer;

  /// Flashcards, Quiz Me and drafting: again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get flashcardsAgain;

  /// Flashcards, Quiz Me and drafting: hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get flashcardsHard;

  /// Flashcards, Quiz Me and drafting: good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get flashcardsGood;

  /// Flashcards, Quiz Me and drafting: easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get flashcardsEasy;

  /// Flashcards, Quiz Me and drafting: swipe hint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left for Again, right for Good'**
  String get flashcardsSwipeHint;

  /// Flashcards, Quiz Me and drafting: done for today.
  ///
  /// In en, this message translates to:
  /// **'Done for today.'**
  String get flashcardsDoneForToday;

  /// Flashcards, Quiz Me and drafting: done body.
  ///
  /// In en, this message translates to:
  /// **'Come back when more cards are due. Cards are lines written as question :: answer in your notes.'**
  String get flashcardsDoneBody;

  /// Flashcards, Quiz Me and drafting: review more.
  ///
  /// In en, this message translates to:
  /// **'Review More'**
  String get flashcardsReviewMore;

  /// Flashcards, Quiz Me and drafting: no cards title.
  ///
  /// In en, this message translates to:
  /// **'No cards yet'**
  String get flashcardsNoCardsTitle;

  /// Flashcards, Quiz Me and drafting: no cards body.
  ///
  /// In en, this message translates to:
  /// **'Write a line like  What is FSRS? :: A scheduler  in any note. Each such line is a flashcard.'**
  String get flashcardsNoCardsBody;

  /// Flashcards, Quiz Me and drafting: stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get flashcardsStats;

  /// Flashcards, Quiz Me and drafting: settings.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcardsSettings;

  /// Flashcards, Quiz Me and drafting: suspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend Card'**
  String get flashcardsSuspend;

  /// Flashcards, Quiz Me and drafting: suspended.
  ///
  /// In en, this message translates to:
  /// **'Card suspended.'**
  String get flashcardsSuspended;

  /// Flashcards, Quiz Me and drafting: open note.
  ///
  /// In en, this message translates to:
  /// **'Open Note'**
  String get flashcardsOpenNote;

  /// Flashcards, Quiz Me and drafting: stats total.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get flashcardsStatsTotal;

  /// Flashcards, Quiz Me and drafting: stats due.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get flashcardsStatsDue;

  /// Flashcards, Quiz Me and drafting: stats new.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get flashcardsStatsNew;

  /// Flashcards, Quiz Me and drafting: stats suspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get flashcardsStatsSuspended;

  /// Flashcards, Quiz Me and drafting: stats per day.
  ///
  /// In en, this message translates to:
  /// **'Reviews, last 30 days'**
  String get flashcardsStatsPerDay;

  /// Flashcards, Quiz Me and drafting: stats retention.
  ///
  /// In en, this message translates to:
  /// **'Retention, last 30 days'**
  String get flashcardsStatsRetention;

  /// Flashcards, Quiz Me and drafting: stats forecast.
  ///
  /// In en, this message translates to:
  /// **'Due, next 7 days'**
  String get flashcardsStatsForecast;

  /// Flashcards, Quiz Me and drafting: stats hardest.
  ///
  /// In en, this message translates to:
  /// **'Hardest cards'**
  String get flashcardsStatsHardest;

  /// Flashcards, Quiz Me and drafting: stats none.
  ///
  /// In en, this message translates to:
  /// **'Nothing reviewed yet.'**
  String get flashcardsStatsNone;

  /// Flashcards, Quiz Me and drafting: new per day.
  ///
  /// In en, this message translates to:
  /// **'New cards a day'**
  String get flashcardsNewPerDay;

  /// Flashcards, Quiz Me and drafting: reviews per day.
  ///
  /// In en, this message translates to:
  /// **'Reviews a day'**
  String get flashcardsReviewsPerDay;

  /// Flashcards, Quiz Me and drafting: target recall.
  ///
  /// In en, this message translates to:
  /// **'Target recall'**
  String get flashcardsTargetRecall;

  /// Flashcards, Quiz Me and drafting: daily reminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get flashcardsDailyReminder;

  /// Flashcards, Quiz Me and drafting: reminder off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get flashcardsReminderOff;

  /// Flashcards, Quiz Me and drafting: show icons.
  ///
  /// In en, this message translates to:
  /// **'Show card icons in the editor'**
  String get flashcardsShowIcons;

  /// Flashcards, Quiz Me and drafting: reset history.
  ///
  /// In en, this message translates to:
  /// **'Reset Review History…'**
  String get flashcardsResetHistory;

  /// Flashcards, Quiz Me and drafting: reset title.
  ///
  /// In en, this message translates to:
  /// **'Reset review history?'**
  String get flashcardsResetTitle;

  /// Flashcards, Quiz Me and drafting: reset body.
  ///
  /// In en, this message translates to:
  /// **'Every card starts again as new, on all your devices. The cards in your notes stay.'**
  String get flashcardsResetBody;

  /// Flashcards, Quiz Me and drafting: reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get flashcardsReset;

  /// Flashcards, Quiz Me and drafting: make cards.
  ///
  /// In en, this message translates to:
  /// **'Make Flashcards…'**
  String get flashcardsMakeCards;

  /// Flashcards, Quiz Me and drafting: make blocked excluded.
  ///
  /// In en, this message translates to:
  /// **'This note is excluded from AI.'**
  String get flashcardsMakeBlockedExcluded;

  /// Flashcards, Quiz Me and drafting: make reading.
  ///
  /// In en, this message translates to:
  /// **'Reading the note…'**
  String get flashcardsMakeReading;

  /// Flashcards, Quiz Me and drafting: source not found.
  ///
  /// In en, this message translates to:
  /// **'Source not found'**
  String get flashcardsSourceNotFound;

  /// Flashcards, Quiz Me and drafting: no suggestions.
  ///
  /// In en, this message translates to:
  /// **'No cards came back. Try again.'**
  String get flashcardsNoSuggestions;

  /// Flashcards, Quiz Me and drafting: quiz me.
  ///
  /// In en, this message translates to:
  /// **'Quiz Me'**
  String get flashcardsQuizMe;

  /// Flashcards, Quiz Me and drafting: quiz hint.
  ///
  /// In en, this message translates to:
  /// **'Type your answer'**
  String get flashcardsQuizHint;

  /// Flashcards, Quiz Me and drafting: quiz check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get flashcardsQuizCheck;

  /// Flashcards, Quiz Me and drafting: quiz next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get flashcardsQuizNext;

  /// Flashcards, Quiz Me and drafting: quiz save card.
  ///
  /// In en, this message translates to:
  /// **'Save as Card'**
  String get flashcardsQuizSaveCard;

  /// Flashcards, Quiz Me and drafting: quiz done.
  ///
  /// In en, this message translates to:
  /// **'That was the round.'**
  String get flashcardsQuizDone;

  /// Flashcards, Quiz Me and drafting: quiz again.
  ///
  /// In en, this message translates to:
  /// **'Another Round'**
  String get flashcardsQuizAgain;

  /// Flashcards, Quiz Me and drafting: draft from.
  ///
  /// In en, this message translates to:
  /// **'Draft from This Note…'**
  String get flashcardsDraftFrom;

  /// Flashcards, Quiz Me and drafting: draft title.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get flashcardsDraftTitle;

  /// Flashcards, Quiz Me and drafting: draft sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get flashcardsDraftSources;

  /// Flashcards, Quiz Me and drafting: draft what.
  ///
  /// In en, this message translates to:
  /// **'What should it say, and for whom?'**
  String get flashcardsDraftWhat;

  /// Flashcards, Quiz Me and drafting: draft write.
  ///
  /// In en, this message translates to:
  /// **'Write Draft'**
  String get flashcardsDraftWrite;

  /// Flashcards, Quiz Me and drafting: draft stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get flashcardsDraftStop;

  /// Flashcards, Quiz Me and drafting: draft try again.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get flashcardsDraftTryAgain;

  /// Flashcards, Quiz Me and drafting: draft copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get flashcardsDraftCopy;

  /// Flashcards, Quiz Me and drafting: draft save.
  ///
  /// In en, this message translates to:
  /// **'Save as Note'**
  String get flashcardsDraftSave;

  /// Flashcards, Quiz Me and drafting: draft discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get flashcardsDraftDiscard;

  /// Flashcards, Quiz Me and drafting: draft discard title.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft?'**
  String get flashcardsDraftDiscardTitle;

  /// Flashcards, Quiz Me and drafting: draft discard body.
  ///
  /// In en, this message translates to:
  /// **'It has not been saved. Drafts are not kept.'**
  String get flashcardsDraftDiscardBody;

  /// Flashcards, Quiz Me and drafting: draft no source.
  ///
  /// In en, this message translates to:
  /// **'No source in your notes'**
  String get flashcardsDraftNoSource;

  /// Flashcards, Quiz Me and drafting: draft none.
  ///
  /// In en, this message translates to:
  /// **'None of these notes can be sent to AI. Locked notes and notes tagged #ai-exclude are never sent.'**
  String get flashcardsDraftNone;

  /// Flashcards, Quiz Me and drafting: draft no ai.
  ///
  /// In en, this message translates to:
  /// **'Drafting needs an AI provider. Choose one in Settings › AI.'**
  String get flashcardsDraftNoAi;

  /// Flashcards, Quiz Me and drafting: draft saved.
  ///
  /// In en, this message translates to:
  /// **'Saved the draft as a note.'**
  String get flashcardsDraftSaved;

  /// Flashcards, Quiz Me and drafting: draft review title.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get flashcardsDraftReviewTitle;

  /// Flashcards, Quiz Me and drafting: draft notebook.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get flashcardsDraftNotebook;

  /// Progress through a review, such as "3 of 20 · 5 new".
  ///
  /// In en, this message translates to:
  /// **'{at} of {total}{fresh, plural, =0{} other{ · {fresh} new}}'**
  String flashcardsProgress(int at, int total, int fresh);

  /// A grade button: its name and the time until the card returns.
  ///
  /// In en, this message translates to:
  /// **'{name} · {span}'**
  String flashcardsInterval(String name, String span);

  /// The button that adds the ticked suggested cards.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Add 1 Card} other{Add {n} Cards}}'**
  String flashcardsAddCards(int n);

  /// Confirms how many suggested cards were written into the note.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Added 1 card.} other{Added {n} cards.}}'**
  String flashcardsAdded(int n);

  /// Progress through a Quiz Me round.
  ///
  /// In en, this message translates to:
  /// **'Question {at} of {total}'**
  String flashcardsQuizProgress(int at, int total);

  /// Says which notes a draft sends to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Only this note is sent to your AI.} other{Only these {n} notes are sent to your AI.}}'**
  String flashcardsDraftSent(int n);

  /// The kind of draft: report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get flashcardsShapeReport;

  /// The kind of draft: essay.
  ///
  /// In en, this message translates to:
  /// **'Essay'**
  String get flashcardsShapeEssay;

  /// The kind of draft: update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get flashcardsShapeUpdate;

  /// The kind of draft: outline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get flashcardsShapeOutline;

  /// The kind of draft: custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get flashcardsShapeCustom;

  /// How long a draft should be: short.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get flashcardsLengthShort;

  /// How long a draft should be: medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get flashcardsLengthMedium;

  /// How long a draft should be: long.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get flashcardsLengthLong;

  /// A notebook menu row that writes a draft from the notebook's notes.
  ///
  /// In en, this message translates to:
  /// **'Draft from This Notebook…'**
  String get flashcardsDraftFromNotebook;

  /// A tag menu row that writes a draft from the notes with the tag.
  ///
  /// In en, this message translates to:
  /// **'Draft from This Tag…'**
  String get flashcardsDraftFromTag;

  /// A row of the menu for chosen notes that writes a draft from them.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Draft from This Note…} other{Draft from These {n} Notes…}}'**
  String flashcardsDraftFromNotes(int n);

  /// Said when a notebook or tag has no notes a draft may read.
  ///
  /// In en, this message translates to:
  /// **'There are no notes here that a draft can read. Locked notes and notes tagged #ai-exclude are never sent.'**
  String get flashcardsDraftNoNotes;

  /// Drafting: the line under a draft that has sentences no note supports.
  ///
  /// In en, this message translates to:
  /// **'Underlined: no source in your notes. These are left out when you save.'**
  String get flashcardsDraftNoSourceNote;

  /// Drafting: the switch that saves unsourced sentences too.
  ///
  /// In en, this message translates to:
  /// **'Keep sentences without a source'**
  String get flashcardsDraftKeepUnsourced;

  /// What Ask says when the notes do not hold the answer.
  ///
  /// In en, this message translates to:
  /// **'You never wrote that down.'**
  String get askNeverWrote;

  /// The heading of the notes nearest to a question the notes do not answer.
  ///
  /// In en, this message translates to:
  /// **'Closest notes'**
  String get askClosestNotes;

  /// The heading of the list of lines an answer rests on.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get askSources;

  /// The heading of the notes an answer read but did not cite.
  ///
  /// In en, this message translates to:
  /// **'Also read'**
  String get askAlsoRead;

  /// The label after a sentence whose cited lines were not sent.
  ///
  /// In en, this message translates to:
  /// **'Not found in your notes'**
  String get askNotFound;

  /// What touching an unverified sentence explains.
  ///
  /// In en, this message translates to:
  /// **'The answer said this, but the lines it pointed to aren\'t in the notes Kanso sent. Treat it as unverified.'**
  String get askNotFoundHint;

  /// The banner over an answer most of whose claims failed their check.
  ///
  /// In en, this message translates to:
  /// **'Most of this answer couldn\'t be checked against your notes.'**
  String get askBannerMostly;

  /// The banner over an answer that cites nothing.
  ///
  /// In en, this message translates to:
  /// **'This answer has no sources. Your model may not follow citation instructions; try a larger model.'**
  String get askBannerNoSources;

  /// The button that asks a question again over all notes.
  ///
  /// In en, this message translates to:
  /// **'Search all notes'**
  String get askSearchAll;

  /// The button that saves an answer as a note.
  ///
  /// In en, this message translates to:
  /// **'Save as note'**
  String get askSaveAsNote;

  /// What is said once an answer was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved as a note.'**
  String get askSavedAsNote;

  /// What is said when saving an answer failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the note.'**
  String get askSaveFailed;

  /// The button in a receipt's sheet that opens the note.
  ///
  /// In en, this message translates to:
  /// **'Open note'**
  String get askOpenNote;

  /// The title of the sheet that limits what a question searches.
  ///
  /// In en, this message translates to:
  /// **'Search in'**
  String get askScopeTitle;

  /// The scope that searches every note.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get askAllNotes;

  /// The label of the cross on the time chip.
  ///
  /// In en, this message translates to:
  /// **'Search without this time range'**
  String get askDropTime;

  /// While the model has the notes and has not yet written.
  ///
  /// In en, this message translates to:
  /// **'Reading your notes…'**
  String get askReading;

  /// While the answer is written.
  ///
  /// In en, this message translates to:
  /// **'Writing the answer…'**
  String get askWriting;

  /// While the receipts are checked.
  ///
  /// In en, this message translates to:
  /// **'Checking the sources…'**
  String get askChecking;

  /// The heading of the Ask settings.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get aiAskSection;

  /// The row that chooses how much of the notes a question may send.
  ///
  /// In en, this message translates to:
  /// **'Most each question may send'**
  String get aiAskBudget;

  /// The smallest size a question may be.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get aiAskBudgetSmall;

  /// The usual size a question may be.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get aiAskBudgetStandard;

  /// The largest size a question may be.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get aiAskBudgetLarge;

  /// The switch that checks an answer's receipts.
  ///
  /// In en, this message translates to:
  /// **'Check sources'**
  String get aiAskCheckSources;

  /// The warning under Check sources while it is off.
  ///
  /// In en, this message translates to:
  /// **'Without checking, an answer may cite lines that were never sent.'**
  String get aiAskCheckSourcesOff;

  /// What Check sources does while it is on.
  ///
  /// In en, this message translates to:
  /// **'Each cited line is checked against what was sent. A sentence that fails is marked as not found.'**
  String get aiAskCheckSourcesOn;

  /// The switch that follows links of the best notes.
  ///
  /// In en, this message translates to:
  /// **'Look up related notes through links'**
  String get aiAskUseLinks;

  /// What following links does.
  ///
  /// In en, this message translates to:
  /// **'Notes that link to the best matches, and notes they link to, are looked up too. Locked notes and notes tagged #ai-exclude are never followed.'**
  String get aiAskUseLinksFooter;

  /// Said when the lines a receipt pointed at are gone from the note.
  ///
  /// In en, this message translates to:
  /// **'These lines have changed since the answer was written.'**
  String get askLinesChanged;

  /// Under an answer that cites its lines: how many sentences cite nothing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sentence cites no lines of your notes.} other{{count} sentences cite no lines of your notes.}}'**
  String askNoSource(int count);

  /// No description provided for @peopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People & Projects'**
  String get peopleTitle;

  /// The line under the People & Projects title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages yet} =1{1 page} other{{count} pages}}'**
  String peopleSubtitle(int count);

  /// The count of suggestions beside People & Projects.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String peopleNewBadge(int count);

  /// No description provided for @peopleNewPerson.
  ///
  /// In en, this message translates to:
  /// **'New person…'**
  String get peopleNewPerson;

  /// No description provided for @peopleNewProject.
  ///
  /// In en, this message translates to:
  /// **'New project…'**
  String get peopleNewProject;

  /// No description provided for @peopleNewPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'New person'**
  String get peopleNewPersonTitle;

  /// No description provided for @peopleNewProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get peopleNewProjectTitle;

  /// No description provided for @peopleNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get peopleNameHint;

  /// No description provided for @peopleAlsoKnownAsHint.
  ///
  /// In en, this message translates to:
  /// **'Also known as (optional)'**
  String get peopleAlsoKnownAsHint;

  /// No description provided for @peopleCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get peopleCreate;

  /// No description provided for @peopleSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get peopleSuggestionsTitle;

  /// No description provided for @peoplePagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get peoplePagesTitle;

  /// No description provided for @peopleCreatePage.
  ///
  /// In en, this message translates to:
  /// **'Create page'**
  String get peopleCreatePage;

  /// No description provided for @peopleNotPerson.
  ///
  /// In en, this message translates to:
  /// **'Not a person'**
  String get peopleNotPerson;

  /// No description provided for @peopleNotProject.
  ///
  /// In en, this message translates to:
  /// **'Not a project'**
  String get peopleNotProject;

  /// No description provided for @peopleNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get peopleNotNow;

  /// Asked when a suggestion looks like another name of an existing page.
  ///
  /// In en, this message translates to:
  /// **'Is “{name}” the same as {page}?'**
  String peopleAliasQuestion(String name, String page);

  /// No description provided for @peopleAliasYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, add alias'**
  String get peopleAliasYes;

  /// No description provided for @peopleAliasNo.
  ///
  /// In en, this message translates to:
  /// **'No, different'**
  String get peopleAliasNo;

  /// No description provided for @peopleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No people or projects yet'**
  String get peopleEmptyTitle;

  /// No description provided for @peopleEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Kanso suggests a page when a name keeps coming up in your notes. Or make one yourself.'**
  String get peopleEmptyMessage;

  /// No description provided for @peopleSuggestionsOff.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are off. Turn them on in Settings › People & Projects.'**
  String get peopleSuggestionsOff;

  /// No description provided for @peopleKindPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get peopleKindPerson;

  /// No description provided for @peopleKindProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get peopleKindProject;

  /// No description provided for @peopleRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get peopleRefresh;

  /// No description provided for @peopleRefreshAll.
  ///
  /// In en, this message translates to:
  /// **'Refresh all'**
  String get peopleRefreshAll;

  /// No description provided for @peopleKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this version'**
  String get peopleKeep;

  /// No description provided for @peopleUnkeep.
  ///
  /// In en, this message translates to:
  /// **'Stop keeping this version'**
  String get peopleUnkeep;

  /// No description provided for @peopleCopyInto.
  ///
  /// In en, this message translates to:
  /// **'Copy into the note'**
  String get peopleCopyInto;

  /// No description provided for @peopleCopiedInto.
  ///
  /// In en, this message translates to:
  /// **'Copied into the note'**
  String get peopleCopiedInto;

  /// No description provided for @peopleHide.
  ///
  /// In en, this message translates to:
  /// **'Hide section'**
  String get peopleHide;

  /// No description provided for @peopleShowHidden.
  ///
  /// In en, this message translates to:
  /// **'Show hidden sections'**
  String get peopleShowHidden;

  /// No description provided for @peopleNotRight.
  ///
  /// In en, this message translates to:
  /// **'Not right'**
  String get peopleNotRight;

  /// Shows every line of a section.
  ///
  /// In en, this message translates to:
  /// **'Show all {total}'**
  String peopleShowAll(int total);

  /// No description provided for @peopleMergeWith.
  ///
  /// In en, this message translates to:
  /// **'Merge with…'**
  String get peopleMergeWith;

  /// No description provided for @peopleMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge with'**
  String get peopleMergeTitle;

  /// No description provided for @peopleMergeNone.
  ///
  /// In en, this message translates to:
  /// **'There is no other page to merge with.'**
  String get peopleMergeNone;

  /// Asks before merging two pages.
  ///
  /// In en, this message translates to:
  /// **'Merge into {name}?'**
  String peopleMergeConfirmTitle(String name);

  /// What a merge does.
  ///
  /// In en, this message translates to:
  /// **'This page\'s names and text move to {name}, and this page goes to the Trash.'**
  String peopleMergeConfirmMessage(String name);

  /// No description provided for @peopleMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get peopleMergeConfirm;

  /// No description provided for @peopleAddAlias.
  ///
  /// In en, this message translates to:
  /// **'Add alias…'**
  String get peopleAddAlias;

  /// No description provided for @peopleAddAliasTitle.
  ///
  /// In en, this message translates to:
  /// **'Another name'**
  String get peopleAddAliasTitle;

  /// No description provided for @peopleSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'People & Projects'**
  String get peopleSettingsTitle;

  /// No description provided for @peopleSettingsSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest people and projects'**
  String get peopleSettingsSuggest;

  /// No description provided for @peopleSettingsSuggestHelp.
  ///
  /// In en, this message translates to:
  /// **'Kanso looks for names that keep coming up in your notes, on this device only. Nothing becomes a page until you say so.'**
  String get peopleSettingsSuggestHelp;

  /// No description provided for @peopleSettingsWriteAi.
  ///
  /// In en, this message translates to:
  /// **'Write summaries with AI'**
  String get peopleSettingsWriteAi;

  /// No description provided for @peopleSettingsWriteAiHelp.
  ///
  /// In en, this message translates to:
  /// **'Off keeps the computed sections only.'**
  String get peopleSettingsWriteAiHelp;

  /// No description provided for @peopleSettingsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh AI sections'**
  String get peopleSettingsRefresh;

  /// No description provided for @peopleRefreshAuto.
  ///
  /// In en, this message translates to:
  /// **'What suits your model'**
  String get peopleRefreshAuto;

  /// No description provided for @peopleRefreshOpen.
  ///
  /// In en, this message translates to:
  /// **'When I open an out-of-date page'**
  String get peopleRefreshOpen;

  /// No description provided for @peopleRefreshPress.
  ///
  /// In en, this message translates to:
  /// **'Only when I press Refresh'**
  String get peopleRefreshPress;

  /// No description provided for @peopleSettingsDetectAi.
  ///
  /// In en, this message translates to:
  /// **'Use AI to find people and projects'**
  String get peopleSettingsDetectAi;

  /// No description provided for @peopleSettingsDetectAiHelp.
  ///
  /// In en, this message translates to:
  /// **'Once a day at most, your model labels the suggestions as people, projects or neither. It never makes a page.'**
  String get peopleSettingsDetectAiHelp;

  /// No description provided for @peopleSettingsDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed names'**
  String get peopleSettingsDismissed;

  /// No description provided for @peopleSuggestAgain.
  ///
  /// In en, this message translates to:
  /// **'Suggest again'**
  String get peopleSuggestAgain;

  /// No description provided for @peopleDismissedNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing dismissed.'**
  String get peopleDismissedNone;

  /// No description provided for @peopleFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read People & Projects.'**
  String get peopleFailed;

  /// No description provided for @peopleYouPromised.
  ///
  /// In en, this message translates to:
  /// **'You promised'**
  String get peopleYouPromised;

  /// No description provided for @peopleTheyPromised.
  ///
  /// In en, this message translates to:
  /// **'They promised'**
  String get peopleTheyPromised;

  /// No description provided for @peopleSharedNote.
  ///
  /// In en, this message translates to:
  /// **'shared note'**
  String get peopleSharedNote;

  /// No description provided for @peopleSettingsKeepIn.
  ///
  /// In en, this message translates to:
  /// **'Keep pages in'**
  String get peopleSettingsKeepIn;

  /// No description provided for @peopleSettingsKeepInDefault.
  ///
  /// In en, this message translates to:
  /// **'People & Projects'**
  String get peopleSettingsKeepInDefault;

  /// No description provided for @peopleSettingsKeepInHelp.
  ///
  /// In en, this message translates to:
  /// **'The notebook new person and project pages go in. The default is made when the first page is.'**
  String get peopleSettingsKeepInHelp;

  /// No description provided for @notebookHomeChooseHome.
  ///
  /// In en, this message translates to:
  /// **'Choose Home note…'**
  String get notebookHomeChooseHome;

  /// No description provided for @notebookHomeNewHome.
  ///
  /// In en, this message translates to:
  /// **'New Home note'**
  String get notebookHomeNewHome;

  /// No description provided for @notebookHomeCustomise.
  ///
  /// In en, this message translates to:
  /// **'Customise home…'**
  String get notebookHomeCustomise;

  /// No description provided for @notebookHomeCopyInto.
  ///
  /// In en, this message translates to:
  /// **'Copy into Home note'**
  String get notebookHomeCopyInto;

  /// No description provided for @notebookHomeCopiedInto.
  ///
  /// In en, this message translates to:
  /// **'Copied into the Home note'**
  String get notebookHomeCopiedInto;

  /// No description provided for @notebookHomeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get notebookHomeEdit;

  /// No description provided for @notebookHomeChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Home note'**
  String get notebookHomeChooseTitle;

  /// No description provided for @notebookHomeChooseNone.
  ///
  /// In en, this message translates to:
  /// **'This notebook has no notes to choose from yet.'**
  String get notebookHomeChooseNone;

  /// No description provided for @notebookHomeCustomiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Customise home'**
  String get notebookHomeCustomiseTitle;

  /// No description provided for @notebookHomeResetLayout.
  ///
  /// In en, this message translates to:
  /// **'Reset layout'**
  String get notebookHomeResetLayout;

  /// No description provided for @notebookHomeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notebookHomeDone;

  /// No description provided for @notebookHomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this homepage.'**
  String get notebookHomeFailed;

  /// Spoken label of the map on a notebook homepage.
  ///
  /// In en, this message translates to:
  /// **'Map of the notes in {name}'**
  String notebookHomeMapLabel(String name);

  /// No description provided for @notebookHomeSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notebook homepages'**
  String get notebookHomeSettingsTitle;

  /// No description provided for @notebookHomeSettingsShow.
  ///
  /// In en, this message translates to:
  /// **'Show notebook homepages'**
  String get notebookHomeSettingsShow;

  /// No description provided for @notebookHomeSettingsShowHelp.
  ///
  /// In en, this message translates to:
  /// **'A card above a notebook\'s notes opens its homepage. Off hides the card and the page.'**
  String get notebookHomeSettingsShowHelp;

  /// No description provided for @notebookHomeSettingsAi.
  ///
  /// In en, this message translates to:
  /// **'Write notebook summaries with AI'**
  String get notebookHomeSettingsAi;

  /// No description provided for @notebookHomeSettingsAiHelp.
  ///
  /// In en, this message translates to:
  /// **'Off keeps the computed sections only. How often they refresh is the setting under Write summaries with AI, above.'**
  String get notebookHomeSettingsAiHelp;

  /// The title of the Record screen.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordingTitle;

  /// The button that starts a recording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get recordingStart;

  /// Stops a recording and keeps it.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get recordingStop;

  /// Pauses the recording in progress.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recordingPause;

  /// Continues a paused recording.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recordingResume;

  /// Deletes a recording.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recordingDiscard;

  /// Closes the discard question without deleting.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recordingCancel;

  /// Leaves the Record screen.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get recordingBack;

  /// Shown on the bar while a stopped recording is attached to its note.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get recordingSaving;

  /// What a screen reader calls the recording bar clock.
  ///
  /// In en, this message translates to:
  /// **'Time recorded'**
  String get recordingClockLabel;

  /// The question before a recording is deleted.
  ///
  /// In en, this message translates to:
  /// **'Discard this recording?'**
  String get recordingDiscardTitle;

  /// Why discarding a recording asks first.
  ///
  /// In en, this message translates to:
  /// **'The audio recorded so far is deleted and can\'t be brought back.'**
  String get recordingDiscardBody;

  /// Finishes a recording that a crash left and attaches it to a note.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get recordingRecover;

  /// Where the recording goes: a new note.
  ///
  /// In en, this message translates to:
  /// **'Into a new note'**
  String get recordingIntoNewNote;

  /// Where the recording goes: the open note.
  ///
  /// In en, this message translates to:
  /// **'Into this note'**
  String get recordingIntoThisNote;

  /// The reminder under the Record button.
  ///
  /// In en, this message translates to:
  /// **'Tell everyone nearby you are recording. The rules differ by place. The audio stays on this device until you sync.'**
  String get recordingReminder;

  /// Shown when a second recording is started.
  ///
  /// In en, this message translates to:
  /// **'A recording is already running. Stop it before starting another.'**
  String get recordingProblemBusy;

  /// Shown when the microphone is denied, missing or taken.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn\'t use the microphone. Allow it in Settings, then try again.'**
  String get recordingProblemCannotStart;

  /// Shown when recording into a locked note.
  ///
  /// In en, this message translates to:
  /// **'That note is locked. Unlock it first, then record into it.'**
  String get recordingProblemLocked;

  /// Shown when the note to record into no longer exists.
  ///
  /// In en, this message translates to:
  /// **'That note is gone.'**
  String get recordingProblemNoteGone;

  /// Shown when attaching a recording to its note failed.
  ///
  /// In en, this message translates to:
  /// **'The recording couldn\'t be saved. Kanso keeps the audio and offers to recover it.'**
  String get recordingProblemSaveFailed;

  /// The note menu row that starts a recording into the open note.
  ///
  /// In en, this message translates to:
  /// **'Record into this note'**
  String get recordingMenuRecordHere;

  /// The library row that opens the Record screen.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get libraryRecord;

  /// A section of settings: sending feedback and seeing what became of it.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackSection;

  /// The settings row that opens the page to send feedback, and that page's title.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSend;

  /// The settings row that opens the list of feedback reports, and that page's title.
  ///
  /// In en, this message translates to:
  /// **'My feedback'**
  String get feedbackMine;

  /// The value of the My feedback row when a report was fixed in a release.
  ///
  /// In en, this message translates to:
  /// **'Fixed in {release}'**
  String feedbackFixedIn(String release);

  /// The footer under the Feedback section of settings.
  ///
  /// In en, this message translates to:
  /// **'Your words and screenshot stay private with Kanso. No notes are ever sent.'**
  String get feedbackSectionFooter;

  /// The accessibility label of the control that picks a kind of feedback.
  ///
  /// In en, this message translates to:
  /// **'What kind of feedback'**
  String get feedbackKindLabel;

  /// The kind of feedback for a problem.
  ///
  /// In en, this message translates to:
  /// **'Something’s wrong'**
  String get feedbackKindBug;

  /// The kind of feedback for a suggestion.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackKindIdea;

  /// The kind of feedback for a question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get feedbackKindQuestion;

  /// The hint in the feedback text box for a problem or a question.
  ///
  /// In en, this message translates to:
  /// **'What happened, and what did you expect?'**
  String get feedbackHintProblem;

  /// The hint in the feedback text box for an idea.
  ///
  /// In en, this message translates to:
  /// **'What would you like Kanso to do?'**
  String get feedbackHintIdea;

  /// The character counter under the feedback text box.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String feedbackCounter(int count, int max);

  /// The button that opens the photo picker for a screenshot.
  ///
  /// In en, this message translates to:
  /// **'Add screenshot'**
  String get feedbackAddScreenshot;

  /// The button that removes the chosen screenshot.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get feedbackRemoveScreenshot;

  /// The warning under the screenshot button.
  ///
  /// In en, this message translates to:
  /// **'Screenshots can show your notes. Check before sending.'**
  String get feedbackScreenshotWarning;

  /// The row that names the screenshot chosen.
  ///
  /// In en, this message translates to:
  /// **'Screenshot: {name}'**
  String feedbackScreenshotAttached(String name);

  /// The switch for sending the version, system and recent errors with a report.
  ///
  /// In en, this message translates to:
  /// **'Include app info'**
  String get feedbackIncludeAppInfo;

  /// The detail under the app info switch.
  ///
  /// In en, this message translates to:
  /// **'Version, system and recent errors. Never your notes.'**
  String get feedbackIncludeAppInfoDetail;

  /// The button that shows the exact text a report sends.
  ///
  /// In en, this message translates to:
  /// **'Show what’s sent'**
  String get feedbackShowSent;

  /// The button that hides the exact text a report sends.
  ///
  /// In en, this message translates to:
  /// **'Hide what’s sent'**
  String get feedbackHideSent;

  /// Shown where the exact text of a report goes, while the report is too short to send.
  ///
  /// In en, this message translates to:
  /// **'The report appears here once it has at least 10 characters.'**
  String get feedbackSentEmpty;

  /// The switch for being credited when a report is fixed.
  ///
  /// In en, this message translates to:
  /// **'Credit me if this is fixed'**
  String get feedbackCredit;

  /// The detail under the credit switch.
  ///
  /// In en, this message translates to:
  /// **'You choose how: by name, or by GitHub username.'**
  String get feedbackCreditDetail;

  /// The accessibility label of the choice between crediting a name and a GitHub username.
  ///
  /// In en, this message translates to:
  /// **'How to credit you'**
  String get feedbackCreditKindLabel;

  /// The choice to be credited by a plain name.
  ///
  /// In en, this message translates to:
  /// **'My name'**
  String get feedbackCreditKindName;

  /// The choice to be credited by a GitHub username, picked from a search.
  ///
  /// In en, this message translates to:
  /// **'GitHub username'**
  String get feedbackCreditKindGithub;

  /// The hint in the field for the name to credit.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get feedbackCreditName;

  /// The detail under the name field.
  ///
  /// In en, this message translates to:
  /// **'Your name goes in the issue and the release notes. Never a link to you.'**
  String get feedbackCreditNameDetail;

  /// The detail under the GitHub username picker.
  ///
  /// In en, this message translates to:
  /// **'The public issue will mention you by username, so GitHub notifies you and links to your profile.'**
  String get feedbackCreditGithubDetail;

  /// The hint in the field that searches GitHub users to credit.
  ///
  /// In en, this message translates to:
  /// **'Search GitHub users'**
  String get feedbackGithubSearchHint;

  /// Shown while GitHub users are being searched.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get feedbackGithubSearching;

  /// Shown when the search finds no GitHub user.
  ///
  /// In en, this message translates to:
  /// **'No GitHub users found.'**
  String get feedbackGithubNoneFound;

  /// Shown when the GitHub user search could not be made.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search GitHub just now. Try again, or credit your name instead.'**
  String get feedbackGithubUnavailable;

  /// The button that takes back the chosen GitHub user, to search again.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get feedbackGithubChange;

  /// The accessibility label of a GitHub user in the results.
  ///
  /// In en, this message translates to:
  /// **'GitHub user {login}'**
  String feedbackGithubUserSemantics(String login);

  /// Why a GitHub credit can not be sent: nobody was picked.
  ///
  /// In en, this message translates to:
  /// **'Pick your GitHub username from the list.'**
  String get feedbackErrorGithubUser;

  /// The line under the feedback form that says what happens to a report.
  ///
  /// In en, this message translates to:
  /// **'Your words and screenshot stay private with Kanso. A short summary may become a public GitHub issue. No notes are ever sent.'**
  String get feedbackFooter;

  /// The button that sends a report.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSendButton;

  /// The label of the send button while a report is being sent.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// Said when a report reached the server.
  ///
  /// In en, this message translates to:
  /// **'Thanks — feedback sent.'**
  String get feedbackSentToast;

  /// Said when a report is saved on the phone to be sent later.
  ///
  /// In en, this message translates to:
  /// **'Saved — it will send when you’re back online.'**
  String get feedbackQueuedToast;

  /// Said when the server is not taking reports right now.
  ///
  /// In en, this message translates to:
  /// **'Feedback is paused for now. Your report is saved and will send later.'**
  String get feedbackPausedToast;

  /// Said when too many reports were sent today.
  ///
  /// In en, this message translates to:
  /// **'You’ve sent a lot of feedback today. Try again tomorrow.'**
  String get feedbackRateLimitedToast;

  /// Why a report is too short to send.
  ///
  /// In en, this message translates to:
  /// **'Say a little more (at least 10 characters).'**
  String get feedbackErrorTooShort;

  /// Why a report is too long to send.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 4,000 characters.'**
  String get feedbackErrorTooLong;

  /// Why a report holds a character that can not be sent.
  ///
  /// In en, this message translates to:
  /// **'Take out the control characters and try again.'**
  String get feedbackErrorCharacter;

  /// Why the credit name can not be used.
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 39 letters, numbers, spaces, dots, dashes or underscores for your name.'**
  String get feedbackErrorCredit;

  /// Why a screenshot can not be attached.
  ///
  /// In en, this message translates to:
  /// **'That image is over 5 MB. Choose a smaller one.'**
  String get feedbackErrorScreenshot;

  /// Said when a report could not be built.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t build this report. Turn off app info and try again.'**
  String get feedbackErrorOther;

  /// Said when the server refused a part of a report. The field is a name such as text.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t send this report ({field}). Edit it and try again.'**
  String feedbackErrorRejected(String field);

  /// Said when the server refused a report and named no part of it.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t send this report. Edit it and try again.'**
  String get feedbackErrorRejectedPlain;

  /// The line at the top of the My feedback page.
  ///
  /// In en, this message translates to:
  /// **'The feedback you sent and where each report stands. Pull down to check.'**
  String get feedbackMineIntro;

  /// The accessibility label while the reports are read.
  ///
  /// In en, this message translates to:
  /// **'Reading your feedback'**
  String get feedbackMineLoading;

  /// Said when the list of reports could not be read.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t read your feedback.'**
  String get feedbackMineFailed;

  /// The title of the empty My feedback page.
  ///
  /// In en, this message translates to:
  /// **'No feedback yet'**
  String get feedbackMineEmptyTitle;

  /// The message of the empty My feedback page.
  ///
  /// In en, this message translates to:
  /// **'Reports you send from Settings › Send feedback show up here.'**
  String get feedbackMineEmptyMessage;

  /// A report is saved on the phone and has not been sent.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get feedbackChipWaiting;

  /// A report reached the server.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get feedbackChipReceived;

  /// A report was made into a GitHub issue.
  ///
  /// In en, this message translates to:
  /// **'Filed as #{number}'**
  String feedbackChipFiled(int number);

  /// A fix for a report is being built.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get feedbackChipBuilding;

  /// A fix for a report was proposed.
  ///
  /// In en, this message translates to:
  /// **'Fix proposed'**
  String get feedbackChipFixProposed;

  /// A fix for a report was accepted and will ship in the next release.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get feedbackChipMerged;

  /// A fix for a report shipped in a release.
  ///
  /// In en, this message translates to:
  /// **'Released in {release}'**
  String feedbackChipReleased(String release);

  /// A report was not made into an issue.
  ///
  /// In en, this message translates to:
  /// **'Not filed'**
  String get feedbackChipNotFiled;

  /// A report matched an issue that was already open.
  ///
  /// In en, this message translates to:
  /// **'Same as #{number}'**
  String feedbackChipSame(int number);

  /// A report was closed without a fix.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get feedbackChipClosed;

  /// A report is being deleted and the server has not confirmed yet.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get feedbackChipDeleting;

  /// The detail of a report that was not made into an issue.
  ///
  /// In en, this message translates to:
  /// **'Not filed — it didn’t look like a bug or an idea. Still kept privately for the owner to read.'**
  String get feedbackDetailNotFiled;

  /// The detail of a report that matched an issue already open.
  ///
  /// In en, this message translates to:
  /// **'Your report was added to issue #{number}.'**
  String feedbackDetailSame(int number);

  /// The button that opens a report's issue on GitHub.
  ///
  /// In en, this message translates to:
  /// **'Open on GitHub'**
  String get feedbackOpenOnGithub;

  /// The button that deletes a report.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get feedbackDelete;

  /// The title of the question before a report is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this report?'**
  String get feedbackDeleteTitle;

  /// What deleting a report does.
  ///
  /// In en, this message translates to:
  /// **'Kanso removes your text, screenshot and app info from its server. A GitHub issue made from it stays, but holds no words of yours.'**
  String get feedbackDeleteMessage;

  /// The heading of the steps a report goes through.
  ///
  /// In en, this message translates to:
  /// **'Where it stands'**
  String get feedbackTimeline;

  /// A step a report goes through: made into an issue.
  ///
  /// In en, this message translates to:
  /// **'Filed'**
  String get feedbackStepFiled;

  /// The library row and list for canvases.
  ///
  /// In en, this message translates to:
  /// **'Canvases'**
  String get libraryCanvases;

  /// No description provided for @emptyCanvasesTitle.
  ///
  /// In en, this message translates to:
  /// **'No canvases yet'**
  String get emptyCanvasesTitle;

  /// No description provided for @emptyCanvasesMessage.
  ///
  /// In en, this message translates to:
  /// **'Draw, write and pin notes on an endless page. Tap New to start one.'**
  String get emptyCanvasesMessage;

  /// No description provided for @canvasNew.
  ///
  /// In en, this message translates to:
  /// **'New canvas'**
  String get canvasNew;

  /// No description provided for @canvasUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled canvas'**
  String get canvasUntitled;

  /// No description provided for @canvasToolPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get canvasToolPen;

  /// No description provided for @canvasToolPencil.
  ///
  /// In en, this message translates to:
  /// **'Pencil'**
  String get canvasToolPencil;

  /// No description provided for @canvasToolMarker.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get canvasToolMarker;

  /// No description provided for @canvasToolHighlighter.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get canvasToolHighlighter;

  /// No description provided for @canvasToolEraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get canvasToolEraser;

  /// No description provided for @canvasToolPartialEraser.
  ///
  /// In en, this message translates to:
  /// **'Partial eraser'**
  String get canvasToolPartialEraser;

  /// No description provided for @canvasToolLasso.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get canvasToolLasso;

  /// No description provided for @canvasToolText.
  ///
  /// In en, this message translates to:
  /// **'Text card'**
  String get canvasToolText;

  /// No description provided for @canvasToolArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get canvasToolArrow;

  /// No description provided for @canvasToolHand.
  ///
  /// In en, this message translates to:
  /// **'Move canvas'**
  String get canvasToolHand;

  /// No description provided for @canvasUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get canvasUndo;

  /// No description provided for @canvasRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get canvasRedo;

  /// No description provided for @canvasFit.
  ///
  /// In en, this message translates to:
  /// **'Fit to content'**
  String get canvasFit;

  /// No description provided for @canvasColor.
  ///
  /// In en, this message translates to:
  /// **'Ink color'**
  String get canvasColor;

  /// No description provided for @canvasWidth.
  ///
  /// In en, this message translates to:
  /// **'Pen width'**
  String get canvasWidth;

  /// A switch: whether a finger draws or only pans the canvas.
  ///
  /// In en, this message translates to:
  /// **'Finger draws'**
  String get canvasFingerDraws;

  /// No description provided for @canvasFingerDrawsHelp.
  ///
  /// In en, this message translates to:
  /// **'Off, a finger only moves and zooms the canvas. It turns off by itself when a pen is used.'**
  String get canvasFingerDrawsHelp;

  /// No description provided for @canvasMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get canvasMore;

  /// The accessibility label of the drawing area.
  ///
  /// In en, this message translates to:
  /// **'Canvas'**
  String get canvasSurface;

  /// No description provided for @canvasBudgetWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'This canvas is getting large'**
  String get canvasBudgetWarnTitle;

  /// No description provided for @canvasBudgetWarnMessage.
  ///
  /// In en, this message translates to:
  /// **'Select some ink and move it to a new canvas before this one is full.'**
  String get canvasBudgetWarnMessage;

  /// No description provided for @canvasBudgetFullTitle.
  ///
  /// In en, this message translates to:
  /// **'This canvas is full'**
  String get canvasBudgetFullTitle;

  /// No description provided for @canvasBudgetFullMessage.
  ///
  /// In en, this message translates to:
  /// **'New ink is refused until you move some to a new canvas.'**
  String get canvasBudgetFullMessage;

  /// No description provided for @canvasMoveToNew.
  ///
  /// In en, this message translates to:
  /// **'Move to a new canvas'**
  String get canvasMoveToNew;

  /// No description provided for @canvasMovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Moved ink'**
  String get canvasMovedTitle;

  /// No description provided for @canvasSelectionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete selection'**
  String get canvasSelectionDelete;

  /// No description provided for @canvasSelectionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get canvasSelectionClear;

  /// No description provided for @canvasCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Text card'**
  String get canvasCardTitle;

  /// No description provided for @canvasCardHint.
  ///
  /// In en, this message translates to:
  /// **'Write on the card'**
  String get canvasCardHint;

  /// No description provided for @canvasCardSave.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get canvasCardSave;

  /// No description provided for @canvasCardDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete card'**
  String get canvasCardDelete;

  /// No description provided for @canvasCardOpenNote.
  ///
  /// In en, this message translates to:
  /// **'Open note'**
  String get canvasCardOpenNote;

  /// No description provided for @canvasCardMissing.
  ///
  /// In en, this message translates to:
  /// **'This note is gone.'**
  String get canvasCardMissing;

  /// No description provided for @canvasNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Your drawing is kept here and will be saved again.'**
  String get canvasNotSaved;

  /// No description provided for @canvasFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this canvas.'**
  String get canvasFailed;

  /// No description provided for @canvasLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This canvas is locked'**
  String get canvasLockedTitle;

  /// No description provided for @canvasLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unlock it from the notes list to draw on it.'**
  String get canvasLockedMessage;

  /// No description provided for @canvasExportSvg.
  ///
  /// In en, this message translates to:
  /// **'Export as image'**
  String get canvasExportSvg;

  /// No description provided for @canvasExportExcalidraw.
  ///
  /// In en, this message translates to:
  /// **'Export to Excalidraw'**
  String get canvasExportExcalidraw;

  /// No description provided for @canvasExported.
  ///
  /// In en, this message translates to:
  /// **'Copied to the clipboard.'**
  String get canvasExported;

  /// No description provided for @canvasExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export this canvas.'**
  String get canvasExportFailed;

  /// No description provided for @canvasBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get canvasBack;

  /// The strip under a shared canvas's bar: the canvas is shared with others.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get canvasSharedLabel;

  /// The strip under a shared canvas's bar, and the bar that takes the toolbar's place, when the person may look at the canvas but not draw on it.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get canvasViewOnlyLabel;

  /// No description provided for @canvasViewOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'You can look around and zoom, but you can\'t draw on this canvas.'**
  String get canvasViewOnlyMessage;

  /// On a shared canvas: how many other people have a pointer on it now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other here} other{{count} others here}}'**
  String canvasOthersHere(int count);

  /// The screen reader's name for another person's pointer on a shared canvas.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s pointer'**
  String canvasPointerLabel(String name);

  /// No description provided for @canvasShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share this canvas'**
  String get canvasShareAction;

  /// The title of Kanso's home page.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// The Today view of Overview, and the heading of its agenda.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get overviewToday;

  /// The This week view of Overview.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get overviewThisWeek;

  /// The title of a past or future week on Overview.
  ///
  /// In en, this message translates to:
  /// **'That week'**
  String get overviewThatWeek;

  /// The button that leaves Overview for the notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get overviewNotes;

  /// The button that has the model write a paragraph over Overview.
  ///
  /// In en, this message translates to:
  /// **'Summarise'**
  String get overviewSummarise;

  /// Overview's menu button.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get overviewMenu;

  /// The menu item that opens today's Journal note.
  ///
  /// In en, this message translates to:
  /// **'Open today\'s note'**
  String get overviewOpenTodayNote;

  /// Keeps the week on Overview as a note in the Journal.
  ///
  /// In en, this message translates to:
  /// **'Save week as note'**
  String get overviewSaveWeek;

  /// The menu item that opens Overview's settings.
  ///
  /// In en, this message translates to:
  /// **'Overview settings'**
  String get overviewSettings;

  /// Closes a sheet of Overview.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get overviewCancel;

  /// The title of the sheet that picks a day to bring a note back.
  ///
  /// In en, this message translates to:
  /// **'Revisit in…'**
  String get overviewRevisitTitle;

  /// The action that brings a note back on Overview on a later day.
  ///
  /// In en, this message translates to:
  /// **'Revisit in…'**
  String get overviewRevisit;

  /// Said after a revisit date is set.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see this again on {day}.'**
  String overviewRevisitSet(String day);

  /// The spoken label of the box of an agenda task.
  ///
  /// In en, this message translates to:
  /// **'Tick off {title}'**
  String overviewTick(String title);

  /// The spoken action that ticks an agenda task.
  ///
  /// In en, this message translates to:
  /// **'Tick off'**
  String get overviewTickOff;

  /// The spoken action that opens the note of a row.
  ///
  /// In en, this message translates to:
  /// **'Open note'**
  String get overviewOpenNote;

  /// The link from a calendar event to its note.
  ///
  /// In en, this message translates to:
  /// **'Meeting note'**
  String get overviewMeetingNote;

  /// The note linked to every instance of a recurring event.
  ///
  /// In en, this message translates to:
  /// **'Series note'**
  String get overviewSeriesNote;

  /// Links to the note from the previous instance of a recurring event.
  ///
  /// In en, this message translates to:
  /// **'Last time: {day}'**
  String overviewLastTime(String day);

  /// Creates a note linked to this calendar event.
  ///
  /// In en, this message translates to:
  /// **'New meeting note'**
  String get overviewNewMeetingNote;

  /// Shown when the meeting note could not be created.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the meeting note.'**
  String get overviewMeetingNoteError;

  /// No description provided for @overviewEventDetails.
  ///
  /// In en, this message translates to:
  /// **'Event details'**
  String get overviewEventDetails;

  /// No description provided for @overviewOpenInCalendar.
  ///
  /// In en, this message translates to:
  /// **'Open in Calendar'**
  String get overviewOpenInCalendar;

  /// No description provided for @overviewLinkToNote.
  ///
  /// In en, this message translates to:
  /// **'Link to a note…'**
  String get overviewLinkToNote;

  /// No description provided for @overviewCopyMeetingLink.
  ///
  /// In en, this message translates to:
  /// **'Copy meeting link'**
  String get overviewCopyMeetingLink;

  /// No description provided for @overviewHideCalendar.
  ///
  /// In en, this message translates to:
  /// **'Hide this calendar'**
  String get overviewHideCalendar;

  /// No description provided for @overviewChooseNote.
  ///
  /// In en, this message translates to:
  /// **'Choose a note'**
  String get overviewChooseNote;

  /// Hides a note from Pick up until it is written in again.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get overviewNotNow;

  /// Marks a waiting item done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get overviewDone;

  /// Asks again about a waiting item in three days.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get overviewNotYet;

  /// How long a person has been quiet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day quiet} other{{count} days quiet}}'**
  String overviewQuietDays(int count);

  /// The action on a row of agent changes waiting for review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get overviewReview;

  /// How many captures wait in the Inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox {count}'**
  String overviewInbox(int count);

  /// How many promises are open.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing you said you\'d do} other{{count} things you said you\'d do}}'**
  String overviewPromisesCount(int count);

  /// How many waiting items were folded into one line.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String overviewWaitingCount(int count);

  /// How many flashcards are due.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flashcard} other{{count} flashcards}}'**
  String overviewFlashcards(int count);

  /// The label over the note from the past, with why it is shown.
  ///
  /// In en, this message translates to:
  /// **'A note from the past · {why}'**
  String overviewFromThePast(String why);

  /// Opens the note from the past.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get overviewOpen;

  /// Hides the note from the past.
  ///
  /// In en, this message translates to:
  /// **'Not useful'**
  String get overviewNotUseful;

  /// Shows the rest of the model's paragraph.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get overviewMore;

  /// The footnote under the model's paragraph.
  ///
  /// In en, this message translates to:
  /// **'Written by your model at {time}'**
  String overviewWrittenBy(String time);

  /// Has the model write its paragraph again.
  ///
  /// In en, this message translates to:
  /// **'Rewrite'**
  String get overviewRewrite;

  /// Hides the model's paragraph.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get overviewHide;

  /// The notice after a task is ticked from Overview.
  ///
  /// In en, this message translates to:
  /// **'Done: {title}'**
  String overviewTicked(String title);

  /// What Overview is for, shown while the library is empty.
  ///
  /// In en, this message translates to:
  /// **'This is your Overview. As you write, it gathers today\'s meetings and tasks, the notes you\'re in the middle of, and the people you\'re waiting on.'**
  String get overviewNewLede;

  /// Opens today's note from an empty Overview.
  ///
  /// In en, this message translates to:
  /// **'Write today\'s note'**
  String get overviewWriteToday;

  /// The line under a full agenda.
  ///
  /// In en, this message translates to:
  /// **'{count} more today · All {total} in Tasks'**
  String overviewAgendaMore(int count, int total);

  /// The folded line of events that are over.
  ///
  /// In en, this message translates to:
  /// **'Earlier today ({count})'**
  String overviewEarlier(int count);

  /// The heading of the short lines at the foot of Overview.
  ///
  /// In en, this message translates to:
  /// **'Also'**
  String get overviewAlso;

  /// The heading of the notes the person was writing in.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get overviewPickUp;

  /// The heading of the people the person is waiting on.
  ///
  /// In en, this message translates to:
  /// **'Waiting on others'**
  String get overviewWaiting;

  /// The heading of changes by agents and by people in shared notes.
  ///
  /// In en, this message translates to:
  /// **'Agent and shared activity'**
  String get overviewActivity;

  /// How many rows a list holds past what shows.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String overviewMoreRows(int count);

  /// Opens Triage from the Inbox line.
  ///
  /// In en, this message translates to:
  /// **'Triage'**
  String get overviewTriage;

  /// Opens every open loop from the Promises line.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get overviewSeeAll;

  /// Steps the week on Overview back.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get overviewPreviousWeek;

  /// Steps the week on Overview forward.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get overviewNextWeek;

  /// The heading of the notebooks the week went into.
  ///
  /// In en, this message translates to:
  /// **'Active projects'**
  String get overviewProjects;

  /// How many notes of a project changed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note changed} other{{count} notes changed}}'**
  String overviewNotesChanged(int count);

  /// The last note changed in a project.
  ///
  /// In en, this message translates to:
  /// **'last: “{title}”'**
  String overviewLast(String title);

  /// A project's next task.
  ///
  /// In en, this message translates to:
  /// **'Next: {task}'**
  String overviewNext(String task);

  /// The heading of what was finished this week.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get overviewFinished;

  /// The heading of tasks still open this week.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get overviewStillOpen;

  /// Opens the Tasks place.
  ///
  /// In en, this message translates to:
  /// **'All {count} open tasks'**
  String overviewAllOpenTasks(int count);

  /// The heading of what is coming in the days ahead.
  ///
  /// In en, this message translates to:
  /// **'Ahead'**
  String get overviewAhead;

  /// Said when this week is already saved as a note.
  ///
  /// In en, this message translates to:
  /// **'Saved as “{title}”'**
  String overviewSavedAs(String title);

  /// The setting that makes Kanso open to Overview rather than the last note.
  ///
  /// In en, this message translates to:
  /// **'Open to Overview'**
  String get settingsOverviewOpens;

  /// The setting for how long a person must be quiet to be listed.
  ///
  /// In en, this message translates to:
  /// **'Waiting on others after'**
  String get settingsOverviewQuiet;

  /// A number of days.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String settingsOverviewDays(int count);

  /// Lowers the quiet days by one.
  ///
  /// In en, this message translates to:
  /// **'One day fewer'**
  String get settingsOverviewFewer;

  /// Raises the quiet days by one.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get settingsOverviewMore;

  /// The card over a recording in a note: its screen-reader name.
  ///
  /// In en, this message translates to:
  /// **'Recording player'**
  String get playerCardLabel;

  /// Starts playing a recording.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// Pauses a recording that is playing.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// What a screen reader calls the scrubber.
  ///
  /// In en, this message translates to:
  /// **'Position in the recording'**
  String get playerPosition;

  /// The scrubber's value for a screen reader: how far along the recording is.
  ///
  /// In en, this message translates to:
  /// **'{elapsed} of {total}'**
  String playerPositionValue(String elapsed, String total);

  /// Skips back in a recording.
  ///
  /// In en, this message translates to:
  /// **'Back 5 seconds'**
  String get playerBack;

  /// Skips ahead in a recording.
  ///
  /// In en, this message translates to:
  /// **'Forward 5 seconds'**
  String get playerForward;

  /// The button that cycles a recording's speed: 0.75x, 1x, 1.25x, 1.5x, 2x.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playerSpeed;

  /// The recording player's volume slider.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get playerVolume;

  /// Turns the recording's sound off.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get playerMute;

  /// Turns the recording's sound back on.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get playerUnmute;

  /// Shown where a recording's player would be when its audio hasn't arrived by sync.
  ///
  /// In en, this message translates to:
  /// **'Audio not on this device yet'**
  String get playerNotHere;

  /// Fetches the audio that hasn't arrived yet.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get playerSyncNow;

  /// Shown where the player would be when the audio is gone.
  ///
  /// In en, this message translates to:
  /// **'This recording\'s audio is missing'**
  String get playerMissing;

  /// Shown where the player would be when the speaker or the file failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the recording'**
  String get playerFailed;

  /// Opens a recording that failed to play once more.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get playerTryAgain;

  /// The label of the editor key that puts a drawing box in the note.
  ///
  /// In en, this message translates to:
  /// **'Insert sketch'**
  String get sketchInsertKey;

  /// The title of the sheet that asks how big the drawing box is.
  ///
  /// In en, this message translates to:
  /// **'Insert sketch'**
  String get sketchSizeTitle;

  /// A drawing box size.
  ///
  /// In en, this message translates to:
  /// **'Small, 320 by 240'**
  String get sketchSizeSmall;

  /// A drawing box size.
  ///
  /// In en, this message translates to:
  /// **'Medium, 480 by 320'**
  String get sketchSizeMedium;

  /// A drawing box size.
  ///
  /// In en, this message translates to:
  /// **'Large, 640 by 480'**
  String get sketchSizeLarge;

  /// What a screen reader calls a drawing box in a note.
  ///
  /// In en, this message translates to:
  /// **'Sketch'**
  String get sketchLabel;

  /// Turns a sketch in a note into a canvas note.
  ///
  /// In en, this message translates to:
  /// **'Open as canvas'**
  String get sketchOpenAsCanvas;

  /// Makes a private canvas from a sketch in a shared note.
  ///
  /// In en, this message translates to:
  /// **'Copy as canvas'**
  String get sketchCopyAsCanvas;

  /// Shown under a sketch in a shared note, where it can't be drawn on.
  ///
  /// In en, this message translates to:
  /// **'Shared note: copy it to a canvas to draw together.'**
  String get sketchShared;

  /// Shown when a sketch is at its size limit and refuses new ink.
  ///
  /// In en, this message translates to:
  /// **'This sketch is full. Open it as a canvas to keep drawing.'**
  String get sketchFull;

  /// Lets a finger draw on a sketch instead of scrolling the note.
  ///
  /// In en, this message translates to:
  /// **'Draw with a finger'**
  String get sketchFingerDraws;

  /// Shown when a sketch could not be opened for drawing.
  ///
  /// In en, this message translates to:
  /// **'This sketch can\'t be drawn on.'**
  String get sketchFailed;

  /// Shown after a sketch became a canvas note.
  ///
  /// In en, this message translates to:
  /// **'Opened as a canvas'**
  String get sketchCanvasMade;

  /// Shown after a shared note's sketch was copied to a canvas.
  ///
  /// In en, this message translates to:
  /// **'Copied to a new canvas'**
  String get sketchCanvasCopied;

  /// The title of the canvas made from a sketch: the note's title and the word sketch.
  ///
  /// In en, this message translates to:
  /// **'{title} sketch'**
  String sketchTitle(String title);

  /// Stands for the title of a note that has none, in the title of a canvas made from its sketch.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get sketchUntitledNote;

  /// Shown when a note's sketches together are at their limit and no more can be added.
  ///
  /// In en, this message translates to:
  /// **'This note\'s sketches are full. Open one as a canvas.'**
  String get sketchNoteFull;

  /// Shown under a sketch past three quarters of its size limit.
  ///
  /// In en, this message translates to:
  /// **'This sketch is nearly full. Open it as a canvas to keep drawing without a limit.'**
  String get sketchNearlyFull;

  /// Shown when Insert sketch is used in a shared note.
  ///
  /// In en, this message translates to:
  /// **'Sketches can\'t be added to a shared note. Add one to a private note, or draw on a canvas.'**
  String get sketchSharedInsert;

  /// The small heading on the card that says an update changed something the person may need to fix.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get noticeNeedsAttention;

  /// Opens the steps that fix what an update changed.
  ///
  /// In en, this message translates to:
  /// **'How to fix'**
  String get noticeHowToFix;

  /// Hides an update notice on this phone for good.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get noticeDismiss;

  /// Hides an update notice because the person fixed what it said.
  ///
  /// In en, this message translates to:
  /// **'Mark as fixed'**
  String get noticeMarkFixed;

  /// The title of the sheet that shows an update notice's steps.
  ///
  /// In en, this message translates to:
  /// **'Update notice'**
  String get noticeSheetTitle;

  /// Closes the sheet of an update notice's steps.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get noticeSheetDone;

  /// On the update notice card when more than one notice is waiting: this card is the first of {total}.
  ///
  /// In en, this message translates to:
  /// **'1 of {total}'**
  String noticeCount(int total);

  /// The update notice's button that opens the page of Settings its steps name.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get noticeOpenSettings;

  /// The update notice's button that opens a page about the change in the browser.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get noticeLearnMore;

  /// What a screen reader says for one numbered step of an update notice.
  ///
  /// In en, this message translates to:
  /// **'Step {number}: {step}'**
  String noticeStep(int number, String step);

  /// The lock dialog's line about the pictures and files that are sealed with a note or notebook.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its picture or file ({size}) is} other{Its pictures and files ({size}) are}} sealed too.'**
  String lockFilesSealed(int count, String size);

  /// The lock dialog's line saying that a file shown by a note that stays unlocked is copied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attachment is} other{{count} attachments are}} also used by other notes: the locked note keeps its own sealed {count, plural, =1{copy} other{copies}}, and the other notes keep theirs.'**
  String lockFilesShared(int count);

  /// The title of the progress sheet while a note locks.
  ///
  /// In en, this message translates to:
  /// **'Locking note'**
  String get lockProgressTitleNote;

  /// The title of the progress sheet while a notebook locks.
  ///
  /// In en, this message translates to:
  /// **'Locking notebook'**
  String get lockProgressTitleNotebook;

  /// The title of the progress sheet while a lock is taken off.
  ///
  /// In en, this message translates to:
  /// **'Removing lock'**
  String get lockProgressTitleRemove;

  /// The progress sheet's line: how many files and how much it seals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sealing 1 attachment, {size}} other{Sealing {count} attachments, {size}}}'**
  String lockProgressLine(int count, String size);

  /// The progress sheet's line while a lock is taken off.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Unsealing 1 attachment} other{Unsealing {count} attachments}}'**
  String lockProgressUnsealingLine(int count);

  /// How many files are done, of how many.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String lockProgressCount(int done, int total);

  /// A size smaller than a kilobyte, in the lock dialogs and progress sheet.
  ///
  /// In en, this message translates to:
  /// **'under 1 KB'**
  String get lockSizeUnderOneKb;

  /// The progress sheet's count while a lock is deciding what to seal.
  ///
  /// In en, this message translates to:
  /// **'Getting ready'**
  String get lockProgressPreparing;

  /// The progress sheet's count while the locked note itself is being written.
  ///
  /// In en, this message translates to:
  /// **'Locking the note'**
  String get lockProgressLocking;

  /// Stops locking between two files.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lockProgressCancel;

  /// Said once Cancel was pressed while a lock is sealing a file.
  ///
  /// In en, this message translates to:
  /// **'Stopping after this file'**
  String get lockProgressStopping;

  /// Said after a lock sealed copies of files that notes staying unlocked also show.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Locked. 1 attachment is also used by other notes, so this note has its own sealed copy.} other{Locked. {count} attachments are also used by other notes, so this note has its own sealed copies.}}'**
  String lockCopiedMessage(int count);

  /// Said after Remove Lock gave the note plain copies of files another locked note still shows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Lock removed. 1 attachment was copied for this note, because another locked note still shows the sealed one.} other{Lock removed. {count} attachments were copied for this note, because another locked note still shows the sealed ones.}}'**
  String lockUnsealedMessage(int count);

  /// Said after Cancel stopped Remove Lock before it changed anything.
  ///
  /// In en, this message translates to:
  /// **'Removing the lock stopped. The note is still locked, and its pictures and files are still sealed.'**
  String get lockRemoveStoppedMessage;

  /// Said after Cancel stopped a lock.
  ///
  /// In en, this message translates to:
  /// **'Locking stopped. The note isn\'t locked yet: finish locking it or undo it from the bar above the note.'**
  String get lockStoppedMessage;

  /// Said after Cancel stopped a notebook lock.
  ///
  /// In en, this message translates to:
  /// **'Locking stopped. The notebook isn\'t locked yet: lock it again to finish.'**
  String get lockStoppedNotebookMessage;

  /// The bar above a note whose lock stopped between its files.
  ///
  /// In en, this message translates to:
  /// **'Locking this note didn\'t finish: {sealed} of its {files} pictures and files are sealed, and the note isn\'t locked yet. Finish locking, or undo it to keep everything as it was.'**
  String lockInterruptedMessage(int sealed, int files);

  /// Finishes a lock that stopped.
  ///
  /// In en, this message translates to:
  /// **'Finish locking'**
  String get lockInterruptedFinish;

  /// Undoes a lock that stopped.
  ///
  /// In en, this message translates to:
  /// **'Undo locking'**
  String get lockInterruptedUndo;

  /// Said while a stopped lock is finished or undone.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get lockInterruptedWorking;

  /// The title of the sheet that asks for the lock password to finish or undo a stopped lock.
  ///
  /// In en, this message translates to:
  /// **'Enter the lock password'**
  String get lockInterruptedPasswordTitle;

  /// Explains why the lock password is asked.
  ///
  /// In en, this message translates to:
  /// **'The notes are closed. The lock password this note was being locked with finishes or undoes it.'**
  String get lockInterruptedPasswordMessage;

  /// The button of the sheet that asks for the lock password.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get lockInterruptedContinue;

  /// Said when finishing or undoing a stopped lock failed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get lockInterruptedFailed;

  /// Closes the notice about the attachments of locked notes.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get lockFilesNoticeDismiss;

  /// The title of the sheet that seals the attachments of notes locked before attachments were sealed.
  ///
  /// In en, this message translates to:
  /// **'Seal attachments of locked notes'**
  String get lockMigrationTitle;

  /// What the first-launch prompt says.
  ///
  /// In en, this message translates to:
  /// **'Attachments of your locked notes aren\'t sealed yet. Enter your lock password to seal them now.'**
  String get lockMigrationPrompt;

  /// How many locked notes still have attachments that are not sealed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 locked note still has pictures and files stored in plain form.} other{{count} locked notes still have pictures and files stored in plain form.}}'**
  String lockMigrationNotes(int count);

  /// How many attachments, and how much, sealing will do, when the notes are open.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attachment ({size}) will be sealed.} other{{count} attachments ({size}) will be sealed.}}'**
  String lockMigrationCounted(int count, String size);

  /// Says that attachments an unlocked note also shows are copied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attachment is also used by another note: the locked note gets its own sealed copy, and the other note keeps the original.} other{{count} attachments are also used by other notes: each locked note gets its own sealed copy, and the other notes keep theirs.}}'**
  String lockMigrationShared(int count);

  /// Said when the notes are closed and the attachments cannot be counted yet.
  ///
  /// In en, this message translates to:
  /// **'Kanso counts them, and their size, once the password opens the notes.'**
  String get lockMigrationUncounted;

  /// The button that starts sealing.
  ///
  /// In en, this message translates to:
  /// **'Seal now'**
  String get lockMigrationSealNow;

  /// Leaves sealing for later; a quiet reminder stays.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get lockMigrationLater;

  /// Explains why the lock password is asked before sealing.
  ///
  /// In en, this message translates to:
  /// **'Type your lock password. Kanso seals the attachments of every locked note it opens.'**
  String get lockMigrationPasswordMessage;

  /// The title of the progress sheet while the attachments of locked notes are sealed.
  ///
  /// In en, this message translates to:
  /// **'Sealing attachments'**
  String get lockMigrationSealing;

  /// The title when an earlier sealing pass stopped part way.
  ///
  /// In en, this message translates to:
  /// **'Sealing didn\'t finish'**
  String get lockMigrationStoppedTitle;

  /// Explains a sealing pass that stopped part way.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 locked note was left half done.} other{{count} locked notes were left half done.}} Some attachments are sealed, and none is lost. Finish sealing, or undo it to keep everything as it was.'**
  String lockMigrationStoppedMessage(int count);

  /// Finishes a sealing pass that stopped.
  ///
  /// In en, this message translates to:
  /// **'Finish sealing'**
  String get lockMigrationFinish;

  /// Undoes a sealing pass that stopped.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get lockMigrationUndo;

  /// Said when sealing is done.
  ///
  /// In en, this message translates to:
  /// **'{files, plural, =1{Sealed 1 attachment} other{Sealed {files} attachments}} in {notes, plural, =1{1 locked note} other{{notes} locked notes}}.'**
  String lockMigrationDone(int files, int notes);

  /// Said when sealing found nothing to seal.
  ///
  /// In en, this message translates to:
  /// **'{notes, plural, =1{Checked 1 locked note: no attachments needed sealing.} other{Checked {notes} locked notes: no attachments needed sealing.}}'**
  String lockMigrationNothing(int notes);

  /// Said after sealing made copies of shared attachments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attachment also used by another note has its own sealed copy.} other{{count} attachments also used by other notes have their own sealed copies.}}'**
  String lockMigrationCopies(int count);

  /// Said when some notes were not opened by the password.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 locked note uses another lock password and was left as it is.} other{{count} locked notes use another lock password and were left as they are.}}'**
  String lockMigrationUnopened(int count);

  /// Said when some notes could not be sealed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 locked note couldn\'t be sealed and stays as it was.} other{{count} locked notes couldn\'t be sealed and stay as they were.}}'**
  String lockMigrationFailedNotes(int count);

  /// Said when Cancel stopped the sealing.
  ///
  /// In en, this message translates to:
  /// **'Sealing stopped. Open Settings, then Locked notes, to finish it.'**
  String get lockMigrationStopped;

  /// Said after a stopped sealing pass was undone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Undone. 1 attachment is readable again, as before.} other{Undone. {count} attachments are readable again, as before.}}'**
  String lockMigrationUndone(int count);

  /// The quiet reminder shown until the attachments are sealed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Attachments of 1 locked note aren\'t sealed yet.} other{Attachments of {count} locked notes aren\'t sealed yet.}}'**
  String lockMigrationReminder(int count);

  /// Opens the sheet that seals the attachments of notes locked before attachments were sealed.
  ///
  /// In en, this message translates to:
  /// **'Seal attachments of locked notes…'**
  String get settingsSealAttachments;

  /// How many locked notes wait to have their attachments sealed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note} other{{count} notes}}'**
  String settingsSealAttachmentsValue(int count);

  /// Closes the sheet that says how sealing the attachments of locked notes went.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get lockMigrationClose;

  /// The one-time notice about notes locked before attachments were sealed, with what to do on other devices.
  ///
  /// In en, this message translates to:
  /// **'Locked notes now seal their pictures and files too. A note locked before is sealed the first time you open it. Update Kanso on every device before you change the lock password: an older version can\'t re-seal the files, and they would stop opening.'**
  String get lockFilesNotice;

  /// Heading, in the sheet that lists a note's PDF highlights, over the pages that have pencil marks drawn on them.
  ///
  /// In en, this message translates to:
  /// **'Pencil marks'**
  String get pdfNotesInkTitle;

  /// How many pencil strokes are drawn on one page of a PDF.
  ///
  /// In en, this message translates to:
  /// **'{strokes, plural, =1{1 stroke} other{{strokes} strokes}}'**
  String pdfNotesInkStrokes(int strokes);

  /// Button that rubs out all the pencil marks on one page of a PDF.
  ///
  /// In en, this message translates to:
  /// **'Clear page'**
  String get pdfNotesInkClear;

  /// The selected agent needs the person to sign in.
  ///
  /// In en, this message translates to:
  /// **'Your agent needs you to sign in. Sign in to your agent, then try again.'**
  String get aiTroubleAgentSignIn;

  /// The provider account has run out of credits or needs a plan change.
  ///
  /// In en, this message translates to:
  /// **'Your provider needs a billing change. Check your billing or plan with your AI provider, then try again.'**
  String get aiTroubleBilling;

  /// The configured server address does not point to its API.
  ///
  /// In en, this message translates to:
  /// **'Your model server address looks wrong. Check the address in Settings › AI, then try again.'**
  String get aiTroubleWrongAddress;

  /// A note's menu row that renames the speakers named in a recording's transcript.
  ///
  /// In en, this message translates to:
  /// **'Rename speakers'**
  String get recordingSpeakersMenu;

  /// The title of the sheet that renames the speakers of a recording's transcript.
  ///
  /// In en, this message translates to:
  /// **'Rename speakers'**
  String get recordingSpeakersTitle;

  /// The button that closes the Rename speakers sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get recordingSpeakersClose;

  /// The button that leaves the Rename speakers sheet without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recordingSpeakersCancel;

  /// The button that writes the new speaker names into the note.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get recordingSpeakersRename;

  /// Said above the fields of the Rename speakers sheet.
  ///
  /// In en, this message translates to:
  /// **'Type a name for each voice. Two voices given the same name become one. The names are text in the note, and Undo brings the old ones back.'**
  String get recordingSpeakersHint;

  /// Said when the note has no speakers to rename.
  ///
  /// In en, this message translates to:
  /// **'This note has no transcript that says who spoke. Transcribe the recording on a computer with Tell speakers apart turned on, or start a paragraph with a name and a colon. Locked notes can\'t be renamed here.'**
  String get recordingSpeakersNobody;

  /// The Undo notice after the speakers of a transcript were renamed.
  ///
  /// In en, this message translates to:
  /// **'Speakers renamed.'**
  String get recordingSpeakersRenamed;

  /// The label of one speaker's field: the name now in the note and how many paragraphs it begins.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count, plural, =1{1 paragraph} other{{count} paragraphs}}'**
  String recordingSpeakersField(String name, int count);

  /// Said when renaming the speakers did not work; the reason follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename the speakers. {reason}'**
  String recordingSpeakersFailed(String reason);

  /// The title of the sheet shown once after an update, with the release's video and notes.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewSheetTitle;

  /// The release's name at the top of the What's new sheet.
  ///
  /// In en, this message translates to:
  /// **'Kanso {version}'**
  String whatsNewTitle(String version);

  /// Folds the notes of releases skipped since the last update, on the What's new sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Also since your last update: 1 release} other{Also since your last update: {count} releases}}'**
  String whatsNewEarlier(int count);

  /// A skipped release's name, above its notes on the What's new sheet.
  ///
  /// In en, this message translates to:
  /// **'Kanso {version}'**
  String whatsNewEarlierVersion(String version);

  /// A session list row: the AI asked something.
  ///
  /// In en, this message translates to:
  /// **'Has a question'**
  String get agentSessionAsking;

  /// A session list row: finished with nothing to change.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get agentSessionDone;

  /// A session list row: the AI stopped with an error.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get agentSessionFailed;

  /// A session list row: its changes were thrown away.
  ///
  /// In en, this message translates to:
  /// **'Discarded'**
  String get agentSessionDiscarded;

  /// The line under a session's title: who, how it stands, and when.
  ///
  /// In en, this message translates to:
  /// **'{agent} · {status} · {when}'**
  String agentSessionLine(String agent, String status, String when);

  /// A session's last activity was just now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get agentSessionWhenNow;

  /// A session's last activity, in minutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String agentSessionWhenMinutes(int count);

  /// A session's last activity, in hours.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String agentSessionWhenHours(int count);

  /// A session's last activity was yesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get agentSessionWhenYesterday;

  /// A session's last activity, in days.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String agentSessionWhenDays(int count);

  /// Spoken for the dot on a session with new items.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get agentSessionUnread;

  /// The button that ends a session.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get agentSessionEnd;

  /// The menu item and button that rename a session.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get agentSessionRename;

  /// The title of the box that asks for a session's new name.
  ///
  /// In en, this message translates to:
  /// **'Rename session'**
  String get agentSessionRenameTitle;

  /// The hint in the box that asks for a session's new name.
  ///
  /// In en, this message translates to:
  /// **'Session name'**
  String get agentSessionRenameHint;

  /// The button that saves a session's new name.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get agentSessionRenameSave;

  /// The menu item and button that delete a session.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get agentSessionDelete;

  /// The title of the question before a session is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this session?'**
  String get agentSessionDeleteTitle;

  /// The body of the question before a session is deleted.
  ///
  /// In en, this message translates to:
  /// **'Its transcript is removed from this phone. Changes already applied stay.'**
  String get agentSessionDeleteBody;

  /// Spoken for the button that opens a session's actions.
  ///
  /// In en, this message translates to:
  /// **'Session actions'**
  String get agentSessionMore;

  /// The title of the question before a session ends.
  ///
  /// In en, this message translates to:
  /// **'End this session?'**
  String get agentSessionEndTitle;

  /// The body of the question before a session ends.
  ///
  /// In en, this message translates to:
  /// **'The AI stops and the transcript stays. Changes it proposed stay for you to review.'**
  String get agentSessionEndBody;

  /// The hint in a session's message field.
  ///
  /// In en, this message translates to:
  /// **'Ask for more…'**
  String get agentSessionComposerHint;

  /// Shown in place of the message field while the AI works.
  ///
  /// In en, this message translates to:
  /// **'The AI is working. You can write when it asks.'**
  String get agentSessionComposerWorking;

  /// Shown in place of the message field once a session ended.
  ///
  /// In en, this message translates to:
  /// **'This session has ended.'**
  String get agentSessionComposerEnded;

  /// Spoken for the button that sends a message.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get agentSessionComposerSend;

  /// A collapsed block of the AI's thinking.
  ///
  /// In en, this message translates to:
  /// **'Thought for {seconds}s'**
  String agentSessionThought(int seconds);

  /// A collapsed block of the AI's thinking that took under a second.
  ///
  /// In en, this message translates to:
  /// **'Thought'**
  String get agentSessionThoughtShort;

  /// Several tool calls folded into one row.
  ///
  /// In en, this message translates to:
  /// **'Used {count} tools'**
  String agentSessionTools(int count);

  /// What the person answered when asked for a tool.
  ///
  /// In en, this message translates to:
  /// **'Allowed once: {title}'**
  String agentSessionAllowedOnce(String title);

  /// What the person answered when asked for a tool.
  ///
  /// In en, this message translates to:
  /// **'Allowed for this session: {title}'**
  String agentSessionAllowedSession(String title);

  /// What the person answered when asked for a tool.
  ///
  /// In en, this message translates to:
  /// **'Always allowed: {title}'**
  String agentSessionAllowedAlways(String title);

  /// What the person answered when asked for a tool.
  ///
  /// In en, this message translates to:
  /// **'Rejected: {title}'**
  String agentSessionRejected(String title);

  /// The title of a proposal card.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · {counts}'**
  String agentSessionRound(int round, String counts);

  /// A proposal card after its changes were applied.
  ///
  /// In en, this message translates to:
  /// **'Applied {counts}'**
  String agentSessionRoundApplied(String counts);

  /// A proposal card after its changes were thrown away.
  ///
  /// In en, this message translates to:
  /// **'Discarded {counts}'**
  String agentSessionRoundDiscarded(String counts);

  /// A proposal card after its changes were taken back.
  ///
  /// In en, this message translates to:
  /// **'Undone {counts}'**
  String agentSessionRoundUndone(String counts);

  /// A proposal card whose changes are gone.
  ///
  /// In en, this message translates to:
  /// **'{counts} are no longer available'**
  String agentSessionRoundLost(String counts);

  /// The button that takes back what a proposal applied.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get agentSessionUndo;

  /// Shown when an open session has been removed.
  ///
  /// In en, this message translates to:
  /// **'This session is no longer here.'**
  String get agentSessionGone;

  /// Spoken for a tool call that finished.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get agentSessionToolDone;

  /// Spoken for a tool call that failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get agentSessionToolFailed;

  /// Spoken for a tool call still going.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get agentSessionToolRunning;

  /// Spoken before the person's own message.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get agentSessionYou;

  /// Spoken before the AI's message.
  ///
  /// In en, this message translates to:
  /// **'{agent} said'**
  String agentSessionAgentSaid(String agent);

  /// The Note | Task switch at the top of the capture sheet, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Capture as'**
  String get captureModeSemantics;

  /// The capture sheet's mode that makes a note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get captureModeNote;

  /// The capture sheet's mode that adds one task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get captureModeTask;

  /// The hint in the capture sheet's task field while it is empty.
  ///
  /// In en, this message translates to:
  /// **'What needs doing? Try “call Sam fri 3pm”'**
  String get captureTaskHint;

  /// What a screen reader says for the capture sheet's task field.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get captureTaskFieldSemantics;

  /// The button of the capture sheet's Task mode.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get captureTaskAdd;

  /// Where a captured task goes, said after "Added to" or "Goes to".
  ///
  /// In en, this message translates to:
  /// **'today’s daily note'**
  String get captureTaskPlaceDaily;

  /// Where a captured task goes, said after "Added to" or "Goes to".
  ///
  /// In en, this message translates to:
  /// **'the Inbox'**
  String get captureTaskPlaceInbox;

  /// The line under the capture sheet's task field.
  ///
  /// In en, this message translates to:
  /// **'Goes to {place}'**
  String captureTaskGoesTo(String place);

  /// The line that says a captured task was written.
  ///
  /// In en, this message translates to:
  /// **'Added to {place}'**
  String captureTaskAdded(String place);

  /// Said when Add task is pressed on an empty field.
  ///
  /// In en, this message translates to:
  /// **'There is no task in that text.'**
  String get captureTaskNothing;

  /// Said when a captured task cannot be written because its notebook is locked.
  ///
  /// In en, this message translates to:
  /// **'That place is locked, so the task wasn’t added. Unlock it, or change where tasks go in Settings.'**
  String get captureTaskLocked;

  /// Said when a captured task could not be written.
  ///
  /// In en, this message translates to:
  /// **'The task couldn’t be added. Try again.'**
  String get captureTaskFailed;

  /// What a screen reader says for the date line under the capture sheet's task field.
  ///
  /// In en, this message translates to:
  /// **'Reads as {date}'**
  String captureTaskHintSemantics(String date);

  /// Said over another app when photos or a PDF picked in the capture sheet were saved as a note.
  ///
  /// In en, this message translates to:
  /// **'Saved to the Inbox'**
  String get captureOverAppSaved;

  /// Said over another app when what was picked in the capture sheet could not be saved because the Inbox is locked.
  ///
  /// In en, this message translates to:
  /// **'The Inbox is locked, so nothing was saved. Remove its lock in Kanso.'**
  String get captureOverAppLocked;

  /// Said over another app when what was picked in the capture sheet could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Kanso couldn’t save this. Try again.'**
  String get captureOverAppFailed;

  /// The setting for where a task typed into Quick Capture is written.
  ///
  /// In en, this message translates to:
  /// **'Captured tasks go to'**
  String get settingsCaptureTasks;

  /// A choice of where captured tasks go.
  ///
  /// In en, this message translates to:
  /// **'Today’s daily note'**
  String get settingsCaptureTasksDaily;

  /// A choice of where captured tasks go.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get settingsCaptureTasksInbox;

  /// The footer under the captured tasks setting.
  ///
  /// In en, this message translates to:
  /// **'Tasks added in the capture sheet’s Task mode are written at the end of this note, as on the desktop.'**
  String get settingsCaptureTasksDetail;

  /// A repeating task's repeat, for a screen reader and the long-press sheet.
  ///
  /// In en, this message translates to:
  /// **'Repeats {repeat}'**
  String tasksRepeatSemantics(String repeat);

  /// The title of the sheet a long press on a task opens.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get tasksDetailTitle;

  /// The action that shows a task's whole text, for a screen reader; a long press does it too.
  ///
  /// In en, this message translates to:
  /// **'Show full task'**
  String get tasksShowDetail;

  /// What the button on a notebook’s board that opens its settings is called.
  ///
  /// In en, this message translates to:
  /// **'Board settings'**
  String get boardSettingsLabel;

  /// The title of the sheet that sets how a notebook’s board is laid out.
  ///
  /// In en, this message translates to:
  /// **'Board settings'**
  String get boardSettingsTitle;

  /// The button that closes the board settings sheet.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get boardSettingsDone;

  /// The heading over the choice of what a notebook’s board is grouped by.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get boardSettingsGroupBy;

  /// The choice that lays a board out by the notes’ status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get boardSettingsStatus;

  /// The line under the group choices of a board that is laid out by status.
  ///
  /// In en, this message translates to:
  /// **'Pick a select property to lay the notes out in a lane for each of its values.'**
  String get boardSettingsGroupHint;

  /// The heading over the lanes of a board grouped by a property.
  ///
  /// In en, this message translates to:
  /// **'Lanes'**
  String get boardSettingsLanes;

  /// The label of the field that renames a lane.
  ///
  /// In en, this message translates to:
  /// **'Lane name'**
  String get boardSettingsLaneName;

  /// What a screen reader says for the handle that reorders a lane.
  ///
  /// In en, this message translates to:
  /// **'Move {lane}'**
  String boardSettingsMoveLane(String lane);

  /// The label of the button that removes a lane.
  ///
  /// In en, this message translates to:
  /// **'Remove {lane}'**
  String boardSettingsRemoveLane(String lane);

  /// The hint of the field that adds a lane at the end of the board.
  ///
  /// In en, this message translates to:
  /// **'Add a lane'**
  String get boardSettingsAddLane;

  /// The label of the button that adds the lane typed in the field.
  ///
  /// In en, this message translates to:
  /// **'Add lane'**
  String get boardSettingsAddLaneButton;

  /// The switch that shows the lane of notes that have no value, even while it is empty.
  ///
  /// In en, this message translates to:
  /// **'Show cards without a {key}'**
  String boardSettingsShowUnset(String key);

  /// The choice that leaves the notes of a removed lane with no value.
  ///
  /// In en, this message translates to:
  /// **'No {key}'**
  String boardSettingsNoValue(String key);

  /// The button that removes the lane being asked about.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get boardSettingsRemove;

  /// The hint under a notebook’s board grouped by a property, on a phone.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a card to change its {key}.'**
  String boardHintGroup(String key);

  /// The hint under a notebook’s board grouped by a property, on a tablet.
  ///
  /// In en, this message translates to:
  /// **'Drag a card to change its {key}.'**
  String boardHintGroupDrag(String key);

  /// The title of the Schedule: the tasks and dated notes on a calendar, and its library row.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// The Schedule's month view.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get scheduleMonth;

  /// The Schedule's agenda view: the days that have something on them, one after another.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get scheduleAgenda;

  /// What a screen reader calls the month and agenda choice.
  ///
  /// In en, this message translates to:
  /// **'Schedule view'**
  String get scheduleViewLabel;

  /// What a screen reader calls the Schedule's filter button.
  ///
  /// In en, this message translates to:
  /// **'Filter schedule'**
  String get scheduleFilter;

  /// The title of the Schedule's filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Filter schedule'**
  String get scheduleFilterTitle;

  /// The header over the notebooks of the Schedule's filter.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get scheduleNotebooksHeader;

  /// The Schedule's filter row for every notebook.
  ///
  /// In en, this message translates to:
  /// **'All notebooks'**
  String get scheduleAllNotebooks;

  /// The header over the date properties of the Schedule's filter.
  ///
  /// In en, this message translates to:
  /// **'Date property'**
  String get scheduleDatesHeader;

  /// The Schedule's filter row for every date property.
  ///
  /// In en, this message translates to:
  /// **'All date properties'**
  String get scheduleAllDates;

  /// Said in the filter when no notebook has a date property.
  ///
  /// In en, this message translates to:
  /// **'No date properties yet'**
  String get scheduleNoDateProperties;

  /// The Schedule's filter row that shows done tasks.
  ///
  /// In en, this message translates to:
  /// **'Show Completed'**
  String get scheduleShowCompleted;

  /// What a screen reader says while the Schedule is read.
  ///
  /// In en, this message translates to:
  /// **'Loading the schedule'**
  String get scheduleLoading;

  /// The title of the card shown when the Schedule could not be read.
  ///
  /// In en, this message translates to:
  /// **'The schedule didn’t load'**
  String get scheduleFailedTitle;

  /// The message of the card shown when the Schedule could not be read.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the schedule on this device. Try again.'**
  String get scheduleFailedMessage;

  /// The title shown when no task or note has a date in the month.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get scheduleEmptyTitle;

  /// What puts something on the Schedule.
  ///
  /// In en, this message translates to:
  /// **'Write “- [ ] Call Sam @2026-10-25” in a note, or give a note a date property, and it shows here.'**
  String get scheduleEmptyMessage;

  /// Said under the month when the chosen day has nothing on it.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get scheduleDayEmpty;

  /// How many things are on a day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String scheduleDayItems(int count);

  /// The header of today's day in the agenda.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get scheduleToday;

  /// Said when a tick or a move found the item changed.
  ///
  /// In en, this message translates to:
  /// **'That item changed in its note. The schedule is up to date now.'**
  String get scheduleMoved;

  /// Said when a tick or a move failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change the item. Try again.'**
  String get scheduleChangeFailed;

  /// The note and notebook a scheduled item is in.
  ///
  /// In en, this message translates to:
  /// **'{note} · {notebook}'**
  String scheduleRowContext(String note, String notebook);

  /// What a screen reader reads for a scheduled item: its title and when.
  ///
  /// In en, this message translates to:
  /// **'{title}, {when}'**
  String scheduleRowSemantics(String title, String when);

  /// What a screen reader says for a repeat that is worked out and not written.
  ///
  /// In en, this message translates to:
  /// **'Coming round again'**
  String get scheduleProjectedSemantics;

  /// The title of the sheet of what can be done with a scheduled item.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get scheduleItemActions;

  /// What a screen reader calls the button that opens a scheduled item's actions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get scheduleMoreActions;

  /// The action that moves a note's date or a task's due date to another day.
  ///
  /// In en, this message translates to:
  /// **'Move to day…'**
  String get scheduleMoveToDay;

  /// The title of the sheet that picks the day to move to.
  ///
  /// In en, this message translates to:
  /// **'Move to day'**
  String get scheduleMoveTitle;

  /// The line in the actions of a projected occurrence.
  ///
  /// In en, this message translates to:
  /// **'A repeat coming round. Ticking it ticks the task; move the first one to change the date.'**
  String get scheduleProjectedHint;

  /// Said when a tick or a move found the note locked.
  ///
  /// In en, this message translates to:
  /// **'That note is locked. Unlock it to change it.'**
  String get scheduleLocked;

  /// The banner under a note's title while its embargo is in force.
  ///
  /// In en, this message translates to:
  /// **'Embargoed until {when}'**
  String embargoBanner(String when);

  /// Under the embargo banner: how far off the lift is.
  ///
  /// In en, this message translates to:
  /// **'Lifts {inWords}'**
  String embargoBannerLifts(String inWords);

  /// Title of the question before publishing, sharing by link or exporting a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'This note is under embargo'**
  String get embargoAskTitle;

  /// The question before publishing a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'Embargo lifts {when} ({inWords}). Publish anyway?'**
  String embargoAskPublish(String when, String inWords);

  /// The question before making an invite link to a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'Embargo lifts {when} ({inWords}). Make a share link anyway?'**
  String embargoAskShareLink(String when, String inWords);

  /// The question before exporting a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'Embargo lifts {when} ({inWords}). Export anyway?'**
  String embargoAskExport(String when, String inWords);

  /// Publishes a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'Publish anyway'**
  String get embargoPublishAnyway;

  /// Makes an invite link to a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'Make link anyway'**
  String get embargoShareLinkAnyway;

  /// Exports a note under embargo.
  ///
  /// In en, this message translates to:
  /// **'Export anyway'**
  String get embargoExportAnyway;

  /// Small print under the embargo question.
  ///
  /// In en, this message translates to:
  /// **'Anyone who can read the note can still copy it. The embargo is a reminder, not a lock.'**
  String get embargoGuardRail;

  /// The title of a notebook's Share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share “{name}”'**
  String shareNotebookTitle(String name);

  /// The Share sheet's title before the notebook's name is known.
  ///
  /// In en, this message translates to:
  /// **'Share notebook'**
  String get shareNotebookTitlePlain;

  /// The notebook actions entry that opens its Share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share notebook…'**
  String get shareNotebookAction;

  /// What sharing a notebook means, at the top of its Share sheet.
  ///
  /// In en, this message translates to:
  /// **'Invite people by their Kanso username. Everyone here sees every note in this notebook, its board, schedule and templates. It stays end-to-end encrypted: your sync server passes it on without reading it.'**
  String get shareNotebookIntro;

  /// The Share notebook sheet while no account is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sharing a notebook lets people you choose read, comment on or edit its notes with you, end-to-end encrypted. It needs a Kanso account: sign in, or create one, then share.'**
  String get shareNotebookSignedOut;

  /// A notebook with nothing in it can't be shared yet.
  ///
  /// In en, this message translates to:
  /// **'This notebook has no notes to share yet. Write one first.'**
  String get shareNotebookEmpty;

  /// Before sharing: the locked notes stay out, in a private notebook named after this one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Locked notes can\'t be in a shared notebook. 1 locked note will stay in a private “{name}” notebook.} other{Locked notes can\'t be in a shared notebook. {count} locked notes will stay in a private “{name}” notebook.}}'**
  String shareNotebookLocked(int count, String name);

  /// Before sharing: the notes left out of a shared notebook.
  ///
  /// In en, this message translates to:
  /// **'Not shared: {titles}. They\'re shared on their own, or canvases.'**
  String shareNotebookLeftOut(String titles);

  /// Before sharing: how many notes the shared notebook will hold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note goes in.} other{{count} notes go in.}}'**
  String shareNotebookNotes(int count);

  /// The button that shares the notebook with the first person.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareNotebookShare;

  /// While a notebook's notes go up.
  ///
  /// In en, this message translates to:
  /// **'Sharing {name}… {done} of {total}'**
  String shareNotebookSharing(String name, int done, int total);

  /// Said once a notebook is shared with its first person.
  ///
  /// In en, this message translates to:
  /// **'Shared “{name}” with {username}. It shows for them once they accept.'**
  String shareNotebookShared(String name, String username);

  /// Said once someone is invited to a shared notebook.
  ///
  /// In en, this message translates to:
  /// **'Invited {username}. The notebook shows for them once they accept.'**
  String shareNotebookInvited(String username);

  /// Said once someone is removed from a shared notebook.
  ///
  /// In en, this message translates to:
  /// **'Removed {username}. The notebook has a new key.'**
  String shareNotebookRemoved(String username);

  /// Leaves a notebook someone else shared.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get shareNotebookLeave;

  /// Stops sharing a notebook this account owns.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get shareNotebookStop;

  /// Under the question that confirms stopping sharing a notebook.
  ///
  /// In en, this message translates to:
  /// **'Everyone in it, you included, keeps a private copy of its notes. Nobody\'s edits reach the others any more.'**
  String get shareNotebookStopBody;

  /// Under the question that confirms leaving a notebook.
  ///
  /// In en, this message translates to:
  /// **'Your copy is a private notebook from now on. To come back, someone in it invites you again.'**
  String get shareNotebookLeaveBody;

  /// Confirms removing someone from a shared notebook.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get shareNotebookRemoveConfirm;

  /// The member menu entry that removes someone from a shared notebook.
  ///
  /// In en, this message translates to:
  /// **'Remove from notebook…'**
  String get shareNotebookRemoveMember;

  /// What a screen reader calls the role picker of the invite field.
  ///
  /// In en, this message translates to:
  /// **'Role for the person you invite'**
  String get shareNotebookInviteRoleLabel;

  /// A role in a shared notebook, as the desktop names it.
  ///
  /// In en, this message translates to:
  /// **'{role, select, owner{Owner} manager{Manager} editor{Can edit} commenter{Can comment} other{Can view}}'**
  String bookRoleName(String role);

  /// Under someone invited to a shared notebook who hasn't joined.
  ///
  /// In en, this message translates to:
  /// **'Invited, hasn\'t accepted yet'**
  String get bookMemberInvited;

  /// Under someone who left a shared notebook or declined it.
  ///
  /// In en, this message translates to:
  /// **'Left or declined'**
  String get bookMemberLeft;

  /// The library's section of shared notebooks.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get libraryShared;

  /// An invitation to a shared notebook, in the library.
  ///
  /// In en, this message translates to:
  /// **'{owner} invited you to a notebook · {role}'**
  String sharedNotebookInvitation(String owner, String role);

  /// A notebook another device of this account joined, in the library.
  ///
  /// In en, this message translates to:
  /// **'A notebook {owner} shared with you · {role}'**
  String sharedNotebookElsewhere(String owner, String role);

  /// Joins a notebook someone shared.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get sharedNotebookAccept;

  /// Joins on this device a notebook another device joined.
  ///
  /// In en, this message translates to:
  /// **'Open here'**
  String get sharedNotebookOpenHere;

  /// Declines an invitation to a notebook.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get sharedNotebookDecline;

  /// A shared notebook with nothing waiting to go.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get bookStatusUpToDate;

  /// A shared notebook that couldn't be reached, with nothing waiting.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get bookStatusOffline;

  /// How many notes of a shared notebook hold changes that haven't gone out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting} other{{count} changes waiting}}'**
  String bookStatusWaiting(int count);

  /// A shared notebook that couldn't be reached, and what waits to go.
  ///
  /// In en, this message translates to:
  /// **'Offline · {count, plural, =1{1 change waiting} other{{count} changes waiting}}'**
  String bookStatusOfflineWaiting(int count);

  /// Who last changed a note of a shared notebook, and when.
  ///
  /// In en, this message translates to:
  /// **'Edited by {name} · {when}'**
  String noteEditedBy(String name, String when);

  /// This account last changed a note of a shared notebook.
  ///
  /// In en, this message translates to:
  /// **'Edited by you · {when}'**
  String noteEditedByYou(String when);

  /// How many people a shared notebook has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String sharedNotebookMembers(int count);

  /// The menu row that opens a notebook’s plan settings.
  ///
  /// In en, this message translates to:
  /// **'Plan settings…'**
  String get planSettingsAction;

  /// The title of the sheet that says which properties a notebook’s plan reads.
  ///
  /// In en, this message translates to:
  /// **'Plan settings'**
  String get planSettingsTitle;

  /// The button that closes plan settings without saving.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get planSettingsCancel;

  /// The button that saves plan settings.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get planSettingsSave;

  /// The button that sets every plan row to the property with its usual name.
  ///
  /// In en, this message translates to:
  /// **'Use the usual names'**
  String get planSettingsUsualNames;

  /// The choice that leaves a plan row without a property.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get planSettingsNone;

  /// The choice that makes the property a plan row usually reads.
  ///
  /// In en, this message translates to:
  /// **'New property…'**
  String get planSettingsNewProperty;

  /// A plan row whose property is gone or no longer fits.
  ///
  /// In en, this message translates to:
  /// **'{key} (missing)'**
  String planSettingsMissing(String key);

  /// The title of the sheet that picks the property for a plan row.
  ///
  /// In en, this message translates to:
  /// **'{role}'**
  String planSettingsPickTitle(String role);

  /// Shown when saving plan settings failed for no reason of the person’s.
  ///
  /// In en, this message translates to:
  /// **'Plan settings couldn’t be saved.'**
  String get planSettingsFailed;

  /// Shown when plan settings can’t be loaded.
  ///
  /// In en, this message translates to:
  /// **'Plan settings couldn’t be read.'**
  String get planSettingsLoadFailed;

  /// The heading over the choice of how cards are ordered in a lane.
  ///
  /// In en, this message translates to:
  /// **'Order cards'**
  String get boardOrderTitle;

  /// Cards stay where the person put them.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get boardOrderManual;

  /// Cards are ordered highest priority first.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get boardOrderPriority;

  /// Cards are ordered earliest end date first.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get boardOrderEnd;

  /// The words on a blocked card, and its tooltip.
  ///
  /// In en, this message translates to:
  /// **'Blocked by {titles}'**
  String boardCardBlockedBy(String titles);

  /// A card’s progress, done of total.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String boardCardProgress(int done, int total);

  /// What a screen reader says for a card’s progress bar.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String boardCardProgressLabel(int done, int total);

  /// What a screen reader says for a card’s priority chip.
  ///
  /// In en, this message translates to:
  /// **'Priority {priority}'**
  String boardCardPriorityLabel(String priority);

  /// The chip of a task marked !high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// The chip of a task marked !medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taskPriorityMedium;

  /// The chip of a task marked !low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// The heading over the choice of how tasks are ordered.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get tasksSortHeader;

  /// Tasks are ordered by due date.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tasksSortDue;

  /// Tasks are ordered high priority first, then by due date.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tasksSortPriority;

  /// The heading over the choice of a priority to filter tasks by.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tasksPriorityHeader;

  /// The choice that shows tasks of every priority.
  ///
  /// In en, this message translates to:
  /// **'Any priority'**
  String get tasksPriorityAny;

  /// The label of the row of notes a note waits for.
  ///
  /// In en, this message translates to:
  /// **'Blocked by'**
  String get notePlanBlockedBy;

  /// The label of the row of notes that wait for this note.
  ///
  /// In en, this message translates to:
  /// **'Blocking'**
  String get notePlanBlocking;

  /// The label of the row that shows how much of a note’s work is done.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get notePlanProgress;

  /// The button that picks a note this note waits for.
  ///
  /// In en, this message translates to:
  /// **'Add…'**
  String get notePlanAdd;

  /// The tooltip of a link to a note that does not exist.
  ///
  /// In en, this message translates to:
  /// **'No note called “{title}”'**
  String notePlanMissingNote(String title);

  /// What a screen reader says for the button that takes a blocker away.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String notePlanRemove(String title);

  /// What a screen reader says for a blocker that is done.
  ///
  /// In en, this message translates to:
  /// **'{title}, done'**
  String notePlanDone(String title);

  /// What a screen reader says for a blocker that is not done.
  ///
  /// In en, this message translates to:
  /// **'{title}, not done'**
  String notePlanNotDone(String title);

  /// The words beside a note’s progress bar.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String notePlanProgressWords(int done, int total);

  /// What a note’s progress is made of.
  ///
  /// In en, this message translates to:
  /// **'{children, plural, =1{1 child note} other{{children} child notes}}, {tasks, plural, =1{1 task} other{{tasks} tasks}}'**
  String notePlanProgressDetail(int children, int tasks);

  /// The title of the sheet that picks the note this note waits for.
  ///
  /// In en, this message translates to:
  /// **'Blocked by'**
  String get notePlanPickerTitle;

  /// The hint of the field that searches the notes to wait for.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notePlanPickerHint;

  /// Shown when no note has the typed title.
  ///
  /// In en, this message translates to:
  /// **'No notes found.'**
  String get notePlanPickerEmpty;

  /// Shown when adding or removing a blocker failed.
  ///
  /// In en, this message translates to:
  /// **'That couldn’t be changed.'**
  String get notePlanFailed;

  /// What a screen reader says for a milestone’s diamond.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get scheduleMilestone;

  /// The title of the Timeline, and the menu row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// The label of the button that leaves the Timeline.
  ///
  /// In en, this message translates to:
  /// **'Close Timeline'**
  String get timelineBack;

  /// Names the choice of how wide a day is on the Timeline, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get timelineZoomLabel;

  /// The Timeline zoom that shows days wide, to read a week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get timelineZoomWeek;

  /// The Timeline zoom that shows a month on a screen.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get timelineZoomMonth;

  /// The Timeline zoom that shows a quarter on a screen.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get timelineZoomQuarter;

  /// The button that scrolls the Timeline to today, and the mark on today’s line.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get timelineToday;

  /// The title of the choice of how the Timeline groups its rows.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get timelineGroupBy;

  /// The Timeline choice that does not group.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get timelineGroupNone;

  /// The Timeline choice that puts notes under the note they belong to.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get timelineGroupParent;

  /// The button that opens the Timeline’s grouping choice, with the grouping now in force.
  ///
  /// In en, this message translates to:
  /// **'Group: {group}'**
  String timelineGroupButton(String group);

  /// The switch that adds the notebooks inside this one to the Timeline.
  ///
  /// In en, this message translates to:
  /// **'Include notebooks inside'**
  String get timelineIncludeChildren;

  /// The title of the sheet with the Timeline’s grouping and notebooks switch.
  ///
  /// In en, this message translates to:
  /// **'Timeline options'**
  String get timelineOptions;

  /// Shown when the Timeline has no note with a date.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the timeline yet. Give notes a start or end date, or drag them in from Unscheduled.'**
  String get timelineEmptyNoDates;

  /// Shown when the notebook has no property that says when a note starts or ends.
  ///
  /// In en, this message translates to:
  /// **'This notebook has no start or end property.'**
  String get timelineEmptyNoRole;

  /// The tray of notes with no dates, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled · {count}'**
  String timelineUnscheduled(int count);

  /// What the Unscheduled tray says about giving a note dates.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a note, then drag it onto a day.'**
  String get timelineUnscheduledHint;

  /// The quiet line under the Timeline that says how to move a note.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a bar to move it. Pinch to change the zoom.'**
  String get timelineHint;

  /// Shown when the notebook has more notes than the Timeline reads.
  ///
  /// In en, this message translates to:
  /// **'Showing the first 5,000 notes'**
  String get timelineTruncated;

  /// The title shown when the Timeline could not be read.
  ///
  /// In en, this message translates to:
  /// **'The Timeline couldn’t be read'**
  String get timelineFailedTitle;

  /// The line shown when the Timeline could not be read.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get timelineFailedMessage;

  /// Shown when a change on the Timeline failed.
  ///
  /// In en, this message translates to:
  /// **'That couldn’t be changed.'**
  String get timelineNoticeFailed;

  /// Shown when a locked note is changed on the Timeline.
  ///
  /// In en, this message translates to:
  /// **'That note is locked.'**
  String get timelineNoticeLocked;

  /// Shown when a note changed while it was being moved.
  ///
  /// In en, this message translates to:
  /// **'That note changed. The Timeline is up to date.'**
  String get timelineNoticeMoved;

  /// Dismisses a Timeline notice.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get timelineNoticeDismiss;

  /// The button that opens the actions of the note selected on the Timeline.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get timelineActions;

  /// The action that opens a note from the Timeline.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get timelineActionOpen;

  /// The action that marks a note on the Timeline done.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get timelineActionMarkDone;

  /// The action that takes the start and end off a note on the Timeline.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get timelineActionClearDates;

  /// The action that gives an Unscheduled note today’s date.
  ///
  /// In en, this message translates to:
  /// **'Schedule for today'**
  String get timelineActionScheduleToday;

  /// What the strip at the bottom of the Timeline says of the selected bar.
  ///
  /// In en, this message translates to:
  /// **'{title} selected'**
  String timelineSelectedBar(String title);

  /// What a screen reader says for a bar: the note and its first and last day.
  ///
  /// In en, this message translates to:
  /// **'{title}, {first} to {last}'**
  String timelineBarLabel(String title, String first, String last);

  /// What a screen reader says for a milestone.
  ///
  /// In en, this message translates to:
  /// **'{title}, milestone on {day}'**
  String timelineMilestoneBarLabel(String title, String day);

  /// The label of the round handle that changes when a note starts.
  ///
  /// In en, this message translates to:
  /// **'Start of {title}'**
  String timelineDragStart(String title);

  /// The label of the round handle that changes when a note ends.
  ///
  /// In en, this message translates to:
  /// **'End of {title}'**
  String timelineDragEnd(String title);

  /// The label of the button that hides the notes under a note or in a group.
  ///
  /// In en, this message translates to:
  /// **'Fold {title}'**
  String timelineFold(String title);

  /// The label of the button that shows the notes under a note or in a group.
  ///
  /// In en, this message translates to:
  /// **'Unfold {title}'**
  String timelineUnfold(String title);

  /// A group’s done notes of all its notes.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String timelineGroupProgress(int done, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
