//! Kanso's engine without a window: the parts of the app that decide what
//! happens, with nothing drawn (issue #48).
//!
//! The desktop app and the mobile app both call it. [`lock`] holds the keys
//! of unlocked notes and seals and opens notes with them, [`account`] runs
//! the account tasks (sign up, sign in, recover, unlock a device, restore at
//! launch) and says their results in plain words, and [`sync`] decides when
//! a sync starts, queues, backs off or stops.
//!
//! What the note list shows is here: [`list`] has the places, the search each
//! one is, the sort and narrowing, the order of the notebook tree and the
//! date headers a list sits under.
//!
//! What happens in a note is here too. [`links`] decides how wiki-links
//! resolve, what `[[` and `#` autocomplete offer, which link a note copies
//! and when a rename offers to update links; [`fuzzy`] ranks what was typed
//! against candidates; [`daily`] makes daily notes and notes from templates;
//! [`calendar`] lays out the Journal's month; [`board`] lays out notes by
//! status and tasks by box and writes a card's move; [`tasks`] reads due
//! dates and decides reminders; [`edit`] turns the
//! formatting toolbar, auto-pairing and Tab and Enter in lists and tables
//! into one change to the text; [`live`] says which marks Live mode hides
//! and which spans it draws bold, italic, as code or as a link; [`saving`] decides when typing is written
//! and when another writer's version is no conflict; [`text`] converts
//! offsets between UTF-8 and UTF-16; [`text_stats`] counts words and finds
//! the caret's line and column; [`word_goal`] keeps a note's word goal;
//! [`editor_settings`] has the editor's settings as the config file names
//! them; [`icons`] has the icon theme file format and what a theme draws for
//! an icon or a library slot; [`theme`] has the palettes, the theme file
//! format and how three themes are fitted together for drawing; and `highlight` (the `highlight`
//! feature, with the `code-grammars` feature for the code in fenced blocks)
//! says which parts of a note are headings, markers, links, keywords and the
//! like, as spans of tokens the theme colors. It is a tree-sitter
//! highlighter on the runtime and grammar crates the desktop editor's
//! component library compiles in, with the same queries, and a test in
//! `kanso-app` holds the two to the same colors on a corpus of notes.
//!
//! Getting around is here as well: [`navigate`] has a note's backlinks and
//! unlinked mentions and Open Note, [`palette`] the command palette's
//! catalog and ranking, and [`outline`] the heading the caret is under; all
//! of them keep a locked note out until the lock session is open.
//!
//! A note's past and the library's safety nets are here as well.
//! [`history`] says why each saved version was kept and who made it, and
//! works out the changed sections (hunks) between a version and the note
//! now, with the changed words in each line; [`replace`] has the options of
//! Replace in all notes, the pattern they make and the words its button and
//! reports say; [`backup`] decides where backups go, makes the daily one and
//! the one made on request, lists them and deletes one made on request.
//!
//! Notes leave the app from here too. [`export`] writes a library as
//! Markdown files and makes a note's web page, in the faces and code colors
//! the preview is set in; [`publish`] decides what the Publish sheet shows,
//! says what went wrong in plain words, and publishes a note or a notebook
//! at a link. The desktop and the mobile app make the same page.
//!
//! Nothing here opens a window, reads a clock of its own or touches the
//! system's secret store: the caller passes the time, and secrets go through
//! [`Secrets`].
//!
//! The system's Keychain is `kanso_sync::Keychain`, built by the desktop app
//! alone; tests use [`MemorySecrets`].

pub mod account;
#[cfg(feature = "agent-task")]
pub mod agent_task;
#[cfg(feature = "ai")]
pub mod ask;
#[cfg(feature = "ai")]
pub mod assist;
pub mod attach;
pub mod backup;
pub mod batch;
pub mod board;
mod board_model;
pub mod board_settings;
mod board_settings_model;
pub mod brief;
pub mod calendar;
pub mod canvas_embed;
pub mod capture;
pub mod capture_task;
pub mod catalogue;
pub mod daily;
#[cfg(feature = "discovery")]
pub mod discovery;
#[cfg(feature = "ai")]
pub mod draft;
pub mod edit;
pub mod editor_settings;
#[cfg(feature = "ai")]
pub mod entities;
pub mod export;
pub mod feedback;
pub mod feedback_flow;
pub mod feedback_model;
#[cfg(feature = "ai")]
pub mod flashcards;
pub mod fuzzy;
pub mod google_fonts;
#[cfg(feature = "highlight")]
pub mod highlight;
pub mod history;
pub mod icons;
pub mod links;
pub mod list;
pub mod live;
pub mod lock;
#[cfg(feature = "ai")]
pub mod loops_ai;
pub mod navigate;
pub mod notes;
pub mod outline;
pub mod overview;
#[cfg(feature = "ai")]
pub mod pages;
pub mod palette;
pub mod plan;
pub mod presets;
pub mod presets_model;
pub mod publish;
pub mod recording_flow;
pub mod recording_flow_model;
pub mod recording_note;
pub mod recording_note_model;
pub mod recording_player;
pub mod recording_player_model;
pub mod recording_privacy;
pub mod recording_privacy_model;
mod recording_seal;
#[cfg(test)]
mod recording_seal_tests;
pub mod recording_speakers;
pub mod recording_speakers_model;
pub mod recording_summary;
pub mod recording_summary_model;
pub mod replace;
pub mod saving;
pub mod schedule;
mod schedule_model;
pub mod shortcuts;
pub mod sidebar;
pub mod timeline;
pub use kanso_store::starters_text;
#[cfg(any(test, feature = "test-support"))]
pub mod strategies;
pub mod sync;
pub mod tasks;
pub mod text;
pub mod text_stats;
pub mod theme;
pub mod triage;
pub mod voice_capture;
pub mod voice_commands;
#[cfg(feature = "ai")]
pub mod voice_tidy;
pub mod word_goal;

/// Where secrets live: the seam the Keychain, the Credential Manager and the
/// mobile keystores stand behind.
pub use kanso_sync::SecretStore as Secrets;
pub use kanso_sync::{MemorySecrets, SecretError};
