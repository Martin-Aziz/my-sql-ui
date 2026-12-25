#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use serde::Serialize;
use std::io::Write;
use std::process::{Command, Stdio};
use std::thread;
use std::time::Instant;
mod practice;

#[derive(Serialize)]
struct ResultSet {
    columns: Vec<String>,
    rows: Vec<Vec<Option<String>>>,
}

#[derive(Serialize)]
struct QueryResult {
    results: Vec<ResultSet>,
    error: String,
    notice: String,
    elapsed: u128,
    current_database: Option<String>,
    statements: Vec<StatementOutput>,
}

#[derive(Serialize)]
struct StatementOutput {
    sql: String,
    result_start: usize,
    result_count: usize,
    error: String,
}

fn failure(message: impl Into<String>) -> QueryResult {
    QueryResult { results: vec![], error: message.into(), notice: String::new(), elapsed: 0, current_database: None, statements: vec![] }
}

fn run_mysql(sql: String, database: Option<String>) -> QueryResult {
    run_mysql_detailed(sql, database, false)
}

fn parse_results(xml: &str) -> Result<Vec<ResultSet>, String> {
    let mut xml = xml.trim().to_owned();
    while let Some(start) = xml.find("<?xml") {
        if let Some(end) = xml[start..].find("?>") {
            xml.replace_range(start..start + end + 2, "");
        } else { break; }
    }
    let mut results = Vec::new();
    if xml.trim().is_empty() { return Ok(results); }
    let wrapped = format!("<results>{xml}</results>");
    let doc = roxmltree::Document::parse(&wrapped)
        .map_err(|e| format!("Could not read MySQL result: {e}"))?;
    for result in doc.root_element().children().filter(|n| n.has_tag_name("resultset")) {
        let mut columns = Vec::new();
        let mut rows = Vec::new();
        for row in result.children().filter(|n| n.has_tag_name("row")) {
            let mut values = Vec::new();
            for field in row.children().filter(|n| n.has_tag_name("field")) {
                if rows.is_empty() { columns.push(field.attribute("name").unwrap_or("").to_owned()); }
                let nil = field.attribute(("http://www.w3.org/2001/XMLSchema-instance", "nil")) == Some("true");
                values.push(if nil { None } else { Some(field.text().unwrap_or("").to_owned()) });
            }
            rows.push(values);
        }
        results.push(ResultSet { columns, rows });
    }
    Ok(results)
}

fn run_mysql_detailed(sql: String, database: Option<String>, detailed: bool) -> QueryResult {
    let started = Instant::now();
    let client = std::env::var("MYSQL_BIN").unwrap_or_else(|_| "/usr/local/mysql/bin/mysql".into());
    let login = std::env::var("MYSQL_LOGIN_PATH").unwrap_or_else(|_| "local-practice".into());
    let mut command = Command::new(client);
    command.args([format!("--login-path={login}"), "--batch".into(), "--xml".into(),
        "--binary-mode".into(), "--local-infile=0".into(),
        "--default-character-set=utf8mb4".into(), "--connect-timeout=5".into()]);
    if detailed { command.arg("--verbose"); }
    if let Some(db) = database.filter(|s| !s.is_empty()) {
        command.arg(format!("--database={db}"));
    }
    let mut child = match command.stdin(Stdio::piped()).stdout(Stdio::piped()).stderr(Stdio::piped()).spawn() {
        Ok(child) => child,
        Err(e) => return failure(format!("Could not start MySQL client: {e}. Check /usr/local/mysql/bin/mysql.")),
    };
    let mut stdin = child.stdin.take().expect("piped stdin");
    let writer = thread::spawn(move || {
        let _ = stdin.write_all(sql.as_bytes());
        // Read the active schema in the same connection so USE survives the next run.
        let _ = stdin.write_all(b"\n;\nSELECT DATABASE() AS `__mysql_ui_active_database_7f39` ;\n");
    });
    let output = match child.wait_with_output() {
        Ok(output) => output,
        Err(e) => return failure(format!("Could not read MySQL output: {e}")),
    };
    let _ = writer.join();
    let stdout = String::from_utf8_lossy(&output.stdout);
    let mut results = Vec::new();
    let mut statements = Vec::new();
    let stderr = String::from_utf8_lossy(&output.stderr).trim().to_owned();
    if detailed {
        // The MySQL client prints each statement before its XML result.
        let parts: Vec<&str> = stdout.split("--------------\n").collect();
        for pair in parts[1..].chunks_exact(2) {
            let statement = pair[0].trim();
            let body = pair[1];
            let parsed = match parse_results(body) { Ok(r) => r, Err(e) => return failure(e) };
            if statement.contains("__mysql_ui_active_database_7f39") && statement.to_uppercase().starts_with("SELECT DATABASE()") {
                results.extend(parsed);
                continue;
            }
            let start = results.len();
            let count = parsed.len();
            results.extend(parsed);
            if !statement.is_empty() {
                statements.push(StatementOutput { sql: statement.to_owned(), result_start: start, result_count: count, error: String::new() });
            }
        }
        if !output.status.success() {
            if let Some(last) = statements.last_mut() { last.error = stderr.clone(); }
        }
    } else {
        results = match parse_results(&stdout) { Ok(r) => r, Err(e) => return failure(e) };
    }
    let mut current_database = None;
    if results.last().and_then(|r| r.columns.first()).map(String::as_str) == Some("__mysql_ui_active_database_7f39") {
        if let Some(result) = results.pop() {
            current_database = result.rows.first().and_then(|row| row.first()).cloned().flatten();
        }
    }
    QueryResult {
        results,
        error: if output.status.success() { String::new() } else { stderr.clone() },
        notice: if output.status.success() { stderr } else { String::new() },
        elapsed: started.elapsed().as_millis(),
        current_database,
        statements,
    }
}

#[tauri::command]
async fn execute_sql(sql: String, database: Option<String>) -> Result<QueryResult, String> {
    if sql.len() > 1_000_000 { return Err("Query is too large.".into()); }
    tauri::async_runtime::spawn_blocking(move || run_mysql_detailed(sql, database, true))
        .await.map_err(|e| e.to_string())
}

#[tauri::command]
async fn install_practice(name: String) -> Result<QueryResult, String> {
    let script = practice::script(&name).ok_or("Unknown practice database")?;
    // CREATE DATABASE deliberately fails if the name already exists.
    tauri::async_runtime::spawn_blocking(move || run_mysql(script.to_owned(), None))
        .await.map_err(|e| e.to_string())
}

#[tauri::command]
async fn migrate_practice(name: String) -> Result<QueryResult, String> {
    let script = practice::migration(&name).ok_or("Unknown practice database")?;
    let table = practice::added_table(&name).ok_or("Unknown practice table")?;
    tauri::async_runtime::spawn_blocking(move || {
        let check = run_mysql(format!(
            "SELECT COUNT(*) AS n FROM information_schema.tables WHERE table_schema = '{name}' AND table_name = '{table}';"
        ), None);
        if !check.error.is_empty() { return check; }
        if check.results.first().and_then(|r| r.rows.first()).and_then(|r| r.first())
            .and_then(|v| v.as_deref()) != Some("0") {
            return failure("The practice table already exists. No changes were made.");
        }
        run_mysql(script.to_owned(), None)
    }).await.map_err(|e| e.to_string())
}

#[tauri::command]
async fn enrich_practice(name: String) -> Result<QueryResult, String> {
    let (table, script) = practice::enrichment(&name).ok_or("Unknown practice database")?;
    tauri::async_runtime::spawn_blocking(move || {
        let check = run_mysql(format!(
            "SELECT COUNT(*) AS n FROM `{name}`.`{table}` WHERE name = 'Mara Vogel' AND joined_on = '2025-07-02';"
        ), None);
        if !check.error.is_empty() { return check; }
        if check.results.first().and_then(|r| r.rows.first()).and_then(|r| r.first())
            .and_then(|v| v.as_deref()) != Some("0") {
            return failure("Additional sample rows are already present. No changes were made.");
        }
        run_mysql(script.to_owned(), None)
    }).await.map_err(|e| e.to_string())
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![execute_sql, install_practice, migrate_practice, enrich_practice])
        .run(tauri::generate_context!())
        .expect("error running My SQL UI");
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::{SystemTime, UNIX_EPOCH};

    struct TemporaryDatabase(String);
    impl Drop for TemporaryDatabase {
        fn drop(&mut self) {
            let result = run_mysql(format!("DROP DATABASE IF EXISTS `{}`;", self.0), None);
            if !result.error.is_empty() { eprintln!("Cleanup failed for {}: {}", self.0, result.error); }
        }
    }

    fn checked(sql: String, db: Option<String>) -> QueryResult {
        let result = run_mysql(sql, db);
        assert!(result.error.is_empty(), "{}", result.error);
        result
    }

    #[test]
    fn statements_keep_their_own_results() {
        let result = run_mysql_detailed(
            "SET @practice_value = 7; SELECT @practice_value AS value_one; SELECT 2 AS value_two;".into(),
            None, true
        );
        assert!(result.error.is_empty(), "{}", result.error);
        assert_eq!(result.statements.len(), 3);
        assert_eq!(result.statements[0].result_count, 0);
        assert_eq!(result.statements[1].result_start, 0);
        assert_eq!(result.statements[2].result_start, 1);
        assert_eq!(result.results[0].rows[0][0].as_deref(), Some("7"));
        assert_eq!(result.results[1].rows[0][0].as_deref(), Some("2"));
    }

    #[test]
    fn statement_error_keeps_prior_results() {
        let result = run_mysql_detailed(
            "SELECT 1 AS ok; SELECT missing_column; SELECT 3;".into(), None, true
        );
        assert!(!result.error.is_empty());
        assert_eq!(result.statements.len(), 2);
        assert!(result.statements[1].error.contains("ERROR"));
        assert_eq!(result.results[0].rows[0][0].as_deref(), Some("1"));
    }

    #[test]
    fn practice_database_lifecycle() {
        let unique = SystemTime::now().duration_since(UNIX_EPOCH).unwrap().as_nanos();
        let name = format!("ui_check_{}_{}", std::process::id(), unique);
        checked(format!("CREATE DATABASE `{name}`;"), None);
        let _cleanup = TemporaryDatabase(name.clone());
        let used = checked(format!("USE `{name}`;"), None);
        assert_eq!(used.current_database.as_deref(), Some(name.as_str()));
        let db = || Some(name.clone());
        checked("CREATE TABLE students (id INT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(100), age INT NULL);".into(), db());
        checked("INSERT INTO students(name, age) VALUES ('Ada & <Grace>', 21), ('李', NULL);".into(), db());
        let selected = checked("SELECT name, age FROM students ORDER BY id;".into(), db());
        assert_eq!(selected.results[0].rows[0][0].as_deref(), Some("Ada & <Grace>"));
        assert_eq!(selected.results[0].rows[1][0].as_deref(), Some("李"));
        assert_eq!(selected.results[0].rows[1][1], None);
        checked("ALTER TABLE students ADD COLUMN active BOOLEAN DEFAULT TRUE;".into(), db());
        checked("UPDATE students SET age = 22 WHERE id = 1;".into(), db());
        let multiple = checked("SELECT age FROM students WHERE id = 1; SELECT COUNT(*) AS n FROM students;".into(), db());
        assert_eq!(multiple.results.len(), 2);
        assert_eq!(multiple.results[0].rows[0][0].as_deref(), Some("22"));
        assert_eq!(multiple.results[1].rows[0][0].as_deref(), Some("2"));
        checked("DELETE FROM students WHERE id = 2;".into(), db());
        checked("DROP TABLE students;".into(), db());
        let invalid = run_mysql("SELECT * FROM missing_table;".into(), db());
        assert!(!invalid.error.is_empty());
    }
}
