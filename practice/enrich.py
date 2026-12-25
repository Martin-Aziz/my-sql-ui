"""Generate additive practice rows for the existing fictional schemas."""
from pathlib import Path

NAMES = ["Mara Vogel", "Jonas Fischer", "Lea Hartmann", "Elias König",
         "Nina Schwarz", "David Sommer", "Clara Neumann", "Felix Richter",
         "Sara Beck", "Leon Braun", "Hannah Lang", "Paul Winter",
         "Amira Stein", "Lukas Frank", "Emma Klein", "Oskar Berg"]
ITEMS = {
    "university": ["Operating Systems", "Data Modeling", "Logic", "Web Engineering", "Security", "Algorithms II", "Cloud Systems", "Research Methods"],
    "company": ["Operations", "Legal", "Marketing", "Analytics", "Purchasing", "Quality", "Design", "Training"],
    "projects": ["Atlas", "Beacon", "Cedar", "Delta", "Echo", "Falcon", "Grove", "Harbor"],
    "retail": ["Keyboard", "Headset", "Webcam", "Tablet", "Dock", "Printer", "SSD", "Router"],
    "library": ["Relational Algebra", "SQL Patterns", "Graph Theory", "Data Ethics", "Statistics Handbook", "Systems Design", "Networks II", "Logic Primer"],
    "logistics": ["Dresden", "Leipzig", "Kiel", "Stuttgart", "Cologne", "Essen", "Bonn", "Mainz"],
    "hotel": ["Room 103", "Room 104", "Room 203", "Room 204", "Room 301", "Room 302", "Room 303", "Room 304"],
    "restaurant": ["Risotto", "Lentil Stew", "Espresso", "Pizza", "Bread", "Curry", "Fruit Bowl", "Water"],
    "healthcare": ["Clinician E", "Clinician F", "Clinician G", "Clinician H", "Clinician I", "Clinician J", "Clinician K", "Clinician L"],
    "sports": ["Hawks", "Tigers", "Eagles", "Sharks", "Otters", "Ravens", "Foxes", "Owls"],
    "public": ["Education", "Health", "Parks", "Finance", "Housing II", "Culture", "Licensing", "Environment"],
    "manufacturing": ["Gear", "Valve", "Cable Harness", "Switch", "Spring", "Circuit", "Housing", "Bearing"],
    "finance": ["Payroll", "Travel Fund", "Tax Reserve", "Equipment", "Savings II", "Operating II", "Budget", "Maintenance"],
    "events": ["SQL Lab", "Modeling", "Optimization", "Normalization", "Cloud Data", "Reporting", "Security", "Transactions"],
    "transport": ["Airport", "Harbor", "University", "Market", "West Loop", "East Loop", "Express", "Campus"],
}

def build(s, helpers):
    quote, singular, events = helpers.quote, helpers.singular, helpers.EVENT_TABLES
    slug, _, a, _, b, _, link, detail, metric, _ = s
    event, status, statuses = events[slug]
    ak, bk, lk = singular(a) + "_id", singular(b) + "_id", singular(link) + "_id"
    lines = [f"-- Additional fictional rows for dm_{slug}. Run once on the original practice schema.",
             f"USE `dm_{slug}`;", "START TRANSACTION;"]
    for table, var in [(a,"a"),(b,"b"),(link,"l"),(detail,"d"),(event,"e")]:
        lines.append(f"SELECT COALESCE(MAX(id), 0) INTO @{var} FROM `{table}`;")
    cities = ["Berlin", "Hamburg", "Bremen", "Cologne", "Bonn"]
    lines.append(f"INSERT INTO `{a}` (id,name,city,joined_on) VALUES\n" + ",\n".join(
        f"(@a+{i}, {quote(n)}, {quote(cities[i%5])}, DATE_ADD('2025-07-01', INTERVAL {i} DAY))"
        for i,n in enumerate(NAMES,1)) + ";")
    lines.append(f"INSERT INTO `{b}` (id,name,category) VALUES\n" + ",\n".join(
        f"(@b+{i}, {quote(n)}, {quote(['A','B','C'][i%3])})" for i,n in enumerate(ITEMS[slug],1)) + ";")
    links = [(1+(i*7)%14, 1+(i*3)%7) for i in range(32)]
    lines.append(f"INSERT INTO `{link}` (id,`{ak}`,`{bk}`,created_on,status) VALUES\n" + ",\n".join(
        f"(@l+{i}, @a+{x}, @b+{y}, DATE_ADD('2025-08-01', INTERVAL {i} DAY), {quote(['open','closed','pending'][i%3])})"
        for i,(x,y) in enumerate(links,1)) + ";")
    numbers = {"score": [42,58,66,74,81,92,98], "hours": [1.5,2,3.5,5,7,8,12],
               "quantity": [1,2,4,6,8,12,20], "amount": [12.5,24,49.9,85,120,240,350],
               "minutes": [15,25,30,45,60,75,90], "days": [1,2,3,7,10,14,21],
               "weight": [2.5,8,12,20,45,75,110]}[metric]
    lines.append(f"INSERT INTO `{detail}` (id,`{lk}`,`{metric}`,recorded_on) VALUES\n" + ",\n".join(
        f"(@d+{i}, @l+{1+(i*5)%29}, {numbers[i%len(numbers)]}, DATE_ADD('2025-09-01', INTERVAL {i} DAY))"
        for i in range(1,41)) + ";")
    lines.append(f"INSERT INTO `{event}` (id,`{lk}`,event_date,`{status}`) VALUES\n" + ",\n".join(
        f"(@e+{i}, @l+{i}, DATE_ADD('2025-09-01', INTERVAL {i} DAY), {quote(statuses[i%3])})"
        for i in range(1,26)) + ";")
    extra, _, _, bridge, fk, target, _ = helpers.EXTENSIONS[slug]
    target_key = singular(target) + "_id"
    lines.append(f"SELECT MIN(id) INTO @extra FROM `{extra}`;")
    lines.append(f"INSERT INTO `{bridge}` (`{fk}`,`{target_key}`) SELECT @extra, id FROM `{b}` WHERE id BETWEEN @b+1 AND @b+8 AND @extra IS NOT NULL;")
    lines.extend(["COMMIT;", ""])
    return "\n".join(lines)

if __name__ == "__main__":
    import generate
    root = Path(__file__).resolve().parent / "enrichment"
    root.mkdir(exist_ok=True)
    for scenario in generate.SCENARIOS:
        (root / ("dm_" + scenario[0] + ".sql")).write_text(build(scenario, generate), encoding="utf-8")
