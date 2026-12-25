const $ = id => document.getElementById(id);
const el = (tag, text, cls) => {
  const node = document.createElement(tag);
  if (text !== undefined) node.textContent = text;
  if (cls) node.className = cls;
  return node;
};
const ident = s => String.fromCharCode(96) + String(s).replaceAll(String.fromCharCode(96), String.fromCharCode(96, 96)) + String.fromCharCode(96);
const literal = value => value === null ? 'NULL' : "CONVERT(X'" + Array.from(new TextEncoder().encode(String(value)), b => b.toString(16).padStart(2, '0')).join('') + "' USING utf8mb4)";
let connected = false, busy = false, database = '', table = '', columns = [], rows = [];
let sortColumn = '', sortDir = 'ASC', offset = 0, selected = new Set(), view = 'query';
let preview = null;
const pageSize = 100;
const expanded = new Set();
let history = [];
try { history = JSON.parse(localStorage.getItem('mysql-ui-history') || localStorage.getItem('sql-studio-history') || '[]'); } catch (_) {}

async function sql(text, db = '') {
  const result = await window.__TAURI__.core.invoke('execute_sql', {sql: text, database: db || null});
  if (result.error) throw new Error(result.error);
  return result;
}
function setConnected(on, detail) {
  connected = on;
  $('dot').classList.toggle('online', on);
  $('status').classList.toggle('online', on);
  $('status').textContent = on ? 'Connected' : 'Disconnected';
  $('connection-detail').textContent = detail;
  $('connect').textContent = on ? 'Disconnect' : 'Connect to MySQL';
  $('run').disabled = !on || busy;
}
function errorIn(target, error) {
  $(target).replaceChildren(el('div', error.message || String(error), 'error'));
}
function showView(which) {
  view = which;
  $('query-view').hidden = which !== 'query';
  $('table-view').hidden = which !== 'table';
  $('library-view').hidden = which !== 'library';
  $('pane-tabs').hidden = which === 'library';
  $('editor-dock').hidden = which === 'library';
  $('dock-resizer').hidden = which === 'library';
  $('preview-tab').hidden = !preview;
  $('preview-tab').textContent = preview ? 'Table · ' + preview.name : 'Table preview';
  $('results-tab').classList.toggle('active', which === 'query');
  $('preview-tab').classList.toggle('active', which === 'table');
  $('results-tab').setAttribute('aria-current', which === 'query' ? 'page' : 'false');
  $('preview-tab').setAttribute('aria-current', which === 'table' ? 'page' : 'false');
  $('new-query').classList.toggle('active', which === 'query');
  $('practice-library').classList.toggle('active', which === 'library');
  $('crumb').textContent = which === 'query' ? 'Query' : which === 'library' ? 'Practice library' : database + ' / ' + table;
}
function setEditor(text) {
  showView('query');
  $('editor').value = text;
  $('editor').setSelectionRange(0, 0);
  highlight();
  $('editor').focus();
}

const keywords = new Set(('ADD ALL ALTER AND AS ASC BEGIN BETWEEN BY CALL CASE CHECK COLUMN COMMIT CONSTRAINT CREATE CROSS DATABASE DATABASES DEFAULT DELETE DESC DISTINCT DROP ELSE END EXISTS EXPLAIN FALSE FOREIGN FROM FULL GRANT GROUP HAVING IF IN INDEX INNER INSERT INTO IS JOIN KEY LEFT LIKE LIMIT NOT NULL OFFSET ON OR ORDER OUTER PRIMARY REFERENCES RENAME REPLACE RIGHT ROLLBACK SELECT SET SHOW START TABLE THEN TRUE UNION UNIQUE UPDATE USE USING VALUES VIEW WHEN WHERE WITH COUNT SUM AVG MIN MAX VARCHAR INT INTEGER BIGINT TEXT DATE DATETIME TIMESTAMP DECIMAL BOOLEAN AUTO_INCREMENT ENGINE DEFAULTS').split(' '));
function highlighted(text) {
  const tokens = text.match(/--[^\n]*|#[^\n]*|\/\*[\s\S]*?\*\/|'(?:\\.|''|[^'\\])*'|"(?:\\.|""|[^"\\])*"|\x60(?:\x60\x60|[^\x60])*\x60|\b\d+(?:\.\d+)?\b|[A-Za-z_][A-Za-z_0-9$]*|[\s\S]/g) || [];
  const fragment = document.createDocumentFragment();
  for (const token of tokens) {
    let cls = '';
    if (/^(--|#|\/\*)/.test(token)) cls = 'sql-comment';
    else if (/^['"]/.test(token)) cls = 'sql-string';
    else if (/^\x60/.test(token)) cls = 'sql-id';
    else if (/^\d/.test(token)) cls = 'sql-number';
    else if (keywords.has(token.toUpperCase())) cls = 'sql-key';
    fragment.append(cls ? el('span', token, cls) : document.createTextNode(token));
  }
  return fragment;
}
const syntaxGuide = {
  SELECT: ['SELECT column FROM table;', 'Choose columns to return. Use * for all columns.'],
  FROM: ['SELECT * FROM table;', 'Name the table after FROM.'],
  JOIN: ['SELECT a.id FROM a JOIN b ON a.id = b.a_id;', 'Use ON to describe how the tables match.'],
  WHERE: ['SELECT * FROM table WHERE column = value;', 'Add a condition after WHERE.'],
  GROUP: ['SELECT department, COUNT(*) FROM staff GROUP BY department;', 'Group rows by the columns in GROUP BY.'],
  HAVING: ['SELECT dept, COUNT(*) FROM staff GROUP BY dept HAVING COUNT(*) > 1;', 'Filter groups with HAVING.'],
  ORDER: ['SELECT * FROM table ORDER BY column DESC;', 'Sort rows with ORDER BY and ASC or DESC.'],
  INSERT: ['INSERT INTO table (column) VALUES (value);', 'Insert rows with INSERT INTO and VALUES.'],
  UPDATE: ['UPDATE table SET column = value WHERE id = 1;', 'Set column values and use WHERE to limit changes.'],
  DELETE: ['DELETE FROM table WHERE id = 1;', 'Use WHERE to limit which rows are deleted.'],
  CREATE: ['CREATE TABLE example (id INT PRIMARY KEY);', 'Define columns and their types in parentheses.'],
  ALTER: ['ALTER TABLE example ADD COLUMN name VARCHAR(100);', 'Change an existing table with ALTER TABLE.'],
  DROP: ['DROP TABLE example;', 'DROP permanently removes the named object.'],
  USE: ['USE database_name;', 'Select a database for this run.'],
  LIMIT: ['SELECT * FROM table LIMIT 10;', 'Limit the number of returned rows.'],
  DISTINCT: ['SELECT DISTINCT column FROM table;', 'Return unique values with DISTINCT.']
};
function currentHint() {
  const editor = $('editor');
  const before = editor.value.slice(0, editor.selectionStart);
  const statement = before.split(';').at(-1).replace(/--[^\n]*|#[^\n]*|\/\*[\s\S]*?\*\//g, '').trim();
  const clean = statement.replace(/'(?:\\.|''|[^'\\])*'|"(?:\\.|""|[^"\\])*"|`(?:``|[^`])*`/g, ' value ');
  const words = clean.toUpperCase().match(/[A-Z_]+/g) || [];
  const first = words[0];
  const incomplete = [
    [/^SELECT\s*$/i, 'Add a column or * after SELECT.', 'SELECT'],
    [/^SELECT\s+(?:DISTINCT\s+)?\*\s*$/i, 'Add FROM and a table name to select all columns.', 'FROM'],
    [/\bSET\s*$/i, 'Add a column and value, such as SET name = value.', 'UPDATE'],
    [/\bINTO\s*$/i, 'Add the destination table after INTO.', 'INSERT'],
    [/\bVALUES\s*$/i, 'Add a parenthesized row after VALUES.', 'INSERT'],
    [/\bON\s*$/i, 'Add a condition matching the joined tables.', 'JOIN'],
    [/^SELECT\s+(?:DISTINCT\s+)?FROM\b/i, 'Add a column or * before FROM.', 'SELECT'],
    [/\bFROM\s*$/i, 'Add a table name after FROM.', 'FROM'],
    [/\bWHERE\s*$/i, 'Add a condition after WHERE.', 'WHERE'],
    [/\bJOIN\s+\w+\s+ON\s*$/i, 'Add a matching condition after ON.', 'JOIN'],
    [/\b(?:ORDER|GROUP)\s*$/i, 'Add BY and a column name.', words.includes('ORDER') ? 'ORDER' : 'GROUP'],
    [/\b(?:ORDER|GROUP)\s+BY\s*$/i, 'Add a column after BY.', words.includes('ORDER') ? 'ORDER' : 'GROUP'],
    [/^INSERT\s*$/i, 'Add INTO, a table name, and VALUES.', 'INSERT'],
    [/^UPDATE(?:\s+\w+)?\s*$/i, 'Add a table and SET column = value.', 'UPDATE'],
    [/^DELETE(?:\s+FROM)?\s*$/i, 'Add FROM and a table name.', 'DELETE']
  ];
  for (const [pattern, message, key] of incomplete) if (pattern.test(clean)) return [message, key];
  if ((first === 'UPDATE' || first === 'DELETE') && !words.includes('WHERE')) {
    return ['Without WHERE, this can change every row in the table.', first];
  }
  const last = words.findLast(w => syntaxGuide[w]);
  const key = last || (syntaxGuide[first] ? first : 'SELECT');
  return [statement ? syntaxGuide[key][1] : 'Start with SELECT to explore a table.', key];
}
function updateHint() {
  const [message, key] = currentHint();
  $('hint-text').textContent = message;
  $('hint-text').title = syntaxGuide[key][0];
  $('sql-help').replaceChildren(el('strong', key + ' syntax'), el('code', syntaxGuide[key][0]));
}
$('help-toggle').addEventListener('click', () => {
  const open = $('sql-help').hidden;
  $('sql-help').hidden = !open;
  $('help-toggle').setAttribute('aria-expanded', String(open));
});
$('editor').addEventListener('click', updateHint);
$('editor').addEventListener('keyup', updateHint);
function highlight() {
  const text = $('editor').value;
  $('highlight').replaceChildren(highlighted(text), document.createTextNode('\n'));
  $('lines').textContent = Array.from({length: text.split('\n').length}, (_, i) => i + 1).join('\n');
  updateHint();
  syncScroll();
}
function syncScroll() {
  $('highlight').scrollTop = $('editor').scrollTop;
  $('highlight').scrollLeft = $('editor').scrollLeft;
  $('lines').scrollTop = $('editor').scrollTop;
}
$('editor').addEventListener('input', highlight);
$('editor').addEventListener('scroll', syncScroll);

function option(value, label = value) { return new Option(label, value); }
function objects(result) {
  return (result.results[0]?.rows || []).map(row => Object.fromEntries(result.results[0].columns.map((c, i) => [c, row[i]])));
}
async function tableNames(db) {
  const data = await sql('SHOW TABLES;', db);
  return (data.results[0]?.rows || []).map(row => row[0]);
}
async function tableColumns(db, name) {
  return objects(await sql('SHOW FULL COLUMNS FROM ' + ident(name) + ';', db));
}
async function refreshSchemas(preferred = database) {
  const data = await sql('SHOW DATABASES;');
  if (!connected) return;
  const names = (data.results[0]?.rows || []).map(row => row[0]);
  database = names.includes(preferred) ? preferred : '';
  $('database').replaceChildren(option('', 'None selected'), ...names.map(n => option(n)));
  $('database').value = database;
  $('schemas').replaceChildren();
  for (const name of names) {
    const group = el('div');
    const button = el('button', undefined, 'schema-button' + (database === name && view === 'query' ? ' selected' : ''));
    button.append(el('span', expanded.has(name) ? '▾' : '▸', 'glyph'), el('span', name));
    button.addEventListener('click', async () => {
      if (expanded.has(name)) expanded.delete(name); else expanded.add(name);
      database = name; $('database').value = name;
      if (view === 'table') showView('query');
      try { await refreshSchemas(name); } catch (e) { errorIn('output', e); }
    });
    group.append(button);
    if (expanded.has(name)) {
      const list = el('div', undefined, 'table-list');
      try {
        const tables = await tableNames(name);
        if (!tables.length) list.append(el('p', 'No tables', 'muted'));
        for (const t of tables) {
          const item = el('button', undefined, 'table-item' + (view === 'table' && database === name && table === t ? ' selected' : ''));
          item.append(el('span', '▤', 'glyph'), el('span', t));
          item.addEventListener('click', () => openTable(name, t));
          list.append(item);
        }
        const create = el('button', '＋ New table', 'table-item schema-action');
        create.addEventListener('click', () => {
          database = name; $('database').value = name;
          setEditor('CREATE TABLE ' + ident('new_table') + ' (\n  id INT PRIMARY KEY AUTO_INCREMENT\n);');
        });
        list.append(create);
        const drop = el('button', 'Drop database', 'table-item schema-action danger');
        drop.addEventListener('click', () => modal('Drop database',
          el('p', 'Permanently drop ' + name + ' and all its tables?'), 'Drop database', async () => {
            await sql('DROP DATABASE ' + ident(name) + ';');
            expanded.delete(name);
            if (preview?.db === name) preview = null;
            if (database === name) database = '';
            showView('query'); await refreshSchemas();
            $('output').replaceChildren(el('p', 'Database dropped.', 'success'));
          }, true));
        list.append(drop);
      } catch (e) { list.append(el('p', e.message, 'error')); }
      group.append(list);
    }
    $('schemas').append(group);
  }
}
$('connect').addEventListener('click', async () => {
  if (connected) {
    if (busy || installing) return;
    database = ''; table = ''; preview = null; columns = []; rows = [];
    expanded.clear(); installed.clear(); selected.clear();
    $('database').replaceChildren(option('', 'None selected'));
    $('schemas').replaceChildren(el('p', 'Connect to browse databases.', 'muted'));
    setConnected(false, 'Disconnected');
    showView('query');
    return;
  }
  $('connect').disabled = true;
  try {
    const data = await sql('SELECT VERSION();');
    setConnected(true, 'MySQL ' + data.results[0].rows[0][0]);
    await refreshSchemas();
  } catch (e) { setConnected(false, 'Connection failed'); showView('query'); errorIn('output', e); }
  finally { $('connect').disabled = false; }
});
$('refresh').addEventListener('click', async () => {
  if (!connected) return;
  try { await refreshSchemas(); } catch (e) { showView('query'); errorIn('output', e); }
});
$('database').addEventListener('change', () => { database = $('database').value; });
$('new-database').addEventListener('click', () => {
  if (!connected) { showView('query'); errorIn('output', new Error('Connect to MySQL first.')); return; }
  const input = el('input'); input.placeholder = 'Database name'; input.required = true;
  modal('Create database', field('Name', input), 'Create database', async () => {
    const name = input.value.trim();
    if (!name) throw new Error('Enter a database name.');
    await sql('CREATE DATABASE ' + ident(name) + ';');
    expanded.add(name); database = name; showView('query'); await refreshSchemas(name);
  });
});
$('new-query').addEventListener('click', () => { showView('query'); $('editor').focus(); });
$('results-tab').addEventListener('click', () => showView('query'));
$('preview-tab').addEventListener('click', () => { if (preview) openTable(preview.db, preview.name); });

let dockHeight = 180;
try { dockHeight = Number(localStorage.getItem('mysql-ui-dock-height')) || dockHeight; } catch (_) {}
function resizeDock(height, save = false) {
  const max = Math.max(100, Math.min(500, window.innerHeight * .48));
  dockHeight = Math.round(Math.max(100, Math.min(max, height)));
  document.documentElement.style.setProperty('--editor-height', dockHeight + 'px');
  $('dock-resizer').setAttribute('aria-valuenow', String(dockHeight));
  $('dock-resizer').setAttribute('aria-valuemax', String(Math.round(max)));
  if (save) { try { localStorage.setItem('mysql-ui-dock-height', String(dockHeight)); } catch (_) {} }
  syncScroll();
}
let dragStart = null;
$('dock-resizer').addEventListener('pointerdown', e => {
  if (e.button !== 0) return;
  dragStart = {y: e.clientY, height: dockHeight};
  $('dock-resizer').setPointerCapture(e.pointerId);
  document.body.classList.add('resizing-dock');
  e.preventDefault();
});
$('dock-resizer').addEventListener('pointermove', e => {
  if (dragStart) resizeDock(dragStart.height + dragStart.y - e.clientY);
});
function finishResize() {
  if (!dragStart) return;
  dragStart = null;
  document.body.classList.remove('resizing-dock');
  resizeDock(dockHeight, true);
}
$('dock-resizer').addEventListener('pointerup', finishResize);
$('dock-resizer').addEventListener('lostpointercapture', finishResize);
$('dock-resizer').addEventListener('keydown', e => {
  if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
    e.preventDefault(); resizeDock(dockHeight + (e.key === 'ArrowUp' ? 20 : -20), true);
  }
});
window.addEventListener('resize', () => resizeDock(dockHeight));
$('practice-library').addEventListener('click', () => { showView('library'); renderLibrary(); });
let installed = new Set(), installing = false;
async function installedNames() {
  const data = await sql('SHOW DATABASES;');
  installed = new Set((data.results[0]?.rows || []).map(r => r[0]));
}
async function installDataset(name) {
  const result = await window.__TAURI__.core.invoke('install_practice', {name});
  if (result.error) throw new Error(result.error);
}
async function installLibrary(names) {
  if (installing) return;
  if (!connected) { $('library-status').textContent = 'Connect to MySQL first.'; return; }
  installing = true; $('install-all').disabled = true;
  const errors = [];
  try {
    await installedNames();
    for (const name of names.filter(n => !installed.has(n))) {
      $('library-status').textContent = 'Installing ' + name + '…';
      try { await installDataset(name); installed.add(name); }
      catch (e) { errors.push(name + ': ' + e.message); }
    }
    await refreshSchemas();
    renderLibrary();
    if (errors.length) $('library-status').textContent = errors.join(' | ');
  } catch (e) { $('library-status').textContent = e.message; }
  finally { installing = false; $('install-all').disabled = false; }
}
async function renderLibrary() {
  if (connected) {
    try { await installedNames(); } catch (e) { $('library-status').textContent = e.message; return; }
  }
  $('library-status').textContent = connected ? practiceCatalog.filter(c => installed.has(c.database)).length + ' of ' + practiceCatalog.length + ' databases available' : 'Connect to MySQL to install datasets.';
  $('install-all').disabled = !connected || installing;
  const grid = $('library-grid'); grid.replaceChildren();
  for (const entry of practiceCatalog) {
    const card = el('article', undefined, 'library-card');
    card.append(el('h2', entry.title), el('p', entry.exercise), el('div', entry.tables.join(' · '), 'tables-list'));
    const actions = el('div', undefined, 'actions');
    const open = el('button', installed.has(entry.database) ? 'Open tables' : 'Install', 'button');
    open.disabled = !connected;
    open.addEventListener('click', async () => {
      if (!installed.has(entry.database)) { await installLibrary([entry.database]); return; }
      database = entry.database; expanded.add(database); showView('query');
      await refreshSchemas(database);
      await openTable(database, entry.tables[0]);
    });
    const example = el('button', 'View example SQL', 'plain');
    example.addEventListener('click', () => { database = installed.has(entry.database) ? entry.database : ''; setEditor('-- ' + entry.exercise + '\n' + entry.join); });
    const exercises = el('button', 'Exercises', 'plain');
    exercises.addEventListener('click', () => {
      const box = el('div'), list = el('select');
      entry.exercises.forEach((ex, i) => list.append(option(String(i), (i + 1) + '. ' + ex.question)));
      box.append(field('Choose an exercise', list));
      modal(entry.title + ' exercises', box, 'Open in editor', async () => {
        const ex = entry.exercises[Number(list.value)];
        database = installed.has(entry.database) ? entry.database : '';
        setEditor('-- ' + ex.question + '\n' + ex.sql);
      });
    });
    actions.append(open, example, exercises); card.append(actions); grid.append(card);
    if (connected && installed.has(entry.database)) {
      const update = el('button', 'Add join table', 'plain');
      update.addEventListener('click', async () => {
        update.disabled = true;
        try {
          const result = await window.__TAURI__.core.invoke('migrate_practice', {name: entry.database});
          $('library-status').textContent = result.error || 'Added table to ' + entry.database;
          if (!result.error) await refreshSchemas();
        } catch (e) { $('library-status').textContent = e.message; }
        finally { update.disabled = false; }
      });
      actions.append(update);
      const more = el('button', 'Add sample rows', 'plain');
      more.addEventListener('click', async () => {
        more.disabled = true;
        try {
          const result = await window.__TAURI__.core.invoke('enrich_practice', {name: entry.database});
          $('library-status').textContent = result.error || 'Added sample rows to ' + entry.database;
          if (!result.error) await refreshSchemas();
        } catch (e) { $('library-status').textContent = e.message; }
        finally { more.disabled = false; }
      });
      actions.append(more);
    }
  }
}
$('install-all').addEventListener('click', () => installLibrary(practiceCatalog.map(c => c.database)));
function resultTable(result) {
    const block = el('div', undefined, 'result-table');
    if (result.columns.length) {
      const t = el('table'), head = el('tr'), body = el('tbody'), thead = el('thead');
      result.columns.forEach(c => head.append(el('th', c)));
      thead.append(head); t.append(thead, body);
      for (const row of result.rows) {
        const tr = el('tr');
        row.forEach(v => tr.append(el('td', v === null ? 'NULL' : v, v === null ? 'null' : '')));
        body.append(tr);
      }
      block.append(t);
    }
    if (!result.rows.length) block.append(el('p', 'The query returned no rows.', 'empty'));
    return block;
}
function describeStatement(text, count) {
  const clean = text.replace(/^(?:\s*--[^\n]*\n|\s*#[^\n]*\n|\s*\/\*[\s\S]*?\*\/\s*)+/, '').trim();
  const verb = (clean.match(/^\w+/) || ['SQL'])[0].toUpperCase();
  const descriptions = {
    SELECT: 'Rows returned by the query', SHOW: 'Information returned by MySQL',
    WITH: 'Rows returned by the common table expression', EXPLAIN: 'MySQL execution plan',
    INSERT: 'Insert completed', UPDATE: 'Update completed', DELETE: 'Delete completed',
    CREATE: 'Database object created', ALTER: 'Database object altered', DROP: 'Database object dropped',
    USE: 'Active database selected', SET: 'Session setting applied', START: 'Transaction started',
    COMMIT: 'Transaction committed', ROLLBACK: 'Transaction rolled back'
  };
  return {verb, description: descriptions[verb] || (count ? 'Result returned by MySQL' : 'Statement completed')};
}
function renderResults(target, data) {
  const out = typeof target === 'string' ? $(target) : target; out.replaceChildren();
  const statements = data.statements || [];
  for (const [i, statement] of statements.entries()) {
    const card = el('article', undefined, 'statement-card');
    const info = describeStatement(statement.sql, statement.result_count);
    const head = el('div', undefined, 'statement-head');
    const title = el('div', undefined, 'statement-title');
    title.append(el('span', String(i + 1).padStart(2, '0'), 'statement-number'),
      el('strong', 'Query ' + (i + 1)), el('span', info.verb, 'verb-badge'));
    head.append(title, el('span', statement.error ? 'Failed' : 'Completed', statement.error ? 'result-state failed' : 'result-state'));
    const code = el('pre', undefined, 'statement-code');
    code.append(highlighted(statement.sql + (statement.sql.endsWith(';') ? '' : ';')));
    card.append(head, code);
    const body = el('div', undefined, 'statement-body');
    body.append(el('p', statement.error ? 'MySQL reported an error' : info.description, 'result-description'));
    if (statement.error) body.append(el('div', statement.error, 'error'));
    for (const result of data.results.slice(statement.result_start, statement.result_start + statement.result_count)) {
      body.append(el('p', result.rows.length + (result.rows.length === 1 ? ' row returned' : ' rows returned'), 'result-title'), resultTable(result));
    }
    card.append(body); out.append(card);
  }
  if (!statements.length && !data.error) out.append(el('p', 'No statements were returned.', 'empty'));
  if (data.error && !statements.some(s => s.error)) out.append(el('div', data.error, 'error'));
  if (data.notice) out.append(el('pre', data.notice, 'muted'));
}
let runHistory = [];
function renderRuns() {
  const out = $('output');
  out.replaceChildren();
  $('clear-runs').disabled = !runHistory.length;
  if (!runHistory.length) {
    out.append(el('p', 'Run a query to see its SQL and output here.', 'empty'));
    return;
  }
  runHistory.forEach((run, index) => {
    const entry = el('details', undefined, 'run-entry');
    entry.open = index === 0;
    const summary = el('summary');
    const label = el('div', undefined, 'run-label');
    label.append(el('strong', 'Run ' + run.number), el('span', run.time, 'muted'));
    summary.append(label, el('span', run.data.error ? 'Failed' : 'Completed', run.data.error ? 'result-state failed' : 'result-state'));
    entry.append(summary, el('div', run.text.replace(/\s+/g, ' '), 'run-preview'));
    const controls = el('div', undefined, 'run-controls');
    const load = el('button', 'Load SQL', 'button');
    load.title = 'Replace the editor contents with this run’s SQL';
    load.onclick = () => {
      if (connected && [...$('database').options].some(o => o.value === run.db)) {
        database = run.db; $('database').value = run.db;
      }
      setEditor(run.text);
    };
    controls.append(load, el('span', run.db ? 'Database · ' + run.db : 'No database selected', 'muted'));
    const results = el('div', undefined, 'run-results');
    renderResults(results, run.data);
    entry.append(controls, results); out.append(entry);
  });
}
let runNumber = 0;
$('clear-runs').addEventListener('click', () => {
  runHistory = []; $('timing').textContent = ''; renderRuns();
});
async function run() {
  const editor = $('editor');
  const text = editor.value.slice(editor.selectionStart, editor.selectionEnd).trim() || editor.value.trim();
  if (!connected || busy || !text) return;
  const runDb = database;
  busy = true; $('run').disabled = true; $('connect').disabled = true;
  $('timing').textContent = 'Running…';
  let data;
  try {
    data = await window.__TAURI__.core.invoke('execute_sql', {sql: text, database: runDb || null});
    if (!data.error) {
      database = data.current_database || '';
      try { await refreshSchemas(database); } catch (_) {}
    }
  } catch (e) { data = {error: e.message || String(e), statements: [], results: []}; }
  finally {
    runHistory.unshift({number: ++runNumber, time: new Date().toLocaleTimeString([], {hour:'2-digit', minute:'2-digit', second:'2-digit'}), text, db: runDb, data});
    runHistory = runHistory.slice(0, 30);
    showView('query'); renderRuns();
    document.querySelector('.workspace').scrollTop = 0;
    $('timing').textContent = data.elapsed == null ? '' : data.elapsed + ' ms';
    history = [text, ...history.filter(x => x !== text)].slice(0, 20);
    saveHistory(); busy = false; $('run').disabled = !connected; $('connect').disabled = false;
  }
}
$('run').addEventListener('click', run);
$('clear').addEventListener('click', () => { $('editor').value = ''; highlight(); $('editor').focus(); });
document.addEventListener('keydown', e => {
  if ((e.metaKey || e.ctrlKey) && e.key === 'Enter' && view !== 'library') { e.preventDefault(); run(); }
});
function saveHistory() {
  try { localStorage.setItem('mysql-ui-history', JSON.stringify(history)); } catch (_) {}
  renderHistory();
}
function renderHistory() {
  $('history-list').replaceChildren();
  if (!history.length) $('history-list').append(el('p', 'Your recent queries will appear here.', 'muted'));
  for (const text of history) {
    const button = el('button', text.replace(/\s+/g, ' '), 'history-item');
    button.title = text; button.addEventListener('click', () => setEditor(text));
    $('history-list').append(button);
  }
}
$('clear-history').addEventListener('click', () => { history = []; saveHistory(); });

async function openTable(db, name) {
  preview = {db, name};
  database = db; table = name; offset = 0; sortColumn = ''; sortDir = 'ASC'; selected.clear();
  showView('table');
  $('table-title').textContent = name;
  $('table-breadcrumb').textContent = db + ' / TABLE';
  await loadTable();
  try { await refreshSchemas(db); } catch (_) {}
}
async function loadTable() {
  $('table-output').replaceChildren(el('p', 'Loading table…', 'muted'));
  selected.clear(); updateRowButtons();
  try {
    columns = await tableColumns(database, table);
    const order = sortColumn ? ' ORDER BY ' + ident(sortColumn) + ' ' + sortDir : '';
    const data = await sql('SELECT * FROM ' + ident(table) + order + ' LIMIT ' + pageSize + ' OFFSET ' + offset + ';', database);
    rows = data.results[0]?.rows || [];
    renderTable();
    const t = el('table', undefined, 'column-meta'), head = el('tr'), body = el('tbody'), h = el('thead');
    ['Column', 'Type', 'Key', 'Nullable'].forEach(c => head.append(el('th', c)));
    h.append(head); t.append(h, body);
    columns.forEach(c => {
      const tr = el('tr');
      [c.Field, c.Type, c.Key || '—', c.Null].forEach(v => tr.append(el('td', v)));
      body.append(tr);
    });
    $('column-output').replaceChildren(t);
  } catch (e) { errorIn('table-output', e); }
}
function renderTable() {
  const t = el('table'), h = el('thead'), head = el('tr'), body = el('tbody');
  head.append(el('th', ''));
  columns.forEach(c => {
    const th = el('th'), button = el('button', c.Field + (sortColumn === c.Field ? (sortDir === 'ASC' ? ' ↑' : ' ↓') : ' ↕'));
    button.title = 'Sort by ' + c.Field;
    button.addEventListener('click', () => {
      sortDir = sortColumn === c.Field && sortDir === 'ASC' ? 'DESC' : 'ASC';
      sortColumn = c.Field; offset = 0; loadTable();
    });
    th.append(button); head.append(th);
  });
  h.append(head); t.append(h, body);
  rows.forEach((row, i) => {
    const tr = el('tr'), td = el('td'), check = el('input');
    check.type = 'checkbox'; check.setAttribute('aria-label', 'Select row ' + (offset + i + 1));
    check.addEventListener('change', () => {
      if (check.checked) selected.add(i); else selected.delete(i);
      tr.classList.toggle('row-selected', check.checked); updateRowButtons();
    });
    td.append(check); tr.append(td);
    row.forEach(v => tr.append(el('td', v === null ? 'NULL' : v, v === null ? 'null' : '')));
    body.append(tr);
  });
  const output = $('table-output');
  output.replaceChildren(t);
  if (!rows.length) output.append(el('p', 'No rows in this page.', 'table-note'));
  $('table-info').textContent = rows.length + ' rows on this page';
  $('page-info').textContent = rows.length ? 'Rows ' + (offset + 1) + '–' + (offset + rows.length) : 'No rows';
  $('prev-page').disabled = offset === 0;
  $('next-page').disabled = rows.length < pageSize;
  updateRowButtons();
}
function keys() { return columns.filter(c => c.Key === 'PRI'); }
function updateRowButtons() {
  $('edit-row').disabled = selected.size !== 1 || !keys().length;
  $('delete-row').disabled = !selected.size || !keys().length;
  $('edit-row').title = $('delete-row').title = keys().length ? '' : 'A primary key is required to identify rows safely';
}
function whereRow(row) {
  return keys().map(c => ident(c.Field) + ' <=> ' + literal(row[columns.indexOf(c)])).join(' AND ');
}
$('prev-page').addEventListener('click', () => { offset = Math.max(0, offset - pageSize); loadTable(); });
$('next-page').addEventListener('click', () => { offset += pageSize; loadTable(); });
$('table-refresh').addEventListener('click', loadTable);
$('prepare-select').addEventListener('click', () => {
  $('editor').value = 'SELECT *\nFROM ' + ident(table) + '\nLIMIT 100;';
  highlight(); $('editor').focus();
});
$('show-create').addEventListener('click', () => setEditor('SHOW CREATE TABLE ' + ident(table) + ';'));

let modalAction = null;
function modal(title, content, submitText, action, danger = false) {
  $('modal-title').textContent = title;
  $('modal-body').replaceChildren(content);
  $('modal-error').hidden = true;
  $('modal-submit').textContent = submitText;
  $('modal-submit').classList.toggle('danger-fill', danger);
  modalAction = action;
  $('modal').showModal();
}
function closeModal() { $('modal').close(); modalAction = null; }
$('modal-close').addEventListener('click', closeModal);
$('modal-cancel').addEventListener('click', closeModal);
$('modal-form').addEventListener('submit', e => e.preventDefault());
$('modal-submit').addEventListener('click', async () => {
  if (!modalAction) return;
  $('modal-submit').disabled = true;
  try { await modalAction(); closeModal(); }
  catch (err) { $('modal-error').textContent = err.message; $('modal-error').hidden = false; }
  finally { $('modal-submit').disabled = false; }
});
function field(label, control) {
  const wrap = el('label', undefined, 'form-field');
  wrap.append(el('span', label), control); return wrap;
}
function rowForm(edit) {
  const row = edit ? rows[[...selected][0]] : null;
  const box = el('div'), fields = [];
  for (const [i, col] of columns.entries()) {
    if (/GENERATED/i.test(col.Extra || '')) continue;
    const mode = el('select'), input = el('input');
    mode.append(option('skip', edit ? 'Unchanged' : 'Default'));
    if (col.Null === 'YES') mode.append(option('null', 'NULL'));
    mode.append(option('value', 'Value'));
    input.placeholder = col.Type; input.value = row && row[i] !== null ? row[i] : '';
    input.disabled = true;
    mode.addEventListener('change', () => { input.disabled = mode.value !== 'value'; });
    const line = el('div', undefined, 'field-row'); line.append(mode, input);
    box.append(field(col.Field + ' · ' + col.Type, line));
    fields.push({col, mode, input});
  }
  modal(edit ? 'Edit row' : 'Add row', box, edit ? 'Save changes' : 'Insert row', async () => {
    const values = fields.filter(f => f.mode.value !== 'skip').map(f => ({
      name: ident(f.col.Field), value: literal(f.mode.value === 'null' ? null : f.input.value)
    }));
    let statement;
    if (edit) {
      if (!values.length) throw new Error('Choose at least one value to change.');
      statement = 'UPDATE ' + ident(table) + ' SET ' + values.map(v => v.name + ' = ' + v.value).join(', ') + ' WHERE ' + whereRow(row) + ' LIMIT 1;';
    } else {
      statement = 'INSERT INTO ' + ident(table) + ' (' + values.map(v => v.name).join(', ') + ') VALUES (' + values.map(v => v.value).join(', ') + ');';
    }
    await sql(statement, database); await loadTable();
  });
}
$('add-row').addEventListener('click', () => rowForm(false));
$('edit-row').addEventListener('click', () => rowForm(true));
$('delete-row').addEventListener('click', () => {
  const chosen = [...selected].map(i => rows[i]);
  modal('Delete selected rows', el('p', 'Permanently delete ' + chosen.length + ' selected rows from ' + table + '?'), 'Delete rows', async () => {
    const conditions = chosen.map(row => '(' + whereRow(row) + ')').join(' OR ');
    await sql('DELETE FROM ' + ident(table) + ' WHERE ' + conditions + ';', database);
    offset = 0; await loadTable();
  }, true);
});
$('drop-table').addEventListener('click', () => {
  modal('Drop table', el('p', 'Permanently drop ' + table + ' and all its rows?'), 'Drop table', async () => {
    await sql('DROP TABLE ' + ident(table) + ';', database);
    table = ''; preview = null; showView('query'); await refreshSchemas();
    $('output').replaceChildren(el('p', 'Table dropped.', 'success'));
  }, true);
});
$('join').addEventListener('click', async () => {
  try {
    const others = (await tableNames(database)).filter(t => t !== table);
    if (!others.length) throw new Error('Create another table in this database to build a join.');
    const base = table, all = [base, ...others], metadata = new Map([[base, columns]]);
    for (const t of others) metadata.set(t, await tableColumns(database, t));
    const box = el('div'), joins = [], singular = n => n.toLowerCase().replace(/ies$/, 'y').replace(/s$/, '');
    function defaultJoin(right, prior) {
      let left = prior[0], leftCol = '', rightCol = '';
      for (const candidate of prior) {
        const lc = metadata.get(candidate), rc = metadata.get(right);
        const direct = lc.find(c => c.Field.toLowerCase() === singular(right) + '_id');
        const reverse = rc.find(c => c.Field.toLowerCase() === singular(candidate) + '_id');
        if (direct && rc.some(c => c.Field === 'id')) { left = candidate; leftCol = direct.Field; rightCol = 'id'; break; }
        if (reverse && lc.some(c => c.Field === 'id')) { left = candidate; leftCol = 'id'; rightCol = reverse.Field; break; }
      }
      return {type: 'INNER JOIN', right, left, leftCol, rightCol};
    }
    function nextJoin(prior) {
      const candidates = others.filter(t => !prior.includes(t)).map(t => defaultJoin(t, prior));
      return candidates.find(j => j.leftCol && j.rightCol && j.rightCol === 'id')
        || candidates.find(j => j.leftCol && j.rightCol) || candidates[0];
    }
    joins.push(nextJoin([base]));
    function draw() {
      box.replaceChildren(el('p', 'Starting table · ' + base, 'muted'));
      joins.forEach((j, i) => {
        const prior = [base, ...joins.slice(0, i).map(x => x.right)];
        const used = new Set(joins.filter((_, n) => n !== i).map(x => x.right));
        const part = el('div', undefined, 'join-step');
        const type = el('select'), right = el('select'), left = el('select'), lc = el('select'), rc = el('select');
        type.append(...['INNER JOIN','LEFT JOIN','RIGHT JOIN'].map(x => option(x))); type.value = j.type;
        right.append(...others.filter(t => !used.has(t)).map(x => option(x))); right.value = j.right;
        left.append(...prior.map(x => option(x))); left.value = j.left;
        lc.append(option('', 'Choose column'), ...metadata.get(j.left).map(c => option(c.Field))); lc.value = j.leftCol;
        rc.append(option('', 'Choose column'), ...metadata.get(j.right).map(c => option(c.Field))); rc.value = j.rightCol;
        type.onchange = () => { j.type = type.value; };
        lc.onchange = () => { j.leftCol = lc.value; };
        rc.onchange = () => { j.rightCol = rc.value; };
        right.onchange = () => { joins[i] = {...defaultJoin(right.value, prior), type: j.type}; joins.splice(i + 1); draw(); };
        left.onchange = () => {
          j.left = left.value; j.leftCol = metadata.get(j.left)[0]?.Field || ''; draw();
        };
        part.append(el('strong', 'Join ' + (i + 1)), field('Join type', type), field('Join table', right),
          field('Existing table', left), field('Existing column', lc), field('Joined column', rc));
        if (i === joins.length - 1 && joins.length > 1) {
          const remove = el('button', 'Remove join', 'button'); remove.type = 'button';
          remove.onclick = () => { joins.pop(); draw(); }; part.append(remove);
        }
        box.append(part);
      });
      if (joins.length < others.length) {
        const add = el('button', '＋ Add another join', 'button'); add.type = 'button';
        add.onclick = () => {
          const prior = [base, ...joins.map(j => j.right)];
          const next = nextJoin(prior);
          if (next) joins.push(next);
          draw();
        };
        box.append(add);
      }
    }
    draw();
    modal('Build a query with joins', box, 'Open query', async () => {
      const tables = [base, ...joins.map(j => j.right)];
      if (joins.some(j => !j.leftCol || !j.rightCol)) throw new Error('Choose both columns for every join.');
      const alias = t => 't' + (tables.indexOf(t) + 1);
      let query = 'SELECT ' + tables.map(t => alias(t) + '.*').join(', ') + '\nFROM ' + ident(base) + ' AS t1';
      for (const j of joins) {
        query += '\n' + j.type + ' ' + ident(j.right) + ' AS ' + alias(j.right) +
          '\n  ON ' + alias(j.left) + '.' + ident(j.leftCol) + ' = ' + alias(j.right) + '.' + ident(j.rightCol);
      }
      setEditor(query + ';');
    });
  } catch (e) { errorIn('table-output', e); }
});
renderHistory(); highlight(); resizeDock(dockHeight); showView('query');
