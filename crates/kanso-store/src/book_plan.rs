//! A notebook's plan fields (`kansoPlan`): which of its properties mean
//! start, end, priority, blocked by, parent, milestone and done (see
//! `kanso_core::plan`).
//!
//! The fields are a field of the notebook, so they sync with it. Saving them
//! never rewrites a note, and the properties they need that the notebook
//! lacks are made in the same write.

use kanso_core::DocType;
use kanso_core::plan::{self, PLAN_FIELD, PlanSpec};
use kanso_core::schema::{self, FIELD, PropertyDef};
use serde_json::{Map, Value, json};

use crate::{Origin, Put, Result, Store, StoreError, WriteResult};

impl Store {
    /// The plan fields notebook `book_id` holds, `None` when it has none, is
    /// not there, or holds fields this version cannot read.
    pub fn notebook_plan(&self, book_id: &str) -> Result<Option<PlanSpec>> {
        Ok(self
            .get(book_id)?
            .filter(|doc| doc.doc_type == DocType::Book)
            .and_then(|doc| plan::from_field(doc.fields.get(PLAN_FIELD))))
    }

    /// Makes `spec` notebook `book_id`'s plan fields (`None` clears them),
    /// and adds `new_props` to its property list, in one write and one
    /// revision. A property of `new_props` the notebook already has is
    /// left as it is. Refused, writing nothing, when a role names a property
    /// the list (with the new ones) lacks, or one of a type that does not
    /// fit it. Saving it never rewrites a note.
    pub fn set_plan(
        &self,
        book_id: &str,
        spec: Option<&PlanSpec>,
        new_props: Vec<PropertyDef>,
        origin: Origin,
    ) -> Result<WriteResult> {
        let invalid = |message: String| StoreError::Invalid(message);
        let doc = self
            .get(book_id)?
            .filter(|doc| doc.doc_type == DocType::Book)
            .ok_or(StoreError::NotFound)?;
        let mut defs = schema::from_json(doc.fields.get(FIELD));
        let added = !new_props.is_empty();
        for prop in new_props {
            if !defs.iter().any(|d| d.key.eq_ignore_ascii_case(&prop.key)) {
                defs.push(prop);
            }
        }
        schema::validate(&defs).map_err(|err| invalid(err.to_string()))?;
        if let Some(spec) = spec {
            plan::validate(spec, &defs).map_err(|err| invalid(err.to_string()))?;
        }
        let mut fields = Map::new();
        fields.insert("_id".into(), json!(book_id));
        fields.insert(
            PLAN_FIELD.into(),
            plan::to_field(spec).unwrap_or(Value::Null),
        );
        if added {
            fields.insert(FIELD.into(), schema::to_json(&defs).unwrap_or(Value::Null));
        }
        self.put(DocType::Book, Value::Object(fields), Put::Merge, origin)
    }
}
