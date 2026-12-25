# My SQL UI

A local macOS SQL desktop workspace built with Rust and Tauri 2.

## Use

Open `dist/My SQL UI.app` and click **Connect to MySQL**. The app uses the existing MySQL client at `/usr/local/mysql/bin/mysql` and the saved `local-practice` login path. MySQL Server must be running.

Expand a database in the sidebar to browse its tables, create a table, or drop the database. Open a table to browse and sort its rows, add or edit rows, delete selected rows, or build a join query. Editing and deleting rows require a primary key. Drop and delete actions ask for confirmation.

The SQL editor highlights SQL tokens. Run the entire editor or a selected portion with **Run query** or Command/Control + Enter. Recent queries are stored in the app's local webview storage.

Each run opens a new MySQL client connection. The app remembers the selected database, including changes made with `USE`. Run statements that share a transaction or session setting together.

## Develop

Install Rust, Xcode tools, and the Tauri CLI. From this folder, run `cargo tauri dev` for development or `cargo tauri build --bundles app` for a release bundle under `src-tauri/target/release/bundle/macos/`.

The database lifecycle test uses a uniquely named temporary database and removes it afterward. Run `cargo test --release` from `src-tauri` with the local MySQL server available.

Set `MYSQL_BIN` or `MYSQL_LOGIN_PATH` when launching the executable to use a different client or login path.
