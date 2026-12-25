# Martin’s SQL Practice Software

A local macOS SQL desktop workspace built with Rust and Tauri 2.

## Use

Open `dist/Martin’s SQL Practice Software.app` and click **Connect to MySQL**. The app uses the existing MySQL client at `/usr/local/mysql/bin/mysql` and the saved `local-practice` login path. MySQL Server must be running.

Click **Disconnect** to stop using MySQL from the app. Each request uses a short-lived client connection. The MySQL server is managed separately and can continue running after disconnection. Stopping the server requires using its service controls.

The query workspace retains the last 30 runs for the current app session. Expand a run to see its SQL and results, or use **Load SQL** to bring it back into the editor. **Clear results** removes the session’s results. Recent SQL text is saved separately.

The editor shows contextual syntax hints while you type. Open **Syntax guide** for an example of the current SQL clause. These hints are suggestions and do not replace MySQL’s validation.

Query results show each executed SQL statement beside its status and returned rows. The editor highlights SQL keywords, strings, numbers, comments and quoted identifiers. MySQL stops at the first error in a batch, and the results show the statements completed before that error.

The SQL editor stays docked below the workspace. Open any table in the sidebar to see its rows above the editor. Run a query to switch the upper pane to its results, then use **Table** to return to the preview. Drag the divider to resize the editor, or focus it and use the arrow keys. The editor height is saved locally.

Expand a database in the sidebar to browse its tables, create a table, or drop the database. Open a table to browse and sort its rows, add or edit rows, delete selected rows, or build a join query. Editing and deleting rows require a primary key. Drop and delete actions ask for confirmation.

The SQL editor highlights SQL tokens. Run the entire editor or a selected portion with **Run query** or Command/Control + Enter. Recent queries are stored in the app's local webview storage.

Each run opens a new MySQL client connection. The app remembers the selected database, including changes made with `USE`. Run statements that share a transaction or session setting together.

## Practice library

Connect and open **Practice library** to browse 15 fictional datasets. Each contains seven related tables with primary keys, foreign keys and sample rows. Open tables to sort and edit rows, or open one of seven exercises with example SQL. Topics include joins across three to five tables, missing matches with LEFT JOIN, grouping, aggregate functions and sorting.

The datasets cover university, company HR, work projects, retail, library, logistics, hotel, restaurant, clinic, sports, public administration, manufacturing, accounting, events and public transport. Database names start with `dm_`.

The library can install missing databases into the connected MySQL server. Installation never overwrites an existing database. If an installation fails partway through, inspect the partially created database before removing it and retrying. Existing databases with the same name are left alone.

For databases installed before the seventh table was added, use **Add join table** on the corresponding library card. The migration creates the new table and fills it from existing records. It leaves existing tables alone and stops if the new table already exists. Migration scripts are in `practice/migrations/`.

The current datasets also include additional linked sample rows for sorting, filtering, grouping and multi-table joins. Existing installations can use **Add sample rows** on each card. This inserts fictional rows in a transaction and checks for a sample marker to avoid adding them twice. Existing rows are preserved. The scripts are in `practice/enrichment/`.

The SQL scripts are in `practice/`. Run `python3 practice/generate.py` to regenerate the scripts, catalog and Rust script map from the fictional scenarios. The examples follow common database management topics and are not official course materials.

## Develop

Install Rust, Xcode tools, and the Tauri CLI. From this folder, run `cargo tauri dev` for development or `cargo tauri build --bundles app` for a release bundle under `src-tauri/target/release/bundle/macos/`.

The database lifecycle test uses a uniquely named temporary database and removes it afterward. Run `cargo test --release` from `src-tauri` with the local MySQL server available.

Set `MYSQL_BIN` or `MYSQL_LOGIN_PATH` when launching the executable to use a different client or login path.
