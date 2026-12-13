//! What a notebook's plan fields are made of. The rules that read, check and
//! resolve them are in [`crate::plan`].

use crate::schema_model::PropertyDef;

/// The notebook field that holds the plan fields: which of the notebook's
/// properties mean start, end, priority, blocked by, parent, milestone and
/// done.
pub const PLAN_FIELD: &str = "kansoPlan";

/// Most notes one property can link to; the rest are not read.
pub const MAX_LINK_TARGETS: usize = 200;

/// The key each role uses when the notebook names none.
pub const DEFAULT_START: &str = "start";
pub const DEFAULT_END: &str = "due";
pub const DEFAULT_PRIORITY: &str = "priority";
pub const DEFAULT_BLOCKED_BY: &str = "blocked-by";
pub const DEFAULT_PARENT: &str = "parent";
pub const DEFAULT_MILESTONE: &str = "milestone";

/// A notebook's plan fields (`kansoPlan`): for each role, the key of the
/// property that plays it. Every role is optional.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct PlanSpec {
    /// When work on a note begins.
    pub start: Option<String>,
    /// When a note is due.
    pub end: Option<String>,
    /// A select whose options run from highest to lowest.
    pub priority: Option<String>,
    /// Links to the notes this one waits for.
    pub blocked_by: Option<String>,
    /// A link to the note this one belongs to.
    pub parent: Option<String>,
    /// Yes marks a milestone.
    pub milestone: Option<String>,
    /// Which values mean a note is finished.
    pub done: Option<DoneRule>,
}

/// The values of a select property that mean a note is finished.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DoneRule {
    /// The select property's key.
    pub key: String,
    /// The options that count as done.
    pub values: Vec<String>,
}

/// One role of a plan.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Role {
    Start,
    End,
    Priority,
    BlockedBy,
    Parent,
    Milestone,
    Done,
}

impl Role {
    pub const ALL: [Role; 7] = [
        Role::Start,
        Role::End,
        Role::Priority,
        Role::BlockedBy,
        Role::Parent,
        Role::Milestone,
        Role::Done,
    ];

    /// The row label in Plan settings.
    pub fn label(self) -> &'static str {
        match self {
            Role::Start => "Start",
            Role::End => "End",
            Role::Priority => "Priority",
            Role::BlockedBy => "Blocked by",
            Role::Parent => "Parent",
            Role::Milestone => "Milestone",
            Role::Done => "Done when",
        }
    }

    /// The key the role uses when the notebook names none; the done rule has
    /// no usual name.
    pub fn default_key(self) -> Option<&'static str> {
        match self {
            Role::Start => Some(DEFAULT_START),
            Role::End => Some(DEFAULT_END),
            Role::Priority => Some(DEFAULT_PRIORITY),
            Role::BlockedBy => Some(DEFAULT_BLOCKED_BY),
            Role::Parent => Some(DEFAULT_PARENT),
            Role::Milestone => Some(DEFAULT_MILESTONE),
            Role::Done => None,
        }
    }
}

/// Why plan fields are refused when they are saved or read.
#[derive(Clone, Debug, PartialEq, Eq, thiserror::Error)]
pub enum PlanError {
    #[error("The notebook's plan fields are not a set of fields.")]
    NotAnObject,
    #[error("The property '{key}' can't be the {}: it isn't {needs}.", .role.label())]
    WrongType {
        role: Role,
        key: String,
        /// What the role needs, as the end of the sentence: "a date".
        needs: &'static str,
    },
    #[error("The property '{key}' can't be the {}: this notebook has no such property.", .role.label())]
    UnknownProperty { role: Role, key: String },
    #[error("'{value}' isn't one of the options of '{key}'.")]
    NotAnOption { key: String, value: String },
}

/// The plan fields resolved against a notebook's properties: each role the
/// property that plays it, defaults applied.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct PlanRoles {
    pub start: Option<PropertyDef>,
    pub end: Option<PropertyDef>,
    pub priority: Option<PropertyDef>,
    pub blocked_by: Option<PropertyDef>,
    pub parent: Option<PropertyDef>,
    pub milestone: Option<PropertyDef>,
    pub done: Option<DoneRole>,
}

/// The done rule, with the select it reads.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DoneRole {
    pub def: PropertyDef,
    pub values: Vec<String>,
}

impl PlanRoles {
    /// Whether any role is in use: the notebook has plan fields.
    pub fn any(&self) -> bool {
        self.start.is_some()
            || self.end.is_some()
            || self.priority.is_some()
            || self.blocked_by.is_some()
            || self.parent.is_some()
            || self.milestone.is_some()
            || self.done.is_some()
    }
}

/// A task's priority, written `!high`, `!medium` or `!low` among its words.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Priority {
    High,
    Medium,
    Low,
}

impl Priority {
    pub const ALL: [Priority; 3] = [Priority::High, Priority::Medium, Priority::Low];

    /// The token as written, `!` included.
    pub fn token(self) -> &'static str {
        match self {
            Priority::High => "!high",
            Priority::Medium => "!medium",
            Priority::Low => "!low",
        }
    }

    /// The chip's label.
    pub fn label(self) -> &'static str {
        match self {
            Priority::High => "High",
            Priority::Medium => "Medium",
            Priority::Low => "Low",
        }
    }

    /// 1 (high), 2 or 3 (low): what the tasks table stores and sorts by.
    pub fn rank(self) -> u8 {
        match self {
            Priority::High => 1,
            Priority::Medium => 2,
            Priority::Low => 3,
        }
    }

    pub fn from_rank(rank: i64) -> Option<Priority> {
        match rank {
            1 => Some(Priority::High),
            2 => Some(Priority::Medium),
            3 => Some(Priority::Low),
            _ => None,
        }
    }

    /// The priority a name or token says, ignoring case: `high`, `!Medium`.
    pub fn parse(text: &str) -> Option<Priority> {
        let word = text.trim().trim_start_matches('!');
        Priority::ALL
            .into_iter()
            .find(|p| p.label().eq_ignore_ascii_case(word))
    }
}
