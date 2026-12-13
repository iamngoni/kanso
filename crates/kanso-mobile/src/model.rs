//! The plain data the facade returns and takes: rows, views, queries and
//! statuses. No logic lives here; the modules that build them say what each
//! field holds.
//!
//! Every type is `Clone + Debug + PartialEq` with public fields, so the
//! bridge can mirror them field by field. Counts are `u32`, times are
//! milliseconds since the Unix epoch (`i64`), colors are `0xRRGGBB` (`u32`),
//! and text offsets are UTF-16 code units, the unit Flutter counts in.

use crate::property_pick_model::PropertyPick;
use crate::sync_model::{QuotaLimit, SignOutReasonKind, SyncAccount};

/// A note's own word-goal setting: use the library default, turn the goal
/// off, or set a note-specific word count.
pub use kanso_engine::editor_settings::TickNested;
pub use kanso_engine::word_goal::GoalSetting;

/// One note in a list.
#[derive(Clone, Debug, PartialEq)]
pub struct NoteRow {
    pub id: String,
    pub rev: String,
    /// A locked note's title shows as any note's does.
    pub title: String,
    /// A few lines of the text. Empty for a locked note, open or not.
    pub snippet: String,
    pub notebook_id: String,
    pub status: String,
    /// Tag IDs.
    pub tags: Vec<String>,
    pub pinned: bool,
    pub created_ms: i64,
    pub updated_ms: i64,
    /// Task-list items done, of how many. Both 0 for a locked note.
    pub tasks_done: u32,
    pub tasks_total: u32,
    /// Sealed under the lock password, or in a locked notebook.
    pub locked: bool,
    /// A canvas (`doctype: "canvas"`): the list draws its glyph and opens
    /// the canvas view.
    pub canvas: bool,
}

/// What a note's lock allows.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub enum LockState {
    /// Not locked.
    #[default]
    Plain,
    /// Locked, and open with a key this session holds.
    Open,
    /// Locked and closed. `reason` is a sentence when a password won't help
    /// (the sealed text is damaged, or from a newer Kanso).
    Closed { reason: Option<String> },
}

impl LockState {
    /// Whether the note's text can't be read.
    pub fn is_closed(&self) -> bool {
        matches!(self, LockState::Closed { .. })
    }
}

/// One note, to read or edit.
#[derive(Clone, Debug, PartialEq)]
pub struct NoteView {
    pub id: String,
    pub rev: String,
    pub title: String,
    /// The text; `None` while the note is locked and closed.
    pub body: Option<String>,
    pub lock: LockState,
    pub notebook_id: String,
    pub tags: Vec<String>,
    pub status: String,
    pub pinned: bool,
    pub created_ms: i64,
    pub updated_ms: i64,
}

/// Where a list is: one of the places the library offers.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub enum ListPlace {
    /// Every note outside the trash.
    #[default]
    All,
    Pinned,
    /// Notes changed in the last seven days, newest first whatever the sort.
    Recent,
    /// One notebook's own notes.
    Notebook {
        id: String,
    },
    /// Canvases only: the Canvases row.
    Canvases,
    /// Notes with this tag (its ID). A locked note is never listed here: a
    /// tag on it is its content.
    Tag {
        id: String,
    },
    /// Notes with this status (`active`, `onHold`, ...), as the desktop's
    /// status places list them. A locked note is never listed here: its
    /// status is its content.
    Status {
        status: String,
    },
    /// Notes with a tag at or under this level of the nested tag tree
    /// (`work` lists `work` and `work/acme`). A locked note is never listed
    /// here, as for [`ListPlace::Tag`].
    TagPath {
        path: String,
    },
    Trash,
}

/// Which notes a list shows, and in what order. The default is every note
/// outside the trash, newest edit first.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ListQuery {
    pub place: ListPlace,
    /// Only notes with this status (`active`, `onHold`, ...). A locked note
    /// is not listed then: its status is its content.
    pub status_only: Option<String>,
    pub pinned_only: bool,
    pub sort: SortKey,
    pub descending: bool,
}

impl Default for ListQuery {
    fn default() -> Self {
        ListQuery {
            place: ListPlace::All,
            status_only: None,
            pinned_only: false,
            sort: SortKey::Updated,
            descending: true,
        }
    }
}

/// Which date a list is under headers of.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DateField {
    Updated,
    Created,
}

/// How a list is laid out, as the desktop decides it (`kanso_engine::list`).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ListShape {
    /// The sort the list is in: Recent is always by edit time.
    pub sort: SortKey,
    /// Whether the notes sit under headers for their days.
    pub by_date: bool,
    /// The date the headers and the rows' times are of.
    pub date: DateField,
    /// Whether pinned notes sit under their own header.
    pub group_pinned: bool,
}

/// A list: the rows, in order, and how to lay them out.
#[derive(Clone, Debug, PartialEq)]
pub struct NoteList {
    pub rows: Vec<NoteRow>,
    pub shape: ListShape,
}

/// The counts the library's places show.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct LibraryOverview {
    /// Notes outside the trash that All Notes lists: canvases have their
    /// own row, so they are not counted here.
    pub all: u32,
    /// Canvases outside the trash.
    pub canvases: u32,
    pub pinned: u32,
    /// Notes changed in the last seven days.
    pub recent: u32,
    pub trash: u32,
    /// Notes with each status, for Active, On hold, Completed and Dropped
    /// in that order (a note with no status is in none of them).
    pub by_status: Vec<StatusCount>,
}

/// How many notes have a status.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StatusCount {
    /// `active`, `onHold`, `completed` or `dropped`.
    pub status: String,
    pub count: u32,
}

/// A status a note can be set to.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StatusChoice {
    /// The value `NoteChange::SetStatus` and `ListPlace::Status` take:
    /// `none`, `active`, `onHold`, `completed` or `dropped`.
    pub status: String,
    /// What the desktop calls it: "None", "Active", "On hold", ...
    pub label: String,
}

/// A tag color the desktop offers.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ColorChoice {
    /// The name `Library::set_tag_color` takes (`red`, `default`, ...).
    pub name: String,
    /// `0xRRGGBB`.
    pub rgb: u32,
}

/// What is done to every note in a change.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum NoteChange {
    /// Pins every note, or unpins them when they are all pinned.
    TogglePin,
    /// Into this notebook.
    Move { notebook_id: String },
    /// Into the trash.
    Trash,
    /// Sets the status (`none`, `active`, `onHold`, `completed`, `dropped`).
    /// A locked note is left out: its status is its content.
    SetStatus { status: String },
    /// Adds the tag (its ID) to each note that hasn't it. A locked note is
    /// left out.
    AddTag { tag_id: String },
    /// Takes the tag (its ID) off each note that has it. A locked note is
    /// left out.
    RemoveTag { tag_id: String },
    /// Moves notes that are in the trash into the first notebook, as the
    /// desktop's Restore does. Notes outside the trash are left alone.
    Restore,
    /// Deletes notes in the trash permanently. It can't be undone.
    DeleteForever,
}

/// A link to copy: the text for the clipboard and what to tell the person.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CopiedLink {
    /// A wiki-link (`[[Title]]`) or Kanso's own link by ID.
    pub text: String,
    /// "Link copied." or why a Kanso link was copied instead.
    pub message: String,
}

/// What a search looks in.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub enum SearchScope {
    /// Titles and texts.
    #[default]
    All,
    /// Titles only.
    Titles,
    /// Tag names (a tag, or the tags inside it). A locked note is never
    /// found this way.
    Tags,
    /// One notebook's notes.
    Notebook { id: String },
}

/// A notebook's job, which it keeps however it is renamed.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum NotebookRole {
    Inbox,
    Journal,
    Templates,
}

/// What a list is ordered by.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SortKey {
    #[default]
    Updated,
    Created,
    Title,
}

/// A new note.
///
/// Where it goes is decided in `kanso_engine::list::new_note_target`, which
/// the desktop's New Note asks too: `notebook_id` if given, else the notebook
/// `place` is, else `preferred_notebook_id` if that exists and isn't locked,
/// else the first notebook (made if there is none).
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct NewNote {
    /// The notebook it goes in, whatever else is given; it must exist
    /// ([`KansoError::NotFound`]). A locked notebook takes it sealed, and
    /// needs the lock open.
    pub notebook_id: Option<String>,
    pub title: String,
    pub body: String,
    /// The list it is made from: a notebook's list is that notebook, a tag's
    /// list tags the note, Pinned pins it. Trash and the rest leave it to the
    /// preferred notebook.
    pub place: Option<ListPlace>,
    /// The notebook to use when `place` doesn't name one (the Default
    /// notebook setting). Unknown and locked ones are ignored.
    pub preferred_notebook_id: Option<String>,
    /// Tags (their IDs) the note starts with, besides the place's.
    pub tags: Vec<String>,
    /// Pinned from the start (a list narrowed to pinned notes).
    pub pinned: bool,
}

/// What a change to several notes did.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Changed {
    /// How many notes were written (none when they were already as asked).
    pub count: u32,
    /// The ticket that takes the change back (`Library::undo`); none when
    /// nothing was written.
    pub undo: Option<u64>,
    /// What the notice says, like the desktop's ("Moved 3 notes to the
    /// trash."); empty when nothing was written.
    pub message: String,
}

/// What ticking (or clearing) a task did.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Ticked {
    /// The note was written with revision `rev`; `undo` is the ticket that
    /// takes the tick back (`Library::undo`); `message` is what the notice
    /// says, like the desktop's ("Ticked off “Call Sam”").
    Changed {
        rev: String,
        undo: u64,
        message: String,
    },
    /// The task already was that way.
    Unchanged,
    /// The task isn't in the note any more: its text changed since it was
    /// read.
    Missing,
}

/// What the Tasks place lists.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct TaskListQuery {
    /// Only tasks in this notebook's notes; `None` is every notebook.
    pub notebook_id: Option<String>,
    /// Done tasks too, in Completed.
    pub show_done: bool,
    /// Keys ([`TaskItem::key`]) of tasks ticked here since the place opened:
    /// they stay in the group they were in, struck through, rather than
    /// vanish under the finger, until the place is opened again.
    pub kept: Vec<String>,
    /// Only tasks with this priority (`!high`, `!medium`, `!low`).
    pub priority: Option<TaskPriority>,
    /// How the tasks inside each group are ordered.
    pub sort: TaskSort,
}

/// A task's priority, written `!high`, `!medium` or `!low` among its words.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TaskPriority {
    High,
    Medium,
    Low,
}

/// How the Tasks place orders the tasks inside a group.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum TaskSort {
    /// As the notes list them: by due date, then by note.
    #[default]
    Due,
    /// High first, then by due date.
    Priority,
}

/// Where a task belongs, relative to now.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TaskGroupKind {
    /// Not done, and its day (or its time today) has passed.
    Overdue,
    /// Not done and due today, at or after now.
    Today,
    /// Not done and due after today.
    Upcoming,
    /// Not done and without a date.
    NoDate,
    /// Done.
    Done,
}

/// How a due chip is drawn: the theme's color is the shell's choice by tone.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DueTone {
    /// Upcoming: quiet.
    Plain,
    /// Due today.
    Today,
    /// Past, and the task isn't done: a warm red.
    Overdue,
    /// The task is done: muted.
    Done,
}

/// A task of the Tasks place.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TaskItem {
    /// Identifies the task for [`TaskListQuery::kept`] and for lists.
    pub key: String,
    pub note_id: String,
    pub note_title: String,
    pub notebook_id: String,
    /// The notebook's name; empty for a note in none.
    pub notebook_name: String,
    /// The line (0-based) it is on in the note's text.
    pub line: u32,
    /// Its words as a list shows them: the due date taken out.
    pub text: String,
    /// Its words as written, due date included: what `Library::set_task`
    /// is handed.
    pub source_text: String,
    pub checked: bool,
    /// The due chip's words ("Tomorrow", "Overdue · Yesterday",
    /// "Fri 25 Oct 09:00"); `None` for a task without a date.
    pub due_label: Option<String>,
    /// The chip's tone; `None` for a task without a date.
    pub due_tone: Option<DueTone>,
    /// How the task repeats, as the desktop words it (`every week`,
    /// `every 2 weeks after done`); `None` for a task that does not repeat.
    pub repeat_label: Option<String>,
    /// The priority its words carry (`!high` ...); the token is not in
    /// [`TaskItem::text`].
    pub priority: Option<TaskPriority>,
}

/// A group of the Tasks place, with its tasks.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TaskSection {
    pub group: TaskGroupKind,
    /// "Overdue", "Today", "Upcoming", "No date", "Completed".
    pub label: String,
    pub items: Vec<TaskItem>,
}

/// The Tasks place: the groups that have tasks, in the desktop's order
/// (Overdue, Today, Upcoming, No date, Completed).
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct TaskBoard {
    pub groups: Vec<TaskSection>,
}

/// A write's result: the document and its new revision.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Saved {
    pub id: String,
    pub rev: String,
}

/// A notebook in the sidebar. The rows come in tree order: a notebook is
/// followed by the ones inside it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NotebookRow {
    pub id: String,
    pub name: String,
    pub parent_id: Option<String>,
    /// Notes in it and every notebook inside it.
    pub count: u32,
    /// The notebook has a lock of its own; its notes read as locked.
    pub locked: bool,
    /// The icon's Lucide name and the wash color, as the notebook syncs them.
    pub icon: Option<String>,
    pub color: Option<String>,
    /// Inbox, Journal or Templates, when it is one.
    pub role: Option<NotebookRole>,
    /// How many notebooks it is inside; 0 at the top.
    pub depth: u32,
    /// Another notebook is inside it (the next row is deeper).
    pub has_children: bool,
}

/// A tag in the sidebar.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TagRow {
    pub id: String,
    pub name: String,
    /// `0xRRGGBB`.
    pub color: u32,
    pub count: u32,
}

/// A search result: the row, and where the words matched.
#[derive(Clone, Debug, PartialEq)]
pub struct Hit {
    pub row: NoteRow,
    /// `[start, end)` in UTF-16 units of `row.title`.
    pub title_ranges: Vec<Range16>,
    /// `[start, end)` in UTF-16 units of `row.snippet`.
    pub snippet_ranges: Vec<Range16>,
}

/// A half-open range of UTF-16 code units.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Range16 {
    pub start: u32,
    pub end: u32,
}

/// What a property's value is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PropertyKind {
    Text,
    Number,
    Bool,
    /// `YYYY-MM-DD`.
    Date,
    /// `YYYY-MM-DDTHH:MM`, a local wall-clock time.
    DateTime,
    /// `YYYY-MM-DDTHH:MM Zone/Name`.
    DateTimeZone,
    List,
    /// Kept as written: YAML the properties panel doesn't understand.
    Raw,
}

/// One property from a note's front matter.
#[derive(Clone, Debug, PartialEq)]
pub struct Property {
    pub key: String,
    pub kind: PropertyKind,
    /// The value as a line of text (a list comma-separated).
    pub text: String,
    /// A list's items, as text; empty for any other kind.
    pub items: Vec<String>,
    /// The editor the row has besides a text field, if any.
    pub pick: Option<PropertyPick>,
}

/// A query view's table.
#[derive(Clone, Debug, PartialEq)]
pub struct Table {
    /// The column labels; the first is the title.
    pub columns: Vec<String>,
    pub rows: Vec<TableRow>,
}

/// A row of a query view: the note it links to and a cell for each column
/// after the title (`None` where the note has no value).
#[derive(Clone, Debug, PartialEq)]
pub struct TableRow {
    pub id: String,
    pub title: String,
    pub cells: Vec<Option<String>>,
}

/// Why a lock event happened.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LockReason {
    /// The person locked the notes.
    Manual,
    /// The auto-lock time passed.
    Idle,
    /// The app went to the background.
    Background,
}

/// Where the lock session stands, for the screens that offer the lock.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct LockStatus {
    /// Some note or notebook is locked (here or on another device), so a lock
    /// password exists and a note can be locked with it.
    pub has_lock_password: bool,
    /// The lock password has opened the locked notes.
    pub unlocked: bool,
    /// Biometrics can open the locked notes on this phone.
    pub biometrics_on: bool,
}

/// Where sealing a note's pictures and files has got to: what a progress
/// sheet shows while a note or notebook with many or large attachments locks.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct SealProgress {
    pub phase: SealPhase,
    /// Files sealed, of `total`.
    pub done: u32,
    pub total: u32,
    pub bytes_done: u64,
    pub bytes_total: u64,
}

/// What a lock is doing.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SealPhase {
    /// Reading the note and deciding what to seal.
    #[default]
    Preparing,
    /// Encrypting the files, one by one.
    Sealing,
    /// Writing the locked note.
    Locking,
}

impl From<kanso_engine::lock::files::Progress> for SealProgress {
    fn from(progress: kanso_engine::lock::files::Progress) -> SealProgress {
        use kanso_engine::lock::files::Phase;
        SealProgress {
            phase: match progress.phase {
                Phase::Preparing => SealPhase::Preparing,
                Phase::Sealing => SealPhase::Sealing,
                Phase::Locking => SealPhase::Locking,
            },
            done: u32::try_from(progress.done).unwrap_or(u32::MAX),
            total: u32::try_from(progress.total).unwrap_or(u32::MAX),
            bytes_done: progress.bytes_done,
            bytes_total: progress.bytes_total,
        }
    }
}

/// What locking a note or notebook would seal: the pictures and files it
/// links that are not sealed yet. `shared` of them are also shown by notes
/// that stay unlocked, so the locked note gets its own sealed copy.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct LockSummary {
    pub files: u32,
    pub bytes: u64,
    pub shared: u32,
}

/// What a lock the person ran did about files another note also shows, for
/// the sentence the phone says after it (the desktop's `copied_words` and
/// `unsealed_words`).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct LockCopyNotice {
    /// Remove Lock gave the note plain copies; otherwise Lock sealed copies.
    pub removed: bool,
    /// How many files were copied.
    pub copied: u32,
}

impl From<kanso_engine::lock::files::Summary> for LockSummary {
    fn from(summary: kanso_engine::lock::files::Summary) -> LockSummary {
        LockSummary {
            files: u32::try_from(summary.files).unwrap_or(u32::MAX),
            bytes: summary.bytes,
            shared: u32::try_from(summary.shared).unwrap_or(u32::MAX),
        }
    }
}

/// A lock that stopped between a note's files: the note is plain, `sealed` of
/// its `files` are sealed, and it waits to be finished or undone.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct InterruptedLock {
    pub files: u32,
    pub sealed: u32,
}

/// Notes locked before attachments were sealed, and what sealing theirs
/// would do (#44, step 7). Nothing in it needs the lock password: the counts
/// of attachments and size are known only while a key that opens the notes
/// is held (`counted`).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct FilesMigration {
    /// Notes whose attachments aren't sealed yet, a stopped pass's included.
    pub notes: u32,
    /// Of them, notes a pass left half done: finish it, or undo it.
    pub stopped: u32,
    /// "Later" was chosen at the first-launch prompt: remind quietly.
    pub postponed: bool,
    /// The keys held open every waiting note, so `files`, `bytes` and
    /// `shared` are exact.
    pub counted: bool,
    pub files: u32,
    pub bytes: u64,
    /// Of `files`, those an unlocked note also shows: they get sealed copies.
    pub shared: u32,
}

/// What sealing the attachments of the locked notes did.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct MigrationOutcome {
    /// Notes whose attachments are sealed and listed now.
    pub notes: u32,
    /// Files sealed in place.
    pub sealed: u32,
    /// Sealed copies made of files other notes also show.
    pub copied: u32,
    /// Notes the password didn't open: another lock password seals them.
    pub unopened: u32,
    /// Notes that couldn't be sealed and stay as they were.
    pub failed: u32,
    /// Cancel stopped it between two files; running it again finishes.
    pub stopped: bool,
}

impl From<&kanso_engine::lock::files::migrate::Outcome> for MigrationOutcome {
    fn from(outcome: &kanso_engine::lock::files::migrate::Outcome) -> MigrationOutcome {
        let count = |n: usize| u32::try_from(n).unwrap_or(u32::MAX);
        MigrationOutcome {
            notes: count(outcome.notes),
            sealed: count(outcome.sealed),
            copied: count(outcome.copied),
            unopened: count(outcome.unopened),
            failed: count(outcome.failed.len()),
            stopped: outcome.stopped,
        }
    }
}

/// The lock session changed.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LockEvent {
    /// A lock password opened the locked notes.
    Unlocked,
    /// The locked notes closed.
    Locked { reason: LockReason },
}

/// Where sync stands.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SyncPhase {
    /// No account is signed in.
    #[default]
    SignedOut,
    /// Signed in, with no sync run yet or none since.
    Idle,
    Syncing,
    /// The last sync finished (perhaps with a `problem`).
    Synced,
    /// The last sync failed.
    Failed,
}

/// What went wrong with a sync, in the words of the sync problems table
/// (docs/ACCOUNTS.md › Problems).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SyncProblemKind {
    SignedOut,
    AccountDisabled,
    Paused,
    ServerBusy,
    BackOff,
    AccountFull,
    ServerFull,
    SomeItemsSkipped,
    UpdateKanso,
    KeysDontMatch,
    ServerNeedsUpdate,
    Offline,
    Other,
    /// Files too large for the server stay on this device
    /// (`skipped_count` says how many). Last, so earlier values keep
    /// their index.
    FilesTooLarge,
}

/// The sync status the sidebar shows.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct SyncStatus {
    pub phase: SyncPhase,
    /// The account's name, when signed in.
    pub username: Option<String>,
    pub server: Option<String>,
    /// When the last sync finished.
    pub last_synced_ms: Option<i64>,
    /// Conflicts in the last sync; the losing versions are in history.
    pub conflicts: u32,
    pub problem: Option<SyncProblemKind>,
    /// The title of the first note the last sync's conflicts were in, when
    /// that note is still here.
    pub conflicted_title: Option<String>,
    /// When a pause ends (`Paused`, `ServerBusy`, `BackOff`).
    pub resume_at_ms: Option<i64>,
    /// How many items were skipped (`SomeItemsSkipped`), or how many files
    /// stay on this device (`FilesTooLarge`).
    pub skipped_count: u32,
    /// What is full (`AccountFull`).
    pub quota: Option<QuotaLimit>,
    /// Why the device was signed out: the problem's, or the session's that
    /// ended.
    pub signed_out_reason: Option<SignOutReasonKind>,
    /// Where the account stands: signed out, signed in, waiting to be
    /// unlocked or signed out by the server.
    pub account: SyncAccount,
}

/// What `sync_now` did.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct SyncReportRow {
    /// Remote changes written here.
    pub pulled: u32,
    /// Local changes the server took.
    pub pushed: u32,
    pub conflicts: u32,
    /// Local changes still not on the server.
    pub pending: u32,
    /// A sync was already running, and this one runs after it: nothing else
    /// here is filled in.
    pub queued: bool,
}

/// What a server said about itself.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ServerInfo {
    /// Whether the server takes new accounts.
    pub signups_open: bool,
}

/// The push service that issued this phone's token.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PushPlatformKind {
    /// Apple's push service (iOS).
    Apns,
    /// Firebase Cloud Messaging (Android).
    Fcm,
}

/// Which environment issued an APNs token: a build signed for development
/// gets development tokens. FCM tokens are always `Production`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PushEnvironmentKind {
    Production,
    Development,
}

/// A highlighted run of a note's source.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SpanRow {
    /// `[start, end)` in UTF-16 units of the text.
    pub range: Range16,
    /// The theme `syntax` keys that style it, outermost first.
    pub tokens: Vec<String>,
}

/// The colors a drawing or a preview is made in.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PaletteDto {
    pub dark: bool,
    pub background: u32,
    pub text: u32,
    pub muted: u32,
    pub accent: u32,
    pub border: u32,
    pub surface: u32,
    pub heading: Option<u32>,
    pub quote: u32,
    pub task_done: u32,
    pub code_text: Option<u32>,
    pub inline_code_background: u32,
    pub inline_code_text: Option<u32>,
    pub table_header_background: Option<u32>,
}

/// A named color.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ColorRow {
    pub name: String,
    pub rgb: u32,
}

/// How a syntax token is drawn.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SyntaxStyleRow {
    /// The token's theme key (`heading`, `keyword`, ...).
    pub token: String,
    pub color: Option<u32>,
    pub italic: Option<bool>,
    /// 100 to 900.
    pub weight: Option<u16>,
}

/// A theme fitted for drawing.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ThemeTokens {
    pub name: String,
    pub dark: bool,
    /// The interface colors, by name.
    pub ui: Vec<ColorRow>,
    pub caret: u32,
    /// Selected text: `0xRRGGBB` and its alpha out of 255.
    pub selection: u32,
    pub selection_alpha: u8,
    pub syntax: Vec<SyntaxStyleRow>,
    /// The colors the preview and drawings are made in.
    pub palette: PaletteDto,
}

/// A built-in theme: who made it and how it is drawn.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BuiltinTheme {
    /// The theme file's name without `.json`: `nord`, `github-light`.
    pub id: String,
    pub name: String,
    pub author: String,
    pub license: String,
    pub source: Option<String>,
    pub dark: bool,
    /// The theme fitted as one theme for the interface, the editor and the
    /// preview (the desktop's own panes).
    pub tokens: ThemeTokens,
}

/// An icon the phone draws, in an icon theme.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ThemedIcon {
    /// The icon's name in the Lucide set, as the app names it
    /// (`circle-question-mark`).
    pub name: String,
    /// The theme's SVG for it; `None` where the theme leaves the icon out
    /// and Kanso's own Lucide icon is drawn.
    pub svg: Option<String>,
}

/// A built-in icon theme: who made it and a few of its icons.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct IconThemeRow {
    /// The theme's folder name: `lucide`, `phosphor`.
    pub id: String,
    pub name: String,
    /// Empty when the theme names none.
    pub author: String,
    /// An SPDX licence identifier; empty when the theme names none.
    pub license: String,
    pub source: Option<String>,
    pub description: Option<String>,
    /// How many icons the theme draws.
    pub icon_count: u32,
    /// The icons that show what the theme looks like, in a fixed order.
    pub preview: Vec<ThemedIcon>,
}

/// A run of a note's source in a theme's colors. Text between runs, and any
/// attribute a run leaves `None`, is drawn in the theme's plain text.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StyledRun {
    /// `[start, end)` in UTF-16 units of the text.
    pub range: Range16,
    /// `0xRRGGBB`.
    pub color: Option<u32>,
    pub italic: Option<bool>,
    /// 100 to 900.
    pub weight: Option<u16>,
}

/// Which diagram language a source is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DiagramKind {
    Mermaid,
    Excalidraw,
}

/// A finished drawing.
#[derive(Clone, Debug, PartialEq)]
pub struct SvgRow {
    /// A standalone SVG document, its size set in points.
    pub markup: String,
    pub width: f32,
    pub height: f32,
    /// For inline math: how far below the top the text's baseline falls.
    pub baseline: Option<f32>,
}

// MARK: Import

/// One place notes can be imported from.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ImportSource {
    /// The name the engine takes (`Library::import`'s `kind`).
    pub kind: String,
    pub label: String,
    /// What to pick, in a sentence.
    pub hint: String,
    /// Whether the source can be a file, or a folder.
    pub picks_files: bool,
    pub picks_folders: bool,
    /// The file extensions a file picker offers, lowercase, no dot.
    pub extensions: Vec<String>,
}

/// The stage an import is in.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ImportPhase {
    /// Reading every note once to learn titles and paths.
    Reading,
    Notebooks,
    Notes,
}

/// Where an import is.
#[derive(Clone, Debug, PartialEq)]
pub struct ImportProgress {
    /// `None` before the import has said (it is starting).
    pub phase: Option<ImportPhase>,
    /// What the desktop's bar says, e.g. "Notes and attachments… 3 of 12".
    pub label: String,
    pub done: u64,
    /// 0 while not known yet.
    pub total: u64,
    /// 0 to 1; 0 while the total is not known.
    pub fraction: f64,
}

/// What a source holds.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ImportFound {
    pub notes: u64,
    pub notebooks: u64,
    pub tags: u64,
    pub attachments: u64,
}

/// What a plan or an import came to.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ImportSummary {
    /// The source kind it ran for.
    pub kind: String,
    /// True for a plan: nothing was written.
    pub dry_run: bool,
    pub found: ImportFound,
    /// Nothing to import: the source holds no notes.
    pub empty: bool,
    /// The desktop's summary lines.
    pub lines: Vec<String>,
    /// What was left out and why, a line per reason.
    pub skipped: Vec<String>,
    /// Empty when everything was imported, else a header and the first few.
    pub rejected: Vec<String>,
    /// The first note imported, to open it.
    pub first_note: Option<String>,
}

/// What an import tells the shell: progress, then one of the other two.
#[derive(Clone, Debug, PartialEq)]
pub enum ImportEvent {
    Progress(ImportProgress),
    Done(ImportSummary),
    /// The import didn't run; a sentence for a person.
    Failed(String),
}

/// A file the system handed over to open.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OpenedFile {
    /// Where the file can be read now.
    pub path: String,
    /// Its name as the person knows it.
    pub name: String,
    /// The platform's own name for the document (an Android content URI)
    /// when `path` is a temporary copy; `None` when `path` is the real,
    /// stable file.
    pub identity: Option<String>,
}

/// What opening files came to.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OpenedDocuments {
    /// The last note opened, to show.
    pub note_id: Option<String>,
    /// What went wrong with the others, a sentence each.
    pub problems: Vec<String>,
}

/// What saving the shared items waiting in the inbox folder did
/// ([`Library::save_drops`](crate::Library::save_drops)).
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct DropsSaved {
    /// The IDs of the notes made, oldest item first. A note already made by
    /// an earlier try is here too.
    pub notes: Vec<String>,
    /// The task lines added from task drops (App Intents' "Add Kanso
    /// task"), oldest first: `- [ ] film Pixel review @2026-11-14T15:00`.
    pub tasks: Vec<String>,
    /// What was left out or refused, a sentence each: a file that couldn't
    /// be attached, an item discarded because the Inbox is locked.
    pub problems: Vec<String>,
    /// Items kept to try again, because saving them failed for a reason that
    /// may pass.
    pub kept: u32,
}

/// A local date and time of day, as the phone's clock shows it, to the
/// second. The library never reads a clock for a calendar day: the app
/// passes the day it means.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct LocalTime {
    pub year: i32,
    /// 1 to 12.
    pub month: u32,
    /// 1 to 31.
    pub day: u32,
    /// 0 to 23.
    pub hour: u32,
    pub minute: u32,
    pub second: u32,
}

/// A calendar day.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct DayDate {
    pub year: i32,
    /// 1 to 12.
    pub month: u32,
    /// 1 to 31.
    pub day: u32,
}

/// A note found or made, for the app to open.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MadeNote {
    pub id: String,
    /// Where a template put `{{cursor}}`, as a UTF-16 offset into the text.
    pub cursor16: Option<u32>,
    /// Whether the keyboard goes to the title first: the note has none yet.
    pub title_first: bool,
}

/// A day in the Journal's month calendar.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct CalendarDay {
    pub date: DayDate,
    /// In the month itself, not a neighbour's.
    pub in_month: bool,
    /// The day has a daily note outside the trash.
    pub has_note: bool,
    pub is_today: bool,
}

/// A month in whole weeks, from the week's first day.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MonthGrid {
    pub year: i32,
    /// 1 to 12.
    pub month: u32,
    /// "October 2026".
    pub title: String,
    /// The weekdays' short names, in the weeks' order: "Mon" first, or "Sun".
    pub weekday_labels: Vec<String>,
    /// Four to six weeks of seven days.
    pub weeks: Vec<Vec<CalendarDay>>,
}

/// A note in the Templates notebook.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TemplateRow {
    pub id: String,
    pub title: String,
    /// Whether the notebook the list is for names it: those are listed
    /// first.
    pub in_notebook: bool,
}

/// What a new notebook starts as, in the order New notebook lists them.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum NewNotebookKind {
    /// Nothing set up.
    Blank,
    /// Sub-notebooks for features, bugs and the rest of one product's work.
    Product,
    /// Learning, research, fixes, tools and architecture.
    Knowledge,
    /// A first project and a place for ideas.
    SideProjects,
    /// A notebook for the year, with today's entry.
    Journal,
    /// Books and articles.
    Reading,
    /// Ideas, posts, videos, numbers and resources.
    Publishing,
    /// A stage board, dates and two templates.
    VideoStudio,
    /// A board and a timeline, with priorities, dates and dependencies.
    Projects,
}

/// A starter as its card shows it: the words and the layout it makes, from
/// the one catalogue the desktop and the API read too.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StarterInfo {
    pub kind: NewNotebookKind,
    pub label: String,
    pub description: String,
    /// The notebook's icon, by its Lucide name.
    pub icon: String,
    /// The notebooks it makes inside, in order; empty for none.
    pub sub_notebooks: Vec<String>,
    /// The tags it makes, in order.
    pub tags: Vec<StarterTagInfo>,
    /// Whether it makes notes, which a locked notebook can't take unsealed.
    pub makes_notes: bool,
}

/// A tag a starter makes.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StarterTagInfo {
    pub name: String,
    /// `0xRRGGBB`.
    pub color: u32,
}

/// A notebook made from a starter.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MadeNotebook {
    pub notebook: NotebookRow,
    /// The first note a starter made, to open after the notebook; `None` for
    /// a notebook with no notes.
    pub first_note_id: Option<String>,
}

/// What a board lays out.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum BoardKind {
    /// Notes, in a column per status.
    Notes,
    /// Tasks, in To do and Done.
    Tasks,
}

/// A board's column.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum BoardLane {
    /// A note status's column: `none`, `active`, `onHold`, `completed` or
    /// `dropped`, as [`NoteRow::status`] says it.
    Status {
        status: String,
    },
    Todo,
    Done,
    /// On a board grouped by a notebook property: the notes whose property
    /// has this value.
    Value {
        value: String,
    },
    /// On a board grouped by a property: the notes with no value.
    Unset,
    /// On a board grouped by a property: the notes whose value is none of
    /// the lanes. Shown as written; a card can't be moved here.
    Unlisted,
}

/// Which card: a note, or a task in its note.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum CardKey {
    Note {
        id: String,
    },
    /// The task as the note's text has it: its line and its words, so a note
    /// that changed since the board was read isn't written to blindly.
    Task {
        note_id: String,
        line: u32,
        text: String,
    },
}

/// A card and what it shows.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BoardCard {
    pub key: CardKey,
    /// A note's title, or a task's words as a list shows them.
    pub title: String,
    /// The note it opens.
    pub note_title: String,
    /// A few lines of a note's text; empty for a task and for a locked note.
    pub snippet: String,
    /// A task's due date, `YYYY-MM-DD` or `YYYY-MM-DDTHH:MM`.
    pub due: Option<String>,
    /// The chip its due date reads as; `None` for a card without a date.
    pub due_chip: Option<DueChipRow>,
    /// Whether a task is ticked.
    pub checked: bool,
    /// A locked note: its title and its lock, nothing of its text.
    pub locked: bool,
    /// The priority chip: a note's priority option or a task's `!high`.
    pub priority: Option<CardPriority>,
    /// The note waits for another that is not done.
    pub blocked: bool,
    /// What it waits for, by name, for the card's "Blocked by …".
    pub blocked_by: Vec<String>,
    /// The thin bar and "7/12" along the bottom of a note's card; `None`
    /// when the notebook has no plan fields or there is nothing to count.
    pub progress: Option<CardProgress>,
}

/// A card's priority chip.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CardPriority {
    /// The option as written ("High", "Urgent").
    pub label: String,
    /// Its place in the list of options: 0 is the highest, 1 the second
    /// (amber), the rest muted.
    pub rank: u32,
}

/// How much of a card's work is done.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct CardProgress {
    pub done: u32,
    pub total: u32,
}

/// A board's column with its cards.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BoardColumn {
    pub lane: BoardLane,
    /// "Active", "To do".
    pub label: String,
    pub cards: Vec<BoardCard>,
}

/// A board: its columns, left to right.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BoardView {
    pub kind: BoardKind,
    pub columns: Vec<BoardColumn>,
    /// The notebook a notes board is of, which Plan settings are for;
    /// `None` for the boards of a place, a search or the tasks.
    pub plan_book: Option<String>,
    /// For the notes of one notebook that has select properties: what the
    /// board is grouped by and its lanes, for the board's settings. `None`
    /// on any other board.
    pub setup: Option<BoardSetup>,
}

/// How a notebook's board is grouped, and what it can be grouped by.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BoardSetup {
    pub book_id: String,
    /// The property the board is grouped by; `None` for the status lanes.
    pub group: Option<String>,
    /// The select properties it can be grouped by.
    pub groupable: Vec<String>,
    /// The lanes of a board grouped by a property, in order; empty for the
    /// status lanes.
    pub lanes: Vec<String>,
    /// Whether the lane of notes with no value shows while it is empty.
    pub show_unset: bool,
    /// How the cards in a lane are ordered.
    pub order: BoardOrderChoice,
}

/// How the cards of a board lane are ordered (`kansoBoard.order`).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum BoardOrderChoice {
    /// As the person arranged them.
    #[default]
    Manual,
    /// Highest priority first, then by end date.
    Priority,
    /// Earliest end date first, then by priority.
    End,
}

/// What moving a card did.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum CardMoved {
    /// It was written. A move to a lane of a property board says so in
    /// words and can be taken back with `Library::undo` under `undo`.
    Changed {
        message: Option<String>,
        undo: Option<u64>,
    },
    Unchanged,
    Missing,
}

/// One change to the lanes of a board grouped by a property.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum LaneChange {
    /// A lane gets another name; the notes in it get it as their value.
    Rename { from: String, to: String },
    /// The lane at index `from` goes to index `to`.
    Move { from: u32, to: u32 },
    /// A lane at the end.
    Add { name: String },
    /// A lane goes; its notes move to lane `move_to`, or to no value.
    Remove {
        lane: String,
        move_to: Option<String>,
    },
}

/// A lane edit that was written.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LaneEdited {
    /// The lanes now, in order.
    pub lanes: Vec<String>,
    /// How many notes were rewritten.
    pub rewritten: u32,
    /// "Renamed Shooting to Filming. 3 notes updated."
    pub message: String,
    /// What takes it back: `Library::undo`.
    pub undo: u64,
}

/// What removing a lane asks first.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LaneRemoval {
    /// How many live notes are in the lane.
    pub notes: u32,
    /// "3 notes are in Shooting. Move them to:"; empty when no note is.
    pub prompt: String,
    /// The lane its notes go to unless another is chosen: the next one, or
    /// the one before the last. `None` is "no value".
    pub target: Option<String>,
    /// The lanes the notes can go to.
    pub targets: Vec<String>,
}

/// A due date's chip.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DueChipRow {
    /// "Tomorrow", "Fri 25 Oct 09:00", "Overdue · Yesterday".
    pub label: String,
    pub tone: DueTone,
    /// "Due Sunday, 25 October 2026 at 09:00".
    pub tooltip: String,
}

/// A reminder to show: what the desktop's notification says, and which task
/// it is.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ReminderNote {
    /// The task's reminder key; what an answer names.
    pub key: String,
    pub note_id: String,
    /// The task's line (0-based) in its note.
    pub line: u32,
    /// The task's words as a list shows them.
    pub title: String,
    /// When it is due and in which note: "Today 09:00 · Plans".
    pub body: String,
    /// When it falls due, in local time.
    pub fire_at: LocalTime,
    /// Whether it shows Mark Done and Dismiss. A task's does; the brief's
    /// and the review's (a tap opens the page) does not.
    pub actions: bool,
}

/// The reminders to hand the system.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ReminderPlan {
    pub show_now: Vec<ReminderNote>,
    pub schedule: Vec<ReminderNote>,
}

/// What the person did with a reminder.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ReminderAnswer {
    Open,
    MarkDone,
    Dismiss,
}

/// A task to open: its note and its line (0-based).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TaskPlace {
    pub note_id: String,
    pub line: u32,
}

/// Something shared from inside the app (photos, the camera, a PDF), to be
/// saved as a note in the Inbox ([`Library::capture`](crate::Library::capture)).
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Share {
    /// A title for the note, if there is one.
    pub subject: Option<String>,
    pub text: Option<String>,
    /// A web address.
    pub url: Option<String>,
    pub files: Vec<ShareFile>,
}

/// A file in a [`Share`].
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ShareFile {
    /// The file's name, as the person knows it.
    pub name: String,
    /// What the app that made the file says it is; only a hint, the file's
    /// extension and first bytes decide.
    pub content_type: Option<String>,
    pub bytes: Vec<u8>,
}

/// What saving a [`Share`] made.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CaptureOutcome {
    /// The note's ID.
    pub note_id: String,
    /// What was left out and why, a sentence each.
    pub problems: Vec<String>,
}

// MARK: The editing session

/// One change to the text, as the shell's text field made it. Offsets are
/// UTF-16 units of the visible text (a note's front matter is not in it).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TextChange {
    /// The version of the text this change was made against. A change made
    /// against an older text is refused.
    pub base_version: u64,
    /// The units replaced, in the text before the change.
    pub start: u32,
    pub end: u32,
    /// What they became.
    pub text: String,
    /// The selection after the change.
    pub selection: Range16,
    /// The text an input method is composing after the change, if any.
    pub composing: Option<Range16>,
}

/// A replacement of units `start..end` of the text before an outcome by
/// `text`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Replacement {
    pub start: u32,
    pub end: u32,
    pub text: String,
}

/// Whether undo and redo have a step to take.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct HistoryState {
    pub can_undo: bool,
    pub can_redo: bool,
}

/// What an edit, a command, an undo or a redo did to the session's text.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct EditOutcome {
    /// The version of the text now; the next change is made against it.
    pub version: u64,
    /// What the shell's text must have done to it to be the session's text:
    /// `None` when it already is (the shell typed the change itself).
    pub replace: Option<Replacement>,
    /// The selection the text has now.
    pub selection: Range16,
    pub history: HistoryState,
}

/// Where the caret is, for the shell's keys and popups. Answered with every
/// selection, so it is cheap.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct EditorContext {
    pub in_list: bool,
    pub in_table: bool,
    pub in_code: bool,
    /// The caret is in an open `[[…` or `#tag`: a completion is worth asking
    /// for.
    pub completion_here: bool,
    pub history: HistoryState,
}

/// The text formats of the accessory bar.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum FormatKind {
    Bold,
    Italic,
    Strikethrough,
    Code,
    Bulleted,
    Numbered,
    Task,
    Quote,
    Link,
    Image,
    Table,
    Rule,
    /// A heading of level 1 to 6. The accessory bar has no key for these;
    /// the hardware keyboard's shortcuts do.
    Heading1,
    Heading2,
    Heading3,
    Heading4,
    Heading5,
    Heading6,
    CodeBlock,
}

/// A change the editor decides on, from a key or a button.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum EditCommand {
    /// Enter: continues a table or a list. `plain` types the newline as it
    /// is (Shift-Enter).
    Enter {
        plain: bool,
    },
    /// Tab (Shift-Tab, `out`): moves a table cell or a list item, else
    /// indents.
    Tab {
        out: bool,
    },
    Format {
        format: FormatKind,
    },
    /// The heading button: no heading, H1, H2, H3, none.
    CycleHeading,
    /// `[[` and `]]` around the selection.
    WikiLink,
    /// Puts `text` in place of `range` (UTF-16 units): a completion chosen.
    Insert {
        range: Range16,
        text: String,
    },
}

/// Why a save is or isn't done.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum SaveState {
    /// Everything typed is in the library, as revision `rev`, at `at_ms`.
    Saved { rev: String, at_ms: i64 },
    /// Typing waits for its turn to be saved.
    Pending,
    /// The note was changed (or deleted) elsewhere while it had unsaved
    /// typing; nothing is saved until the person chooses.
    Conflict { deleted: bool },
    /// The last save failed; `message` says why.
    Failed { message: String },
}

/// A note open for editing, as of one version of its text.
#[derive(Clone, Debug, PartialEq)]
pub struct EditorSnapshot {
    pub id: String,
    pub title: String,
    /// The visible text: the note without its front matter.
    pub text: String,
    pub rev: String,
    pub lock: LockState,
    pub properties: Vec<Property>,
    pub version: u64,
    /// The selection in the visible text, in UTF-16 units: where the caret
    /// is now, after a merge moved the text around it.
    pub selection: Range16,
    pub history: HistoryState,
    pub save: SaveState,
    /// The note's own goal setting. `Default` means the library setting
    /// applies.
    pub word_goal: GoalSetting,
}

/// Something that happened to an open note that the shell didn't ask for.
#[derive(Clone, Debug, PartialEq)]
pub enum EditorEvent {
    /// Typing was saved.
    Saved { rev: String, at_ms: i64 },
    /// The note was changed elsewhere while it had unsaved typing: the
    /// person chooses which version to keep. `deleted` when it was deleted.
    Incoming { deleted: bool },
    /// The note was changed elsewhere and had no unsaved typing: this is
    /// its text now, and the history starts over.
    Reloaded { snapshot: EditorSnapshot },
    /// The session is over: the note was locked, deleted, or discarded.
    /// Nothing of its text is kept.
    Closed,
    /// A save failed.
    Failed { message: String },
}

/// A run of the visible text in a theme's colors.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct EditorRun {
    /// `[start, end)` in UTF-16 units of the visible text.
    pub range: Range16,
    pub color: Option<u32>,
    pub italic: Option<bool>,
    pub weight: Option<u16>,
    /// Code, code blocks, addresses, HTML and front matter: where a spell
    /// checker's complaints are not shown.
    pub quiet: bool,
}

/// The runs of a range of the text, as of one version of it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct RunBatch {
    pub version: u64,
    pub runs: Vec<EditorRun>,
}

/// How a span of the text is drawn in Live mode.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LiveKind {
    Strong,
    Emphasis,
    Strikethrough,
    /// Inline code, without its backticks.
    Code,
    /// A link's or a wiki-link's text.
    Link,
    /// A heading's text, without its `#`s.
    Heading,
}

/// A span of the text drawn in a Live mode style.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct LiveRun {
    pub range: Range16,
    pub kind: LiveKind,
}

/// A heading's line, drawn `scale` times the size of body text.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct LiveLine {
    /// The line without its line break.
    pub range: Range16,
    pub level: u8,
    pub scale: f64,
}

/// What Live mode draws for a range of the text, as of one version of it,
/// in UTF-16 units from the start of that range. The marks are those of
/// every line: the field shows them again on the lines its caret or
/// selection touch, so a caret that moves needs no new batch.
#[derive(Clone, Debug, PartialEq)]
pub struct LiveBatch {
    pub version: u64,
    /// The units not drawn: sorted, disjoint, each within one line.
    pub conceal: Vec<Range16>,
    /// The styled spans, sorted by start; they can nest.
    pub runs: Vec<LiveRun>,
    /// The heading lines, in order.
    pub lines: Vec<LiveLine>,
}

/// What Live mode draws for the whole text, as of one version of it, with
/// the marks the caret and selections are at shown: in UTF-16 units of the
/// whole text, drawn the way the phone's preview draws it (its bullets and
/// numbers). An editor hides `conceal` and every marker's range (the two
/// never overlap), draws each marker in its place, and draws each widget's
/// preview block in place of its lines.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LiveDocument {
    pub version: u64,
    /// The inline and heading marks not drawn: sorted, disjoint, never
    /// empty, each within one line.
    pub conceal: Vec<Range16>,
    /// Every line in exactly one block, in order.
    pub blocks: Vec<LiveDocBlock>,
    /// The block marks hidden and drawn as something else (or nothing):
    /// sorted, disjoint, never empty, each within one line.
    pub markers: Vec<LiveDocMarker>,
    /// The styled spans, sorted by start; they can nest and overlap.
    pub styles: Vec<LiveDocStyle>,
    /// The links and wiki-links, in order, shown or not.
    pub links: Vec<LiveDocLink>,
    /// The blocks drawn as the preview draws them, in order: none has a
    /// caret or selection on its lines.
    pub widgets: Vec<LiveDocWidget>,
}

/// What a block of the text is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LiveDocBlockKind {
    Paragraph,
    Heading,
    /// `---`, `***` or `___`.
    Rule,
    /// Fenced or indented code (a diagram, a drawing or a query view too,
    /// by its language).
    Code,
    Table,
    /// Display math.
    Math,
    Html,
    FrontMatter,
    /// A paragraph of nothing but images.
    Image,
    /// A link reference definition, which the preview leaves out.
    Definition,
    /// Lines in no other block.
    Blank,
}

/// A block of the text: lines `first_line..end_line` (0-based).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LiveDocBlock {
    pub kind: LiveDocBlockKind,
    /// A heading's level (1 to 6); 0 for anything else.
    pub level: u8,
    /// A fence's language (its info string's first word).
    pub language: Option<String>,
    pub first_line: u32,
    pub end_line: u32,
    /// Its units, as the parser spans it.
    pub source: Range16,
    /// How many list items it is in.
    pub list_depth: u32,
    /// How many quotes it is in.
    pub quote_depth: u32,
    /// Whether it is the first block of a list item, on the item's mark's
    /// line.
    pub item_start: bool,
    /// Which of the text's top-level blocks it is in; `None` for the lines
    /// between them.
    pub top: Option<u32>,
    /// Whether a caret or selection is on any of its lines.
    pub revealed: bool,
}

/// What a hidden block mark is drawn as.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LiveDocMarkerKind {
    /// A bullet: the marker's `text`.
    Bullet,
    /// An ordered item's number: the marker's `text`.
    Number,
    /// A task's box, ticked or not.
    Task,
    /// A list mark drawn as nothing (an item right under a task).
    Hidden,
    /// A quote's `>`, drawn as a bar.
    Quote,
    /// The indent before a block's text, drawn as nothing.
    Indent,
    /// A rule's text, drawn as a rule.
    Rule,
    /// A Setext heading's underline, drawn as nothing.
    Underline,
}

/// A block mark hidden and drawn as something else.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LiveDocMarker {
    /// The units hidden (the indent before a list mark included).
    pub range: Range16,
    /// Its line (0-based).
    pub line: u32,
    pub kind: LiveDocMarkerKind,
    /// How many lists deep a list mark is (0 at the top), how many quotes
    /// deep a quote's `>` is (1 at the top); 0 for the rest.
    pub depth: u32,
    /// What the preview draws: a bullet's glyph (`•`, `◦`, `▪` by depth),
    /// an item's number (`3.`, its list's start plus its place); empty for
    /// the rest.
    pub text: String,
    /// Whether a task is ticked.
    pub checked: bool,
}

/// How a styled span is drawn.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LiveDocStyleKind {
    Strong,
    Emphasis,
    Strikethrough,
    /// Inline code, without its backticks.
    Code,
    /// A link's or a wiki-link's text.
    Link,
    /// A heading's text, without its marks: `level` is its level.
    Heading,
    /// Inline math, without its `$`s.
    InlineMath,
    /// A whole quote: `level` is how many quotes deep.
    Quote,
    /// The `::` of a flashcard line (`question :: answer`), drawn dim.
    CardSeparator,
    /// The first block of a ticked task, drawn muted.
    TaskDone,
}

/// A span of the text drawn in a style.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct LiveDocStyle {
    pub range: Range16,
    pub kind: LiveDocStyleKind,
    /// A heading's level or a quote's depth; 0 for the rest.
    pub level: u8,
}

/// Where a link goes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LiveDocLinkKind {
    /// An address as the link gives it.
    Url,
    /// A reference link's label.
    Reference,
    /// A wiki-link's note title.
    Wiki,
}

/// A link of the text.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LiveDocLink {
    /// All of it, marks included.
    pub range: Range16,
    /// The text drawn for it.
    pub text: Range16,
    pub kind: LiveDocLinkKind,
    /// The address, the label or the title.
    pub target: String,
    /// A wiki-link's heading, after its `#`.
    pub heading: Option<String>,
    /// Whether a wiki-link names a note that doesn't exist.
    pub missing: bool,
}

/// A block drawn as the preview draws it, in place of lines
/// `first_line..end_line`, which hold nothing else.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LiveDocWidget {
    pub kind: LiveDocBlockKind,
    /// A fence's language.
    pub language: Option<String>,
    pub first_line: u32,
    pub end_line: u32,
    /// Its whole lines, without the last one's line break.
    pub lines: Range16,
    /// Its Markdown, as the parser spans it.
    pub source: Range16,
}

/// A block of the preview of a text, with the whole lines of the text it
/// is drawn from; `None` for the footnotes listed after the note.
#[derive(Clone, Debug, PartialEq)]
pub struct PreviewSourcedBlock {
    pub block: PreviewBlock,
    pub first_line: Option<u32>,
    pub end_line: Option<u32>,
    /// Its whole lines, without the last one's line break.
    pub lines: Option<Range16>,
}

/// What a completion completes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CompletionKind {
    /// `[[` and a title.
    Wiki,
    /// `#` and a tag.
    Tag,
    /// `@` and a date, or a repeat after one.
    Date,
}

/// One choice of a completion.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CompletionItem {
    pub label: String,
    /// A note's notebook, as a path (`Projects / Kanso`).
    pub detail: Option<String>,
    /// The part of the label to highlight, in UTF-16 units of the label.
    pub highlight: Option<Range16>,
    /// What replaces [`Completion::replace`] when it is chosen.
    pub insert: String,
    /// The choice that writes a link to a note that doesn't exist yet.
    pub new_note: bool,
}

/// What the caret is completing.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Completion {
    pub kind: CompletionKind,
    /// The units of the text a choice replaces.
    pub replace: Range16,
    pub items: Vec<CompletionItem>,
}

/// Where a link in the text leads.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum LinkTarget {
    Note {
        id: String,
    },
    /// A link to a title no note has.
    NewNote {
        title: String,
    },
    Web {
        url: String,
    },
}

/// How the preview page is set, beyond the palette.
#[derive(Clone, Debug, PartialEq)]
pub struct PreviewOptions {
    /// The body face, when it isn't the system's.
    pub font: Option<String>,
    /// The monospaced face, when it isn't the system's.
    pub mono: Option<String>,
    /// The body text size, in points (16 is the preview's).
    pub size: f32,
    /// How far local time is ahead of UTC, in seconds: due chips say
    /// "Today" and "Overdue" by the phone's day.
    pub utc_offset_secs: i32,
    /// How code blocks are colored: the theme's syntax styles (the
    /// `syntax` of [`ThemeTokens`]). Empty leaves code uncolored.
    pub code: Vec<SyntaxStyleRow>,
}

impl Default for PreviewOptions {
    fn default() -> Self {
        PreviewOptions {
            font: None,
            mono: None,
            size: 16.,
            utc_offset_secs: 0,
            code: Vec::new(),
        }
    }
}

/// A note as a page to print or keep, and the name a file of it gets.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ExportedPage {
    /// The whole page: one self-contained HTML file.
    pub html: String,
    /// The file name it is written as, from the note's title.
    pub file_name: String,
}

/// What a tapped address in the preview is. Anything the page doesn't emit,
/// and anything unsafe, is [`PreviewLink::Nothing`].
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PreviewLink {
    /// A note that exists and isn't in the trash (a locked one is a valid
    /// target: it opens to its lock). `heading` is the heading named after
    /// `#` in a wiki-link; `anchor` is that heading's `id` in the note's
    /// page, when the note can be read now and has it.
    Note {
        id: String,
        heading: Option<String>,
        anchor: Option<String>,
    },
    /// A wiki-link to a note that doesn't exist yet: its title.
    NewNote { title: String },
    /// An inline `#tag`: its name (`work/clients`).
    Tag { name: String },
    /// A place in the same page: the heading's `id`.
    Heading { id: String },
    /// A web or mail address to hand to the system (`http`, `https`,
    /// `mailto` only).
    Web { url: String },
    /// An attachment, to open or share.
    Attachment {
        id: String,
        name: String,
        content_type: String,
        size: u64,
    },
    /// A PDF attachment, to read: the phone's reader opens it at `page`
    /// (1-based; the link's `#page=`) and flashes the highlight `highlight`
    /// (a hint: `#h=`) when the link names them.
    Pdf {
        id: String,
        name: String,
        page: Option<u32>,
        highlight: Option<String>,
    },
    /// A task box: its place in the note's task list.
    Task { index: u32 },
    /// A code block's copy button: its place among the note's code blocks.
    CopyCode { index: u32 },
    /// A due-date chip.
    Due,
    /// A moment in a recording (`kanso-audio://file:<id>?t=12`): the player
    /// seeks `seconds` into the recording that holds `file_id` and plays.
    Audio { file_id: String, seconds: u32 },
    /// Nothing to do.
    Nothing,
}

/// A block of a note's preview, as the app draws it (the core's
/// `kanso_render::blocks::Block`): the same note, links and numbers as the
/// preview page. A tap hands the address it carries to
/// `Renderer::link_target`: a link's `url`, a task box's `kanso-task:<index>`,
/// a copy button's `kanso-copy:<copy>`.
#[derive(Clone, Debug, PartialEq)]
pub enum PreviewBlock {
    /// `level` 1 to 6; `id` is what a `#id` link scrolls to.
    Heading {
        level: u32,
        id: String,
        inlines: Vec<PreviewInline>,
    },
    Paragraph {
        inlines: Vec<PreviewInline>,
    },
    /// `start` is an ordered list's first number (1 for a bullet list); a
    /// tight list has no gaps between its items.
    List {
        ordered: bool,
        start: u32,
        tight: bool,
        items: Vec<PreviewListItem>,
    },
    Quote {
        blocks: Vec<PreviewBlock>,
    },
    /// Code in runs that cover all of it, in order; `copy` is its copy
    /// button's number.
    Code {
        language: Option<String>,
        runs: Vec<PreviewCodeRun>,
        copy: u32,
    },
    Rule,
    /// A table: each column's alignment, the header row and the rows.
    Table {
        aligns: Vec<PreviewAlign>,
        head: Vec<PreviewCell>,
        rows: Vec<PreviewRow>,
    },
    /// Math, a diagram or a drawing, set on its own.
    Figure {
        kind: PreviewFigureKind,
        svg: PreviewSvg,
    },
    /// An inline sketch: its ID in the note, its box in points, whether it
    /// has any ink yet, and its drawing.
    Sketch {
        id: String,
        width: u32,
        height: u32,
        empty: bool,
        svg: PreviewSvg,
    },
    /// An Excalidraw drawing with nothing in it yet.
    EmptyDrawing,
    /// The line that stands for a PDF's highlights: "4 highlights · 1
    /// comment". `url` (`kanso://file:…`) names the PDF, when it can.
    PdfNotes {
        url: Option<String>,
        summary: String,
    },
    /// A `canvas` fence: the canvas note `note` (and its `group`, if any),
    /// and what it shows. A tap on the picture opens the canvas.
    Canvas {
        note: String,
        group: Option<String>,
        shown: PreviewCanvasShown,
    },
    /// A source that couldn't be drawn: its code with a badge saying why
    /// (`detail` for a tooltip, maybe empty), and its copy button's number
    /// when it is a fence.
    Failed {
        badge: String,
        detail: String,
        language: Option<String>,
        code: String,
        copy: Option<u32>,
    },
    /// A `query` fence's table of notes; no rows is "No notes match."
    Query {
        columns: Vec<String>,
        rows: Vec<PreviewQueryRow>,
    },
    /// A `query` fence that can't be read: its text and why.
    QueryInvalid {
        code: String,
        message: String,
    },
    /// Raw HTML, shown as the text it is.
    Html {
        text: String,
    },
}

/// A piece of a line of a note's preview.
#[derive(Clone, Debug, PartialEq)]
pub enum PreviewInline {
    /// Text in its styles; `code` is inline code.
    Text {
        text: String,
        bold: bool,
        italic: bool,
        strike: bool,
        code: bool,
    },
    /// A link: the address to hand to `Renderer::link_target`.
    Link {
        url: String,
        inlines: Vec<PreviewInline>,
    },
    /// A due date as a chip: its words, its longer words and its tone; `url`
    /// is its address.
    Due {
        url: String,
        label: String,
        title: String,
        tone: DueTone,
    },
    /// Inline math, set on the line by its baseline.
    Math { svg: PreviewSvg },
    /// An attached image: its type and bytes; `width` in points when the
    /// note gives one.
    Image {
        content_type: String,
        bytes: Vec<u8>,
        alt: String,
        width: Option<u32>,
    },
    /// What can't be shown: an image that isn't attached (its alt text) or
    /// a wiki-link to nothing (its label).
    Missing { text: String },
    /// A hard line break.
    Break,
}

/// An item of a list in the preview: its task box when it is a task, and
/// its blocks.
#[derive(Clone, Debug, PartialEq)]
pub struct PreviewListItem {
    pub task: Option<PreviewTaskBox>,
    pub blocks: Vec<PreviewBlock>,
}

/// A task box: ticked or not, and its place in the note's task list
/// (`kanso-task:<index>`); `None` for a box that can't be ticked from here.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PreviewTaskBox {
    pub checked: bool,
    pub index: Option<u32>,
}

/// A run of code in one style: `color` is `0xRRGGBB`, `None` for the
/// code's own color.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PreviewCodeRun {
    pub text: String,
    pub color: Option<u32>,
    pub bold: bool,
    pub italic: bool,
}

/// A table cell's text.
#[derive(Clone, Debug, PartialEq)]
pub struct PreviewCell {
    pub inlines: Vec<PreviewInline>,
}

/// A table row's cells.
#[derive(Clone, Debug, PartialEq)]
pub struct PreviewRow {
    pub cells: Vec<PreviewCell>,
}

/// A drawing: a standalone SVG document, its size in points (for text at
/// 16 points), and for inline math how far below its top the baseline is.
#[derive(Clone, Debug, PartialEq)]
pub struct PreviewSvg {
    pub markup: String,
    pub width: f32,
    pub height: f32,
    pub baseline: Option<f32>,
}

/// What a canvas embed shows. A locked canvas carries nothing of itself.
#[derive(Clone, Debug, PartialEq)]
pub enum PreviewCanvasShown {
    /// The canvas, drawn, and what to tell the reader beside it.
    Drawing {
        svg: PreviewSvg,
        notices: Vec<PreviewCanvasNotice>,
    },
    /// A lock and "Locked canvas".
    Locked,
    /// The note is gone.
    Missing,
    /// The note is not a canvas.
    NotCanvas,
    /// The canvas can't be drawn; why.
    Invalid { message: String },
}

/// Something said beside a canvas embed.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PreviewCanvasNotice {
    /// The whole canvas is embedded and it is large: name a group.
    WholeCanvas,
    /// The named group is gone; the content is shown.
    GroupMissing,
}

/// What a figure is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PreviewFigureKind {
    Math,
    Diagram,
    Drawing,
    /// Drawn by a plugin.
    Plugin,
}

/// How a table column is aligned.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PreviewAlign {
    None,
    Left,
    Center,
    Right,
}

/// A row of a query view: the note's address, its title ("Untitled" when it
/// has none) and a cell for each column after the title.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PreviewQueryRow {
    pub url: String,
    pub title: String,
    pub cells: Vec<String>,
}

mod preview_blocks {
    use kanso_render::blocks::{Align, Block, CodeRun, FigureKind, Inline, ListItem};
    use kanso_render::html::DueTone as Tone;

    use super::*;

    fn inlines(list: Vec<Inline>) -> Vec<PreviewInline> {
        list.into_iter().map(PreviewInline::from).collect()
    }

    fn blocks(list: Vec<Block>) -> Vec<PreviewBlock> {
        list.into_iter().map(PreviewBlock::from).collect()
    }

    fn cell(list: Vec<Inline>) -> PreviewCell {
        PreviewCell {
            inlines: inlines(list),
        }
    }

    impl From<kanso_render::Svg> for PreviewSvg {
        fn from(svg: kanso_render::Svg) -> Self {
            PreviewSvg {
                markup: svg.markup,
                width: svg.width,
                height: svg.height,
                baseline: svg.baseline,
            }
        }
    }

    impl From<Inline> for PreviewInline {
        fn from(inline: Inline) -> Self {
            match inline {
                Inline::Text {
                    text,
                    bold,
                    italic,
                    strike,
                    code,
                } => PreviewInline::Text {
                    text,
                    bold,
                    italic,
                    strike,
                    code,
                },
                Inline::Link { url, inlines: list } => PreviewInline::Link {
                    url,
                    inlines: inlines(list),
                },
                Inline::Due {
                    url,
                    label,
                    title,
                    tone,
                } => PreviewInline::Due {
                    url,
                    label,
                    title,
                    tone: match tone {
                        Tone::Plain => DueTone::Plain,
                        Tone::Today => DueTone::Today,
                        Tone::Overdue => DueTone::Overdue,
                        Tone::Done => DueTone::Done,
                    },
                },
                Inline::Math { svg } => PreviewInline::Math { svg: svg.into() },
                Inline::Image {
                    content_type,
                    bytes,
                    alt,
                    width,
                } => PreviewInline::Image {
                    content_type,
                    bytes,
                    alt,
                    width,
                },
                Inline::Missing { text } => PreviewInline::Missing { text },
                Inline::Break => PreviewInline::Break,
            }
        }
    }

    impl From<ListItem> for PreviewListItem {
        fn from(item: ListItem) -> Self {
            PreviewListItem {
                task: item.task.map(|task| PreviewTaskBox {
                    checked: task.checked,
                    index: task.index,
                }),
                blocks: blocks(item.blocks),
            }
        }
    }

    impl From<CodeRun> for PreviewCodeRun {
        fn from(run: CodeRun) -> Self {
            PreviewCodeRun {
                text: run.text,
                color: run.color,
                bold: run.bold,
                italic: run.italic,
            }
        }
    }

    impl From<Block> for PreviewBlock {
        fn from(block: Block) -> Self {
            match block {
                Block::Heading {
                    level,
                    id,
                    inlines: list,
                } => PreviewBlock::Heading {
                    level: u32::from(level),
                    id,
                    inlines: inlines(list),
                },
                Block::Paragraph { inlines: list } => PreviewBlock::Paragraph {
                    inlines: inlines(list),
                },
                Block::List {
                    ordered,
                    start,
                    tight,
                    items,
                } => PreviewBlock::List {
                    ordered,
                    start,
                    tight,
                    items: items.into_iter().map(PreviewListItem::from).collect(),
                },
                Block::Quote { blocks: list } => PreviewBlock::Quote {
                    blocks: blocks(list),
                },
                Block::Code {
                    language,
                    runs,
                    copy,
                } => PreviewBlock::Code {
                    language,
                    runs: runs.into_iter().map(PreviewCodeRun::from).collect(),
                    copy,
                },
                Block::Rule => PreviewBlock::Rule,
                Block::Table { aligns, head, rows } => PreviewBlock::Table {
                    aligns: aligns
                        .into_iter()
                        .map(|align| match align {
                            Align::None => PreviewAlign::None,
                            Align::Left => PreviewAlign::Left,
                            Align::Center => PreviewAlign::Center,
                            Align::Right => PreviewAlign::Right,
                        })
                        .collect(),
                    head: head.into_iter().map(cell).collect(),
                    rows: rows
                        .into_iter()
                        .map(|row| PreviewRow {
                            cells: row.into_iter().map(cell).collect(),
                        })
                        .collect(),
                },
                Block::Figure { kind, svg } => PreviewBlock::Figure {
                    kind: match kind {
                        FigureKind::Math => PreviewFigureKind::Math,
                        FigureKind::Diagram => PreviewFigureKind::Diagram,
                        FigureKind::Drawing => PreviewFigureKind::Drawing,
                        FigureKind::Plugin => PreviewFigureKind::Plugin,
                    },
                    svg: svg.into(),
                },
                Block::Sketch {
                    id,
                    width,
                    height,
                    empty,
                    svg,
                } => PreviewBlock::Sketch {
                    id,
                    width,
                    height,
                    empty,
                    svg: svg.into(),
                },
                Block::EmptyDrawing => PreviewBlock::EmptyDrawing,
                Block::PdfNotes { url, summary } => PreviewBlock::PdfNotes { url, summary },
                Block::Canvas { note, group, shown } => {
                    use kanso_render::canvas::embed::{Notice, Shown};
                    PreviewBlock::Canvas {
                        note,
                        group,
                        shown: match shown {
                            Shown::Drawing(svg) => PreviewCanvasShown::Drawing {
                                notices: svg
                                    .notices
                                    .iter()
                                    .map(|notice| match notice {
                                        Notice::WholeCanvas => PreviewCanvasNotice::WholeCanvas,
                                        Notice::GroupMissing => PreviewCanvasNotice::GroupMissing,
                                    })
                                    .collect(),
                                svg: svg.into(),
                            },
                            Shown::Locked => PreviewCanvasShown::Locked,
                            // Only a published notebook's pages leave a
                            // canvas out as elsewhere; never the phone's.
                            Shown::Missing | Shown::Elsewhere => PreviewCanvasShown::Missing,
                            Shown::NotCanvas => PreviewCanvasShown::NotCanvas,
                            Shown::Invalid(message) => PreviewCanvasShown::Invalid { message },
                        },
                    }
                }
                Block::Failed {
                    badge,
                    detail,
                    language,
                    code,
                    copy,
                } => PreviewBlock::Failed {
                    badge,
                    detail,
                    language,
                    code,
                    copy,
                },
                Block::Query { columns, rows } => PreviewBlock::Query {
                    columns,
                    rows: rows
                        .into_iter()
                        .map(|row| PreviewQueryRow {
                            url: row.url,
                            title: row.title,
                            cells: row.cells,
                        })
                        .collect(),
                },
                Block::QueryInvalid { code, message } => {
                    PreviewBlock::QueryInvalid { code, message }
                }
                Block::Html { text } => PreviewBlock::Html { text },
            }
        }
    }
}

/// An attachment's name, type and bytes, for a viewer or the share sheet.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct AttachmentFile {
    pub id: String,
    pub name: String,
    pub content_type: String,
    pub bytes: Vec<u8>,
}

/// A notebook icon the picker offers.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct IconChoice {
    /// What the notebook keeps: the Lucide icon's name.
    pub name: String,
    /// What the picker's tooltip says.
    pub label: String,
}

/// Which notebooks the sidebar shows open, in what the phone keeps between
/// runs (it mirrors the engine's `BookFolds`). Start from the default.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct FoldState {
    /// Notebooks opened with their arrows, by ID.
    pub open: Vec<String>,
    /// The notebook that was showing when notebooks around it were folded.
    pub folded_at: Option<String>,
    /// Those folded notebooks; they open around another notebook again.
    pub folded: Vec<String>,
}

/// A notebook row that shows in the sidebar.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct VisibleNotebook {
    pub row: NotebookRow,
    /// Notebooks inside it show (always false when it is not a `parent`).
    pub open: bool,
    /// Another notebook is inside it.
    pub parent: bool,
}

/// One row of the nested tag tree.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TagTreeRow {
    /// The full path, as `ListPlace::TagPath` takes it.
    pub path: String,
    /// The last level, which the row shows.
    pub label: String,
    /// The tag with exactly this name, if there is one; a leaf lists as
    /// `ListPlace::Tag { id }`, a level as `ListPlace::TagPath { path }`.
    pub tag_id: Option<String>,
    /// Notes with this tag or any tag inside it, each counted once.
    pub count: u32,
    pub depth: u32,
    /// Other levels are inside it.
    pub parent: bool,
    /// Its levels show (always false when it is not a `parent`).
    pub open: bool,
}

/// The sidebar's tags: chips for tags that aren't nested, and a tree for
/// those that are.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TagPlaces {
    /// The chips shown, in name order: all of them, or the most used few.
    pub chips: Vec<TagRow>,
    /// There are more chips than the few shown by default ("…").
    pub more: bool,
    /// The tree's rows that show, top to bottom.
    pub tree: Vec<TagTreeRow>,
}

/// Where a keyboard shortcut acts: the desktop's key contexts.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ShortcutPlace {
    Global,
    NoteList,
    Editor,
    FocusMode,
    NoteWindow,
    Palette,
    TasksView,
    BoardView,
    TimelineView,
    CalendarView,
    GraphView,
    Settings,
    SettingsNav,
    Capture,
}

/// The menu a keyboard shortcut is listed under in the overlay.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ShortcutSection {
    App,
    File,
    Edit,
    Format,
    View,
    Go,
    Note,
    Window,
    Tabs,
    List,
    Palette,
    Calendar,
    Tasks,
    Board,
    Timeline,
    Graph,
    Settings,
    Capture,
}

/// One key of the desktop's shortcut catalog, for a phone or tablet.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ShortcutEntry {
    /// The desktop action's name in snake case. An action with two keys, or
    /// in two places, has an entry for each.
    pub id: String,
    /// The keys on macOS and iPadOS, in GPUI's keystroke syntax
    /// (`secondary-shift-t`).
    pub mac: String,
    /// The keys on Windows, Linux and Android; empty when none are bound.
    pub other: String,
    pub place: ShortcutPlace,
    /// What the desktop's menu calls the action.
    pub label: String,
    pub section: ShortcutSection,
}

// MARK: Discovery

/// Where related notes stand (`kanso_engine::discovery::related::Status`).
#[derive(Clone, Debug, Default, PartialEq)]
pub enum RelatedStatus {
    #[default]
    Off,
    /// Fetching the model: bytes so far, of all.
    Downloading { done: u64, total: u64 },
    /// Checking and loading the model.
    Loading,
    /// Embedding notes: how many are done, of all.
    Indexing { done: u32, total: u32 },
    /// Every note is embedded.
    Ready { notes: u32 },
    /// Something went wrong; turning related notes on again starts over.
    Failed { message: String },
}

/// Related notes' status, with the words the desktop's Settings tells it in.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct RelatedState {
    pub status: RelatedStatus,
    /// The status row's title and line; `None` while it is off.
    pub title: Option<String>,
    pub detail: Option<String>,
}

/// A note close in meaning to another, or to a search.
#[derive(Clone, Debug, PartialEq)]
pub struct RelatedRow {
    pub id: String,
    pub title: String,
    /// The cosine similarity, from -1 to 1.
    pub score: f32,
    /// How close, in words: "Very close", "Close", "Related" or "Loosely
    /// related".
    pub label: String,
}

/// A tag the note's nearest notes have and it hasn't.
#[derive(Clone, Debug, PartialEq)]
pub struct SuggestedTag {
    pub tag_id: String,
    pub name: String,
    /// The similarities of the near notes that have it, added up.
    pub weight: f32,
}

/// A note that says nearly the same as another.
#[derive(Clone, Debug, PartialEq)]
pub struct TwinRow {
    pub id: String,
    pub title: String,
    /// How alike the two are, from 0 to 100.
    pub percent: u32,
}

/// What the stored embeddings say about a note.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct NoteMeaning {
    /// At most five, heaviest first, without the note's own tags.
    pub tags: Vec<SuggestedTag>,
    /// Unless it was dismissed this session.
    pub twin: Option<TwinRow>,
}

/// What a search by meaning found.
#[derive(Clone, Debug, PartialEq)]
pub enum MeaningResult {
    /// Related notes are off.
    Off,
    /// Related notes are on, but the model isn't loaded yet.
    NoModel,
    /// Notes close in meaning to the search, closest first; none when the
    /// search is too short or has qualifiers (`meaning_query`).
    Found { rows: Vec<RelatedRow> },
}

/// A past note about the paragraph being written, as the pill's sheet
/// shows it: the same words the desktop's margin uses
/// (`kanso_engine::discovery::resurface`).
#[derive(Clone, Debug, PartialEq)]
pub struct ResurfaceRow {
    pub id: String,
    pub title: String,
    /// The notebook's name, or empty.
    pub book: String,
    /// "March 2024".
    pub when: String,
    /// The passage that matched, as one plain line.
    pub snippet: String,
    /// "You wrote about this before · 2 years ago" when the match is close
    /// and old enough.
    pub before: Option<String>,
}

/// What resurfacing found for a paragraph.
#[derive(Clone, Debug, PartialEq)]
pub enum ResurfaceResult {
    /// Related notes are off.
    Off,
    /// Related notes are on, but the model isn't loaded yet.
    NoModel,
    /// Up to three past notes, closest first; none for a paragraph that is
    /// too short, a note that is locked or tagged `#ai-exclude`, or when
    /// nothing is close enough.
    Found { rows: Vec<ResurfaceRow> },
}

/// A note written on this day in an earlier year.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OnThisDayRow {
    pub id: String,
    pub title: String,
    /// The notebook's name, or empty.
    pub book: String,
    /// "1 year ago", "3 years ago".
    pub ago: String,
}

/// Which graph to lay out.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum GraphRequest {
    /// Every note, or the notes of one notebook (and the notebooks inside
    /// it) or tag.
    Library { filter: GraphFilter },
    /// A note and the notes up to `hops` links from it (1 to 3).
    Local { center: String, hops: u8 },
}

/// What the library's graph is narrowed to.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum GraphFilter {
    All,
    Book { id: String },
    Tag { id: String },
}

/// A note in the graph, placed.
#[derive(Clone, Debug, PartialEq)]
pub struct GraphNodeRow {
    pub id: String,
    pub title: String,
    pub notebook_id: String,
    /// How many other notes it links with.
    pub degree: u32,
    /// Where it goes, in layout units around the origin.
    pub x: f32,
    pub y: f32,
    /// How big, in layout units: bigger the more it links.
    pub radius: f32,
    /// Its notebook's color in the light and the dark theme, `0xAARRGGBB`
    /// and opaque.
    pub color_light: u32,
    pub color_dark: u32,
    /// The local graph's middle.
    pub is_center: bool,
}

/// A link between two notes, as indexes into the graph's nodes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct GraphEdgeRow {
    pub from: u32,
    pub to: u32,
}

/// A laid-out graph.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct GraphLayout {
    pub nodes: Vec<GraphNodeRow>,
    pub edges: Vec<GraphEdgeRow>,
    /// How many links it draws, a note linking to itself left out.
    pub link_count: u32,
}

/// An image waiting to be read for its words.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ImageToRead {
    pub id: String,
    /// Give it back with the words, so new bytes are read again.
    pub md5: String,
    pub bytes: Vec<u8>,
}

/// What the embedding model costs on this phone.
#[derive(Clone, Debug, PartialEq)]
pub struct DiscoveryMeasure {
    /// The model's files on disk, in bytes.
    pub model_bytes: u64,
    /// Checking and loading the model, in milliseconds.
    pub load_ms: u64,
    /// The app's resident memory before and after loading, in bytes, when
    /// the phone says.
    pub resident_before: Option<u64>,
    pub resident_after: Option<u64>,
    /// Sample notes embedded, and how many a second.
    pub notes: u32,
    pub notes_per_second: f64,
}

/// One PDF's highlights in a note (issue #43, step 6).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PdfNotes {
    /// The attachment's document id (`file:…`).
    pub file: String,
    /// The PDF's name, for the quote's heading.
    pub name: String,
    /// `kanso://file:…`, the link that opens it.
    pub url: String,
    /// Whether the highlights can be changed: false while the block in the
    /// note cannot be read (`why` says).
    pub editable: bool,
    pub why: Option<String>,
    /// By page, then in the order they were made.
    pub highlights: Vec<PdfHighlightRow>,
    /// How many scanned pages of the PDF have words that were read on a
    /// computer (issue #43, step 8): they are searchable here, and the
    /// highlights on them are made of them. 0 when none were read.
    pub scanned_pages: u32,
    /// The pages with pencil marks (step 10), in page order.
    pub ink: Vec<PdfInkRow>,
}

/// One page's pencil marks in the note's PDF highlight list. The count is
/// shown in that list, where the marks can be cleared page by page.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PdfInkRow {
    /// The page, 1-based.
    pub page: u32,
    /// Strokes drawn on it.
    pub strokes: u32,
}

/// One highlight in a list.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PdfHighlightRow {
    pub id: String,
    /// The first page, 1-based.
    pub page: u32,
    /// `yellow`, `green`, `blue` or `pink`.
    pub color: String,
    pub text: String,
    pub comment: Option<String>,
    /// Whether its quote is still in the note.
    pub in_note: bool,
}

/// A change to one highlight of a PDF's block.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PdfHighlightChange {
    /// Sets the comment; blank clears it.
    Comment { comment: String },
    /// Changes the colour (`yellow`, `green`, `blue`, `pink`).
    Color { color: String },
    /// Puts the quote back under `## Highlights`.
    AddQuote,
    /// Removes the highlight (its quote stays in the note).
    Delete,
}
