//! A notebook's plan over the API (issue #523): `GET /books/{id}/plan` and
//! `kanso-read-plan`, task priority in `kanso-list-tasks` and
//! `kanso-add-task`, and the Projects starter. A key reads only its own
//! notebooks' plan; a link out of them is `notShared`.

mod common;

use axum::Router;
use axum::http::{Method, StatusCode};
use common::*;
use kanso_core::DocType;
use kanso_server::{KeyAccess, NewKey};
use kanso_store::{Origin, Put};
use serde_json::{Value, json};

/// Whether a tool call failed: a protocol error or an error result.
async fn fails(router: &Router, name: &str, arguments: Value) -> bool {
    let message = json!({
        "jsonrpc": "2.0", "id": 1, "method": "tools/call",
        "params": { "name": name, "arguments": arguments },
    });
    let (_, answer) = post(router, "/mcp", message).await;
    answer["result"]["isError"] == true || answer.get("error").is_some()
}

async fn projects(app: &App) -> Value {
    let (status, made) = post(
        &app.router,
        "/books",
        json!({ "name": "Work", "starter": "projects" }),
    )
    .await;
    assert_eq!(status, StatusCode::OK, "{made}");
    made
}

fn item<'a>(plan: &'a Value, title: &str) -> &'a Value {
    plan["items"]
        .as_array()
        .unwrap()
        .iter()
        .find(|i| i["title"] == title)
        .unwrap_or_else(|| panic!("no {title} in {plan}"))
}

fn put_note(app: &App, id: &str, title: &str, body: &str, book: &str) {
    app.store
        .put(
            DocType::Note,
            json!({"_id": id, "title": title, "body": body, "bookId": book}),
            Put::Upsert,
            Origin::Sync,
        )
        .unwrap();
}

fn put_book(app: &App, id: &str) {
    app.store
        .put(
            DocType::Book,
            json!({"_id": id, "name": id}),
            Put::Upsert,
            Origin::Sync,
        )
        .unwrap();
}

async fn as_key(router: &Router, key: &str, uri: &str) -> (StatusCode, Value) {
    let request = axum::http::Request::builder()
        .method(Method::GET)
        .uri(uri)
        .header(axum::http::header::AUTHORIZATION, bearer(key))
        .body(axum::body::Body::empty())
        .unwrap();
    let response = send(router, request).await;
    (response.status, response.json())
}

async fn tool_as(router: &Router, key: &str, name: &str, arguments: Value) -> Value {
    let message = json!({
        "jsonrpc": "2.0", "id": 1, "method": "tools/call",
        "params": { "name": name, "arguments": arguments },
    });
    let request = axum::http::Request::builder()
        .method(Method::POST)
        .uri("/mcp")
        .header(axum::http::header::AUTHORIZATION, bearer(key))
        .header(axum::http::header::CONTENT_TYPE, "application/json")
        .body(axum::body::Body::from(message.to_string()))
        .unwrap();
    send(router, request).await.json()["result"].clone()
}

#[tokio::test]
async fn the_rest_route_answers_the_plan_of_a_projects_notebook() {
    let app = app();
    let made = projects(&app).await;
    let book = made["id"].as_str().unwrap();
    let (status, plan) = get(&app.router, &format!("/books/{book}/plan")).await;
    assert_eq!(status, StatusCode::OK, "{plan}");
    assert_eq!(plan["roles"]["end"], "due");
    assert_eq!(
        plan["roles"]["done"],
        json!({"key": "stage", "values": ["Done"]})
    );
    assert_eq!(plan["items"].as_array().unwrap().len(), 5);
    assert_eq!(plan["truncated"], false);
    assert_eq!(plan["cycles"], json!([]));

    let build = item(&plan, "Build the beta");
    assert_eq!(build["blocked"], true);
    assert_eq!(build["blockedByTitles"], json!(["Design review"]));
    assert_eq!(build["blockedBy"][0]["target"]["kind"], "note");
    assert_eq!(build["priority"], json!({"rank": 0, "label": "High"}));
    assert_eq!(build["start"]["time"], Value::Null);
    let launch = item(&plan, "Launch plan");
    assert_eq!(launch["progress"]["childNotes"], 4);
    assert!(launch["uri"].as_str().unwrap().starts_with("kanso://note/"));
    assert_eq!(item(&plan, "Beta")["milestone"], true);
    assert_eq!(item(&plan, "Beta")["parent"], launch["noteId"]);

    // The bare ID reads the same notebook, and an unknown notebook doesn't.
    let bare = book.strip_prefix("book:").unwrap();
    let (_, again) = get(&app.router, &format!("/books/{bare}/plan?children=true")).await;
    assert_eq!(again, plan);
    let (status, _) = get(&app.router, "/books/book:nope/plan").await;
    assert_eq!(status, StatusCode::NOT_FOUND);
    let (status, body) = get(&app.router, &format!("/books/{book}/plan?children=maybe")).await;
    assert_eq!(status, StatusCode::BAD_REQUEST, "{body}");
    let (status, _) = get(&app.router, &format!("/books/{book}/plan?depth=2")).await;
    assert_eq!(status, StatusCode::BAD_REQUEST);
}

#[tokio::test]
async fn the_tool_answers_the_same_plan_and_children_are_asked_for() {
    let app = app();
    let made = projects(&app).await;
    let book = made["id"].as_str().unwrap();
    let (_, rest) = get(&app.router, &format!("/books/{book}/plan")).await;
    let plan = tool_json(&tool(&app.router, "kanso-read-plan", json!({ "book": book })).await);
    assert_eq!(plan, rest);

    // A notebook inside is read only when asked for.
    put_book(&app, "book:inner");
    app.store
        .put(
            DocType::Book,
            json!({"_id": "book:inner", "name": "Inner", "parentBookId": book}),
            Put::Merge,
            Origin::Sync,
        )
        .unwrap();
    put_note(&app, "note:in", "Inner note", "x", "book:inner");
    let without = tool_json(&tool(&app.router, "kanso-read-plan", json!({ "book": book })).await);
    let with = tool_json(
        &tool(
            &app.router,
            "kanso-read-plan",
            json!({ "book": book, "children": true }),
        )
        .await,
    );
    assert_eq!(without["items"].as_array().unwrap().len(), 5);
    assert_eq!(with["items"].as_array().unwrap().len(), 6);
    assert!(fails(&app.router, "kanso-read-plan", json!({})).await);
    assert!(
        fails(
            &app.router,
            "kanso-read-plan",
            json!({ "book": "book:nope" })
        )
        .await
    );
}

#[tokio::test]
async fn a_key_sees_only_its_notebooks_and_a_link_out_is_not_shared() {
    let app = app();
    put_book(&app, "book:mine");
    put_book(&app, "book:theirs");
    for book in ["book:mine", "book:theirs"] {
        app.store
            .set_notebook_properties(
                book,
                &[kanso_core::schema::PropertyDef {
                    key: "blocked-by".into(),
                    kind: kanso_core::schema::PropertyType::List,
                    options: Vec::new(),
                }],
                Origin::Sync,
            )
            .unwrap();
    }
    put_note(
        &app,
        "note:mine",
        "Mine",
        "---\nblocked-by: [\"[[Secret plan]]\"]\n---\n",
        "book:mine",
    );
    put_note(
        &app,
        "note:theirs",
        "Secret plan",
        "---\n---\n",
        "book:theirs",
    );
    let scoped = app
        .keys
        .mint(NewKey {
            name: "Scoped".into(),
            client: "other".into(),
            access: KeyAccess::Read,
            books: Some(vec!["book:mine".into()]),
        })
        .unwrap()
        .key;
    let scoped = scoped.as_str();

    let (status, plan) = as_key(&app.router, scoped, "/books/book:mine/plan").await;
    assert_eq!(status, StatusCode::OK, "{plan}");
    let mine = item(&plan, "Mine");
    assert_eq!(mine["blocked"], true);
    assert_eq!(mine["blockedBy"][0]["target"], json!({"kind": "notShared"}));
    assert_eq!(mine["blockedBy"][0]["title"], "A note you can't see");
    assert!(!plan.to_string().contains("Secret plan"), "{plan}");
    assert!(!plan.to_string().contains("note:theirs"), "{plan}");
    // The other notebook is not found, as every other read says.
    let (status, _) = as_key(&app.router, scoped, "/books/book:theirs/plan").await;
    assert_eq!(status, StatusCode::NOT_FOUND);
    let result = tool_as(
        &app.router,
        scoped,
        "kanso-read-plan",
        json!({ "book": "book:theirs" }),
    )
    .await;
    assert_eq!(result["isError"], true);
    assert!(!result.to_string().contains("Secret plan"), "{result}");
    let result = tool_as(
        &app.router,
        scoped,
        "kanso-read-plan",
        json!({ "book": "book:mine" }),
    )
    .await;
    assert_ne!(result["isError"], true, "{result}");
    // An unscoped key reads both and the link names the note.
    let (_, all) = get(&app.router, "/books/book:mine/plan").await;
    assert_eq!(item(&all, "Mine")["blockedBy"][0]["title"], "Secret plan");
}

#[tokio::test]
async fn a_locked_note_is_not_in_the_plan_or_named() {
    let app = app();
    let made = projects(&app).await;
    let book = made["id"].as_str().unwrap();
    put_note(
        &app,
        "note:wait",
        "Waiting",
        "---\nblocked-by: [\"[[Sealed one]]\"]\n---\n",
        book,
    );
    put_note(&app, "note:sealed", "Sealed one", "x", book);
    let mut sealed = app.store.get_api("note:sealed", None, false).unwrap();
    sealed["body"] = "".into();
    sealed["kansoLock"] =
        json!({"v": 1, "salt": "c2FsdA", "m": 64, "t": 1, "p": 1, "data": "sealed"});
    app.store.lock_note(sealed).unwrap();
    let (_, plan) = get(&app.router, &format!("/books/{book}/plan")).await;
    assert!(!plan.to_string().contains("Sealed one"), "{plan}");
    assert!(!plan.to_string().contains("note:sealed"), "{plan}");
    let waiting = item(&plan, "Waiting");
    assert_eq!(
        waiting["blockedBy"][0]["target"],
        json!({"kind": "notShared"})
    );
    assert_eq!(waiting["blocked"], true);
}

#[tokio::test]
async fn tasks_list_and_filter_by_priority() {
    let app = app();
    put_book(&app, "book:t");
    put_note(
        &app,
        "note:t",
        "Tasks",
        "- [ ] Ship !high @2026-12-20\n- [ ] Tidy !LOW\n- [ ] Plain\n",
        "book:t",
    );
    let listed = tool_json(&tool(&app.router, "kanso-list-tasks", json!({})).await);
    let by_text = |needle: &str| {
        listed
            .as_array()
            .unwrap()
            .iter()
            .find(|t| t["text"].as_str().unwrap().contains(needle))
            .unwrap()
            .clone()
    };
    assert_eq!(by_text("Ship")["priority"], "high");
    assert_eq!(by_text("Tidy")["priority"], "low");
    assert_eq!(by_text("Plain")["priority"], Value::Null);
    let high = tool_json(&tool(&app.router, "kanso-list-tasks", json!({"priority": "high"})).await);
    assert_eq!(high.as_array().unwrap().len(), 1);
    assert_eq!(high[0]["text"], "Ship !high @2026-12-20");
    assert!(
        fails(
            &app.router,
            "kanso-list-tasks",
            json!({"priority": "urgent"})
        )
        .await
    );
}

#[tokio::test]
async fn a_task_is_added_with_its_priority_before_its_date() {
    let app = app();
    put_book(&app, "book:t");
    put_note(&app, "note:t", "Tasks", "Intro\n", "book:t");
    let added = tool_json(
        &tool(
            &app.router,
            "kanso-add-task",
            json!({"text": "call Sam 2026-12-30", "noteId": "note:t", "priority": "high"}),
        )
        .await,
    );
    let line = added["task"].as_str().unwrap();
    assert!(
        line.starts_with("- [ ] call Sam !high @2026-12-30"),
        "{line}"
    );
    let body = app.store.note("note:t").unwrap().unwrap().body;
    assert!(body.contains("- [ ] call Sam !high @2026-12-30"), "{body}");
    // One in the words is replaced, not added twice.
    let again = tool_json(
        &tool(
            &app.router,
            "kanso-add-task",
            json!({"text": "plan !low the trip", "noteId": "note:t", "priority": "medium"}),
        )
        .await,
    );
    assert_eq!(again["task"], "- [ ] plan !medium the trip");
    let none = tool_json(
        &tool(
            &app.router,
            "kanso-add-task",
            json!({"text": "water plants", "noteId": "note:t"}),
        )
        .await,
    );
    assert_eq!(none["task"], "- [ ] water plants");
    assert!(
        fails(
            &app.router,
            "kanso-add-task",
            json!({"text": "x", "noteId": "note:t", "priority": "soon"}),
        )
        .await
    );
}
