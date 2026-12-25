#!/usr/bin/env python3
"""Generate deterministic, fictional MySQL practice datasets."""
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parent
# slug, title, first entity, first names, second entity, second names,
# transaction table, detail table, measurable attribute, exercise
SCENARIOS = [
    ("university", "University", "students", ["Ada Weber", "Emil Braun", "Mina Koch", "Noah Wolf", "Lina Roth"], "courses", ["Databases", "Algebra", "Statistics", "Networks"], "enrollments", "exam_attempts", "score", "Find students without enrollments and average scores per course."),
    ("company", "Company HR", "employees", ["Alex Berg", "Sam Hahn", "Robin Klein", "Kim Vogt", "Jo Sommer"], "departments", ["Engineering", "Sales", "Finance", "Support"], "assignments", "work_logs", "hours", "Rank departments by logged hours and find unassigned employees."),
    ("projects", "Work projects", "consultants", ["Lena Brandt", "Ben Frank", "Mia Lang", "Max Fuchs", "Eva Beck"], "projects", ["Portal", "Migration", "Audit", "Training"], "allocations", "time_entries", "hours", "Find projects with no time entries and sum hours per consultant."),
    ("retail", "Retail store", "customers", ["Nora Stein", "Leo Busch", "Ella Kern", "Paul Adler", "Sara Winter"], "products", ["Notebook", "Mouse", "Monitor", "Cable"], "orders", "order_items", "quantity", "Calculate quantities sold per product and find customers with no orders."),
    ("library", "Library", "members", ["Marie Keller", "Finn Koch", "Amir Wolf", "Clara Beck", "Ben Stahl"], "books", ["SQL Basics", "Data Models", "Networks", "Algorithms"], "loans", "loan_events", "days", "List overdue loans and count loans per member."),
    ("logistics", "Logistics", "customers", ["Meyer GmbH", "Nord Handel", "Atlas AG", "Komet KG", "Delta GmbH"], "warehouses", ["Berlin", "Hamburg", "Bremen", "Munich"], "shipments", "shipment_events", "weight", "Aggregate shipment weights by warehouse and find shipments without events."),
    ("hotel", "Hotel booking", "guests", ["Ella Weiss", "Tom Lang", "Aylin Roth", "Oskar Bach", "Jana Kunz"], "rooms", ["Room 101", "Room 102", "Room 201", "Room 202"], "bookings", "charges", "amount", "Calculate charges per booking and find guests without bookings."),
    ("restaurant", "Restaurant", "customers", ["Mara Klein", "Jan Wolf", "Pia Berg", "Ali Stern", "Lia Haas"], "menu_items", ["Soup", "Pasta", "Salad", "Tea"], "orders", "order_items", "quantity", "Find the most ordered menu item and group quantities by order."),
    ("healthcare", "Clinic", "patients", ["Patient A", "Patient B", "Patient C", "Patient D", "Patient E"], "clinicians", ["Doctor A", "Doctor B", "Doctor C", "Doctor D"], "appointments", "services", "minutes", "Count appointments per clinician and find patients without appointments."),
    ("sports", "Sports club", "players", ["Player A", "Player B", "Player C", "Player D", "Player E"], "teams", ["Falcons", "Lions", "Bears", "Wolves"], "roster_entries", "appearances", "minutes", "Sum minutes per team and find players with no roster entry."),
    ("public", "Public administration", "residents", ["Resident A", "Resident B", "Resident C", "Resident D", "Resident E"], "offices", ["Registry", "Housing", "Planning", "Transport"], "cases", "case_updates", "days", "Count cases per office and find residents without cases."),
    ("manufacturing", "Manufacturing", "suppliers", ["Supplier A", "Supplier B", "Supplier C", "Supplier D", "Supplier E"], "components", ["Bolt", "Panel", "Motor", "Sensor"], "purchase_orders", "deliveries", "quantity", "Compare delivered quantities by supplier and find components never ordered."),
    ("finance", "Accounting", "clients", ["Client A", "Client B", "Client C", "Client D", "Client E"], "accounts", ["Operating", "Savings", "Travel", "Reserve"], "transactions", "fees", "amount", "Sum transaction amounts by account and identify accounts without transactions."),
    ("events", "Event management", "attendees", ["Ava Klein", "Noel Berg", "Eli Hahn", "Lena Wolf", "Milo Roth"], "sessions", ["Opening", "SQL Workshop", "Analytics", "Closing"], "registrations", "checkins", "minutes", "Find sessions without registrations and count attendees per session."),
    ("transport", "Public transport", "drivers", ["Driver A", "Driver B", "Driver C", "Driver D", "Driver E"], "routes", ["North", "South", "East", "West"], "trips", "stop_events", "minutes", "Calculate travel time by route and find trips without stop events."),
]

def quote(s):
    return "'" + str(s).replace("'", "''") + "'"

def singular(s):
    return s[:-3] + "y" if s.endswith("ies") else s[:-1]

EXTENSIONS = {
    "university": ("lecturers", "name VARCHAR(100), office VARCHAR(30)", ["('Dr. Keller','B12')", "('Prof. Meyer','C04')"], "course_teachers", "lecturer_id", "courses", [(1,1),(2,2),(1,3)]),
    "company": ("locations", "name VARCHAR(100), country VARCHAR(30)", ["('Berlin','Germany')", "('Vienna','Austria')"], "department_locations", "location_id", "departments", [(1,1),(1,2),(2,3)]),
    "projects": ("clients", "name VARCHAR(100), sector VARCHAR(30)", ["('North AG','Retail')", "('West KG','Technology')"], "client_projects", "client_id", "projects", [(1,1),(2,2),(2,3)]),
    "retail": ("suppliers", "name VARCHAR(100), country VARCHAR(30)", ["('Office GmbH','DE')", "('Devices AG','DE')"], "supplier_products", "supplier_id", "products", [(1,1),(2,2),(2,3)]),
    "library": ("authors", "name VARCHAR(100), country VARCHAR(30)", ["('A. Meyer','DE')", "('B. Klein','AT')"], "book_authors", "author_id", "books", [(1,1),(1,2),(2,3)]),
    "logistics": ("carriers", "name VARCHAR(100), transport_mode VARCHAR(30)", ["('Rapid','Road')", "('Cargo','Rail')"], "carrier_warehouses", "carrier_id", "warehouses", [(1,1),(2,2),(2,3)]),
    "hotel": ("staff", "name VARCHAR(100), role_name VARCHAR(30)", ["('Staff A','Reception')", "('Staff B','Housekeeping')"], "staff_rooms", "staff_id", "rooms", [(1,1),(2,2),(2,3)]),
    "restaurant": ("chefs", "name VARCHAR(100), specialty VARCHAR(30)", ["('Chef A','Pasta')", "('Chef B','Soup')"], "chef_items", "chef_id", "menu_items", [(1,2),(2,1),(2,3)]),
    "healthcare": ("specialties", "name VARCHAR(100), wing VARCHAR(30)", ["('General','A')", "('Dermatology','B')"], "specialty_clinicians", "specialty_id", "clinicians", [(1,1),(1,2),(2,3)]),
    "sports": ("coaches", "name VARCHAR(100), license_level VARCHAR(30)", ["('Coach A','A')", "('Coach B','B')"], "coach_teams", "coach_id", "teams", [(1,1),(2,2),(2,3)]),
    "public": ("districts", "name VARCHAR(100), region VARCHAR(30)", ["('Central','North')", "('West','South')"], "district_offices", "district_id", "offices", [(1,1),(1,2),(2,3)]),
    "manufacturing": ("inspectors", "name VARCHAR(100), qualification VARCHAR(30)", ["('Inspector A','QA')", "('Inspector B','QC')"], "inspector_components", "inspector_id", "components", [(1,1),(2,2),(2,3)]),
    "finance": ("advisers", "name VARCHAR(100), office VARCHAR(30)", ["('Adviser A','Berlin')", "('Adviser B','Bremen')"], "adviser_accounts", "adviser_id", "accounts", [(1,1),(1,2),(2,3)]),
    "events": ("speakers", "name VARCHAR(100), topic VARCHAR(30)", ["('Speaker A','SQL')", "('Speaker B','Analytics')"], "speaker_sessions", "speaker_id", "sessions", [(1,2),(2,3),(2,4)]),
    "transport": ("stations", "name VARCHAR(100), zone_name VARCHAR(30)", ["('Central','A')", "('Park','B')"], "route_stations", "station_id", "routes", [(1,1),(2,2),(2,3)]),
}

EVENT_TABLES = {
    "university": ("attendance", "attendance_status", ["present", "absent", "excused"]),
    "company": ("assignment_reviews", "review_status", ["approved", "pending", "rework"]),
    "projects": ("allocation_reviews", "review_status", ["approved", "pending", "rework"]),
    "retail": ("order_payments", "payment_status", ["paid", "pending", "refunded"]),
    "library": ("loan_reminders", "delivery_status", ["sent", "pending", "failed"]),
    "logistics": ("shipment_inspections", "inspection_status", ["passed", "pending", "failed"]),
    "hotel": ("booking_payments", "payment_status", ["paid", "pending", "refunded"]),
    "restaurant": ("order_payments", "payment_status", ["paid", "pending", "refunded"]),
    "healthcare": ("appointment_followups", "followup_status", ["scheduled", "pending", "complete"]),
    "sports": ("roster_checks", "check_status", ["eligible", "pending", "review"]),
    "public": ("case_decisions", "decision_status", ["approved", "pending", "rejected"]),
    "manufacturing": ("purchase_approvals", "approval_status", ["approved", "pending", "rejected"]),
    "finance": ("transaction_checks", "check_status", ["cleared", "pending", "flagged"]),
    "events": ("registration_confirmations", "confirmation_status", ["confirmed", "pending", "declined"]),
    "transport": ("trip_checks", "check_status", ["passed", "pending", "failed"]),
}

def migration(s):
    slug, title, _, _, _, _, link, _, _, _ = s
    table, status, values = EVENT_TABLES[slug]
    key = singular(link) + "_id"
    cases = " ".join(f"WHEN {i} THEN {quote(v)}" for i,v in enumerate(values))
    return "\n".join([
        f"-- {title}: additive practice table",
        f"USE `dm_{slug}`;",
        f"CREATE TABLE `{table}` (id INT PRIMARY KEY, `{key}` INT NOT NULL, event_date DATE NOT NULL, `{status}` VARCHAR(30) NOT NULL, FOREIGN KEY (`{key}`) REFERENCES `{link}`(id));",
        f"INSERT INTO `{table}` (id, `{key}`, event_date, `{status}`)",
        f"SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) {cases} END FROM `{link}`;",
        "",
    ])

def generate(s):
    slug, title, a, names_a, b, names_b, link, detail, metric, exercise = s
    db = "dm_" + slug
    ak, bk = singular(a) + "_id", singular(b) + "_id"
    lk = singular(link) + "_id"
    lines = [
        f"-- {title}: fictional data for SQL practice",
        f"CREATE DATABASE `{db}` CHARACTER SET utf8mb4;",
        f"USE `{db}`;",
        f"CREATE TABLE `{a}` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);",
        f"CREATE TABLE `{b}` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));",
        f"CREATE TABLE `{link}` (id INT PRIMARY KEY, `{ak}` INT NOT NULL, `{bk}` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`{ak}`) REFERENCES `{a}`(id), FOREIGN KEY (`{bk}`) REFERENCES `{b}`(id));",
        f"CREATE TABLE `{detail}` (id INT PRIMARY KEY, `{lk}` INT NOT NULL, `{metric}` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`{lk}`) REFERENCES `{link}`(id));",
        f"INSERT INTO `{a}` (id,name,city,joined_on) VALUES",
        ",\n".join(f"({i}, {quote(n)}, {quote(['Berlin','Hamburg','Bremen'][i%3])}, '2025-0{i}-12')" for i,n in enumerate(names_a,1)) + ";",
        f"INSERT INTO `{b}` (id,name,category) VALUES",
        ",\n".join(f"({i}, {quote(n)}, {quote(['A','B'][i%2])})" for i,n in enumerate(names_b,1)) + ";",
        f"INSERT INTO `{link}` (id,`{ak}`,`{bk}`,created_on,status) VALUES",
        ",\n".join(f"({i}, {x}, {y}, '2025-06-{i:02}', {quote(['open','closed','pending'][i%3])})" for i,(x,y) in enumerate([(1,1),(1,2),(2,1),(3,2),(3,3),(4,1)],1)) + ";",
        f"INSERT INTO `{detail}` (id,`{lk}`,`{metric}`,recorded_on) VALUES",
        ",\n".join(f"({i}, {x}, {v}, '2025-06-{i:02}')" for i,(x,v) in enumerate([(1,72),(1,85),(2,60),(3,91),(4,45),(4,12.5),(6,30)],1)) + ";",
    ]
    extra, definition, values, bridge, fk, target, pairs = EXTENSIONS[slug]
    target_key = singular(target) + "_id"
    lines.extend([
        f"CREATE TABLE `{extra}` (id INT PRIMARY KEY, {definition});",
        f"INSERT INTO `{extra}` VALUES " + ", ".join(f"({i}, {v[1:-1]})" for i,v in enumerate(values,1)) + ";",
        f"CREATE TABLE `{bridge}` (`{fk}` INT NOT NULL, `{target_key}` INT NOT NULL, PRIMARY KEY (`{fk}`, `{target_key}`), FOREIGN KEY (`{fk}`) REFERENCES `{extra}`(id), FOREIGN KEY (`{target_key}`) REFERENCES `{target}`(id));",
        f"INSERT INTO `{bridge}` VALUES " + ", ".join(f"({x}, {y})" for x,y in pairs) + ";",
    ])
    join_sql = f"SELECT a.name, b.name, l.status FROM `{a}` a JOIN `{link}` l ON a.id = l.`{ak}` JOIN `{b}` b ON b.id = l.`{bk}` ORDER BY a.name;"
    event, status, _ = EVENT_TABLES[slug]
    multi_join = (f"SELECT a.name, b.name, l.id, e.`{status}`, d.`{metric}` "
                  f"FROM `{a}` a JOIN `{link}` l ON a.id = l.`{ak}` "
                  f"JOIN `{b}` b ON b.id = l.`{bk}` "
                  f"LEFT JOIN `{event}` e ON e.`{lk}` = l.id "
                  f"LEFT JOIN `{detail}` d ON d.`{lk}` = l.id ORDER BY a.name, l.id;")
    exercises = [
        {"question": "List all records alphabetically.", "sql": f"SELECT * FROM `{a}` ORDER BY name;"},
        {"question": f"Find {a} without a matching record in {link}.", "sql": f"SELECT a.* FROM `{a}` a LEFT JOIN `{link}` l ON a.id = l.`{ak}` WHERE l.id IS NULL;"},
        {"question": f"Count {link} per {b}, including those with zero matches.", "sql": f"SELECT b.name, COUNT(l.id) AS total FROM `{b}` b LEFT JOIN `{link}` l ON b.id = l.`{bk}` GROUP BY b.id, b.name ORDER BY total DESC;"},
        {"question": f"Calculate the average {metric} per {link}.", "sql": f"SELECT l.id, AVG(d.`{metric}`) AS average_value FROM `{link}` l LEFT JOIN `{detail}` d ON l.id = d.`{lk}` GROUP BY l.id ORDER BY average_value DESC;"},
        {"question": exercise, "sql": join_sql},
        {"question": f"Join {a}, {link}, {b}, {event} and {detail} to show statuses and measurements.", "sql": multi_join},
        {"question": f"Join {link}, {detail} and {event}; keep records with missing details.", "sql": f"SELECT l.id, d.`{metric}`, e.`{status}` FROM `{link}` l LEFT JOIN `{detail}` d ON d.`{lk}` = l.id LEFT JOIN `{event}` e ON e.`{lk}` = l.id ORDER BY l.id;"},
    ]
    lines.append(migration(s).split(f"USE `{db}`;\n", 1)[1])
    return db, "\n".join(lines) + "\n", {
        "database": db, "title": title, "tables": [a,b,link,detail,extra,bridge,event], "exercise": exercise,
        "join": join_sql, "exercises": exercises
    }

if __name__ == "__main__":
    import sys
    import enrich
    ROOT.mkdir(exist_ok=True)
    (ROOT / "migrations").mkdir(exist_ok=True)
    (ROOT / "enrichment").mkdir(exist_ok=True)
    catalog = []
    for scenario in SCENARIOS:
        db, sql, entry = generate(scenario)
        additional = enrich.build(scenario, sys.modules[__name__])
        (ROOT / (db + ".sql")).write_text(sql + "\n" + additional, encoding="utf-8")
        (ROOT / "enrichment" / (db + ".sql")).write_text(additional, encoding="utf-8")
        (ROOT / "migrations" / (db + ".sql")).write_text(migration(scenario), encoding="utf-8")
        catalog.append(entry)
    (ROOT.parent / "ui" / "catalog.js").write_text("const practiceCatalog = " + json.dumps(catalog, indent=2, ensure_ascii=False) + ";\n")
    arms = [f'        "{entry["database"]}" => Some(include_str!("../../practice/{entry["database"]}.sql")),' for entry in catalog]
    (ROOT.parent / "src-tauri/src/practice.rs").write_text(
        "pub fn script(name: &str) -> Option<&'static str> {\n    match name {\n" + "\n".join(arms) + "\n        _ => None,\n    }\n}\n")
    migration_arms = [f'        "{entry["database"]}" => Some(include_str!("../../practice/migrations/{entry["database"]}.sql")),' for entry in catalog]
    with (ROOT.parent / "src-tauri/src/practice.rs").open("a") as out:
        out.write("\npub fn migration(name: &str) -> Option<&'static str> {\n    match name {\n" + "\n".join(migration_arms) + "\n        _ => None,\n    }\n}\n")
        out.write("\npub fn added_table(name: &str) -> Option<&'static str> {\n    match name {\n")
        for scenario in SCENARIOS:
            out.write(f'        "dm_{scenario[0]}" => Some("{EVENT_TABLES[scenario[0]][0]}"),\n')
        out.write("        _ => None,\n    }\n}\n")
        out.write("\npub fn enrichment(name: &str) -> Option<(&'static str, &'static str)> {\n    match name {\n")
        for scenario in SCENARIOS:
            db, table = "dm_" + scenario[0], scenario[2]
            out.write(f'        "{db}" => Some(("{table}", include_str!("../../practice/enrichment/{db}.sql"))),\n')
        out.write("        _ => None,\n    }\n}\n")
