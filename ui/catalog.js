const practiceCatalog = [
  {
    "database": "dm_university",
    "title": "University",
    "tables": [
      "students",
      "courses",
      "enrollments",
      "exam_attempts",
      "lecturers",
      "course_teachers",
      "attendance"
    ],
    "exercise": "Find students without enrollments and average scores per course.",
    "join": "SELECT a.name, b.name, l.status FROM `students` a JOIN `enrollments` l ON a.id = l.`student_id` JOIN `courses` b ON b.id = l.`course_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `students` ORDER BY name;"
      },
      {
        "question": "Find students without a matching record in enrollments.",
        "sql": "SELECT a.* FROM `students` a LEFT JOIN `enrollments` l ON a.id = l.`student_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count enrollments per courses, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `courses` b LEFT JOIN `enrollments` l ON b.id = l.`course_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average score per enrollments.",
        "sql": "SELECT l.id, AVG(d.`score`) AS average_value FROM `enrollments` l LEFT JOIN `exam_attempts` d ON l.id = d.`enrollment_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Find students without enrollments and average scores per course.",
        "sql": "SELECT a.name, b.name, l.status FROM `students` a JOIN `enrollments` l ON a.id = l.`student_id` JOIN `courses` b ON b.id = l.`course_id` ORDER BY a.name;"
      },
      {
        "question": "Join students, enrollments, courses, attendance and exam_attempts to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`attendance_status`, d.`score` FROM `students` a JOIN `enrollments` l ON a.id = l.`student_id` JOIN `courses` b ON b.id = l.`course_id` LEFT JOIN `attendance` e ON e.`enrollment_id` = l.id LEFT JOIN `exam_attempts` d ON d.`enrollment_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join enrollments, exam_attempts and attendance; keep records with missing details.",
        "sql": "SELECT l.id, d.`score`, e.`attendance_status` FROM `enrollments` l LEFT JOIN `exam_attempts` d ON d.`enrollment_id` = l.id LEFT JOIN `attendance` e ON e.`enrollment_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_company",
    "title": "Company HR",
    "tables": [
      "employees",
      "departments",
      "assignments",
      "work_logs",
      "locations",
      "department_locations",
      "assignment_reviews"
    ],
    "exercise": "Rank departments by logged hours and find unassigned employees.",
    "join": "SELECT a.name, b.name, l.status FROM `employees` a JOIN `assignments` l ON a.id = l.`employee_id` JOIN `departments` b ON b.id = l.`department_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `employees` ORDER BY name;"
      },
      {
        "question": "Find employees without a matching record in assignments.",
        "sql": "SELECT a.* FROM `employees` a LEFT JOIN `assignments` l ON a.id = l.`employee_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count assignments per departments, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `departments` b LEFT JOIN `assignments` l ON b.id = l.`department_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average hours per assignments.",
        "sql": "SELECT l.id, AVG(d.`hours`) AS average_value FROM `assignments` l LEFT JOIN `work_logs` d ON l.id = d.`assignment_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Rank departments by logged hours and find unassigned employees.",
        "sql": "SELECT a.name, b.name, l.status FROM `employees` a JOIN `assignments` l ON a.id = l.`employee_id` JOIN `departments` b ON b.id = l.`department_id` ORDER BY a.name;"
      },
      {
        "question": "Join employees, assignments, departments, assignment_reviews and work_logs to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`review_status`, d.`hours` FROM `employees` a JOIN `assignments` l ON a.id = l.`employee_id` JOIN `departments` b ON b.id = l.`department_id` LEFT JOIN `assignment_reviews` e ON e.`assignment_id` = l.id LEFT JOIN `work_logs` d ON d.`assignment_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join assignments, work_logs and assignment_reviews; keep records with missing details.",
        "sql": "SELECT l.id, d.`hours`, e.`review_status` FROM `assignments` l LEFT JOIN `work_logs` d ON d.`assignment_id` = l.id LEFT JOIN `assignment_reviews` e ON e.`assignment_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_projects",
    "title": "Work projects",
    "tables": [
      "consultants",
      "projects",
      "allocations",
      "time_entries",
      "clients",
      "client_projects",
      "allocation_reviews"
    ],
    "exercise": "Find projects with no time entries and sum hours per consultant.",
    "join": "SELECT a.name, b.name, l.status FROM `consultants` a JOIN `allocations` l ON a.id = l.`consultant_id` JOIN `projects` b ON b.id = l.`project_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `consultants` ORDER BY name;"
      },
      {
        "question": "Find consultants without a matching record in allocations.",
        "sql": "SELECT a.* FROM `consultants` a LEFT JOIN `allocations` l ON a.id = l.`consultant_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count allocations per projects, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `projects` b LEFT JOIN `allocations` l ON b.id = l.`project_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average hours per allocations.",
        "sql": "SELECT l.id, AVG(d.`hours`) AS average_value FROM `allocations` l LEFT JOIN `time_entries` d ON l.id = d.`allocation_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Find projects with no time entries and sum hours per consultant.",
        "sql": "SELECT a.name, b.name, l.status FROM `consultants` a JOIN `allocations` l ON a.id = l.`consultant_id` JOIN `projects` b ON b.id = l.`project_id` ORDER BY a.name;"
      },
      {
        "question": "Join consultants, allocations, projects, allocation_reviews and time_entries to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`review_status`, d.`hours` FROM `consultants` a JOIN `allocations` l ON a.id = l.`consultant_id` JOIN `projects` b ON b.id = l.`project_id` LEFT JOIN `allocation_reviews` e ON e.`allocation_id` = l.id LEFT JOIN `time_entries` d ON d.`allocation_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join allocations, time_entries and allocation_reviews; keep records with missing details.",
        "sql": "SELECT l.id, d.`hours`, e.`review_status` FROM `allocations` l LEFT JOIN `time_entries` d ON d.`allocation_id` = l.id LEFT JOIN `allocation_reviews` e ON e.`allocation_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_retail",
    "title": "Retail store",
    "tables": [
      "customers",
      "products",
      "orders",
      "order_items",
      "suppliers",
      "supplier_products",
      "order_payments"
    ],
    "exercise": "Calculate quantities sold per product and find customers with no orders.",
    "join": "SELECT a.name, b.name, l.status FROM `customers` a JOIN `orders` l ON a.id = l.`customer_id` JOIN `products` b ON b.id = l.`product_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `customers` ORDER BY name;"
      },
      {
        "question": "Find customers without a matching record in orders.",
        "sql": "SELECT a.* FROM `customers` a LEFT JOIN `orders` l ON a.id = l.`customer_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count orders per products, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `products` b LEFT JOIN `orders` l ON b.id = l.`product_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average quantity per orders.",
        "sql": "SELECT l.id, AVG(d.`quantity`) AS average_value FROM `orders` l LEFT JOIN `order_items` d ON l.id = d.`order_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Calculate quantities sold per product and find customers with no orders.",
        "sql": "SELECT a.name, b.name, l.status FROM `customers` a JOIN `orders` l ON a.id = l.`customer_id` JOIN `products` b ON b.id = l.`product_id` ORDER BY a.name;"
      },
      {
        "question": "Join customers, orders, products, order_payments and order_items to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`payment_status`, d.`quantity` FROM `customers` a JOIN `orders` l ON a.id = l.`customer_id` JOIN `products` b ON b.id = l.`product_id` LEFT JOIN `order_payments` e ON e.`order_id` = l.id LEFT JOIN `order_items` d ON d.`order_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join orders, order_items and order_payments; keep records with missing details.",
        "sql": "SELECT l.id, d.`quantity`, e.`payment_status` FROM `orders` l LEFT JOIN `order_items` d ON d.`order_id` = l.id LEFT JOIN `order_payments` e ON e.`order_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_library",
    "title": "Library",
    "tables": [
      "members",
      "books",
      "loans",
      "loan_events",
      "authors",
      "book_authors",
      "loan_reminders"
    ],
    "exercise": "List overdue loans and count loans per member.",
    "join": "SELECT a.name, b.name, l.status FROM `members` a JOIN `loans` l ON a.id = l.`member_id` JOIN `books` b ON b.id = l.`book_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `members` ORDER BY name;"
      },
      {
        "question": "Find members without a matching record in loans.",
        "sql": "SELECT a.* FROM `members` a LEFT JOIN `loans` l ON a.id = l.`member_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count loans per books, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `books` b LEFT JOIN `loans` l ON b.id = l.`book_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average days per loans.",
        "sql": "SELECT l.id, AVG(d.`days`) AS average_value FROM `loans` l LEFT JOIN `loan_events` d ON l.id = d.`loan_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "List overdue loans and count loans per member.",
        "sql": "SELECT a.name, b.name, l.status FROM `members` a JOIN `loans` l ON a.id = l.`member_id` JOIN `books` b ON b.id = l.`book_id` ORDER BY a.name;"
      },
      {
        "question": "Join members, loans, books, loan_reminders and loan_events to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`delivery_status`, d.`days` FROM `members` a JOIN `loans` l ON a.id = l.`member_id` JOIN `books` b ON b.id = l.`book_id` LEFT JOIN `loan_reminders` e ON e.`loan_id` = l.id LEFT JOIN `loan_events` d ON d.`loan_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join loans, loan_events and loan_reminders; keep records with missing details.",
        "sql": "SELECT l.id, d.`days`, e.`delivery_status` FROM `loans` l LEFT JOIN `loan_events` d ON d.`loan_id` = l.id LEFT JOIN `loan_reminders` e ON e.`loan_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_logistics",
    "title": "Logistics",
    "tables": [
      "customers",
      "warehouses",
      "shipments",
      "shipment_events",
      "carriers",
      "carrier_warehouses",
      "shipment_inspections"
    ],
    "exercise": "Aggregate shipment weights by warehouse and find shipments without events.",
    "join": "SELECT a.name, b.name, l.status FROM `customers` a JOIN `shipments` l ON a.id = l.`customer_id` JOIN `warehouses` b ON b.id = l.`warehouse_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `customers` ORDER BY name;"
      },
      {
        "question": "Find customers without a matching record in shipments.",
        "sql": "SELECT a.* FROM `customers` a LEFT JOIN `shipments` l ON a.id = l.`customer_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count shipments per warehouses, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `warehouses` b LEFT JOIN `shipments` l ON b.id = l.`warehouse_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average weight per shipments.",
        "sql": "SELECT l.id, AVG(d.`weight`) AS average_value FROM `shipments` l LEFT JOIN `shipment_events` d ON l.id = d.`shipment_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Aggregate shipment weights by warehouse and find shipments without events.",
        "sql": "SELECT a.name, b.name, l.status FROM `customers` a JOIN `shipments` l ON a.id = l.`customer_id` JOIN `warehouses` b ON b.id = l.`warehouse_id` ORDER BY a.name;"
      },
      {
        "question": "Join customers, shipments, warehouses, shipment_inspections and shipment_events to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`inspection_status`, d.`weight` FROM `customers` a JOIN `shipments` l ON a.id = l.`customer_id` JOIN `warehouses` b ON b.id = l.`warehouse_id` LEFT JOIN `shipment_inspections` e ON e.`shipment_id` = l.id LEFT JOIN `shipment_events` d ON d.`shipment_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join shipments, shipment_events and shipment_inspections; keep records with missing details.",
        "sql": "SELECT l.id, d.`weight`, e.`inspection_status` FROM `shipments` l LEFT JOIN `shipment_events` d ON d.`shipment_id` = l.id LEFT JOIN `shipment_inspections` e ON e.`shipment_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_hotel",
    "title": "Hotel booking",
    "tables": [
      "guests",
      "rooms",
      "bookings",
      "charges",
      "staff",
      "staff_rooms",
      "booking_payments"
    ],
    "exercise": "Calculate charges per booking and find guests without bookings.",
    "join": "SELECT a.name, b.name, l.status FROM `guests` a JOIN `bookings` l ON a.id = l.`guest_id` JOIN `rooms` b ON b.id = l.`room_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `guests` ORDER BY name;"
      },
      {
        "question": "Find guests without a matching record in bookings.",
        "sql": "SELECT a.* FROM `guests` a LEFT JOIN `bookings` l ON a.id = l.`guest_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count bookings per rooms, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `rooms` b LEFT JOIN `bookings` l ON b.id = l.`room_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average amount per bookings.",
        "sql": "SELECT l.id, AVG(d.`amount`) AS average_value FROM `bookings` l LEFT JOIN `charges` d ON l.id = d.`booking_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Calculate charges per booking and find guests without bookings.",
        "sql": "SELECT a.name, b.name, l.status FROM `guests` a JOIN `bookings` l ON a.id = l.`guest_id` JOIN `rooms` b ON b.id = l.`room_id` ORDER BY a.name;"
      },
      {
        "question": "Join guests, bookings, rooms, booking_payments and charges to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`payment_status`, d.`amount` FROM `guests` a JOIN `bookings` l ON a.id = l.`guest_id` JOIN `rooms` b ON b.id = l.`room_id` LEFT JOIN `booking_payments` e ON e.`booking_id` = l.id LEFT JOIN `charges` d ON d.`booking_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join bookings, charges and booking_payments; keep records with missing details.",
        "sql": "SELECT l.id, d.`amount`, e.`payment_status` FROM `bookings` l LEFT JOIN `charges` d ON d.`booking_id` = l.id LEFT JOIN `booking_payments` e ON e.`booking_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_restaurant",
    "title": "Restaurant",
    "tables": [
      "customers",
      "menu_items",
      "orders",
      "order_items",
      "chefs",
      "chef_items",
      "order_payments"
    ],
    "exercise": "Find the most ordered menu item and group quantities by order.",
    "join": "SELECT a.name, b.name, l.status FROM `customers` a JOIN `orders` l ON a.id = l.`customer_id` JOIN `menu_items` b ON b.id = l.`menu_item_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `customers` ORDER BY name;"
      },
      {
        "question": "Find customers without a matching record in orders.",
        "sql": "SELECT a.* FROM `customers` a LEFT JOIN `orders` l ON a.id = l.`customer_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count orders per menu_items, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `menu_items` b LEFT JOIN `orders` l ON b.id = l.`menu_item_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average quantity per orders.",
        "sql": "SELECT l.id, AVG(d.`quantity`) AS average_value FROM `orders` l LEFT JOIN `order_items` d ON l.id = d.`order_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Find the most ordered menu item and group quantities by order.",
        "sql": "SELECT a.name, b.name, l.status FROM `customers` a JOIN `orders` l ON a.id = l.`customer_id` JOIN `menu_items` b ON b.id = l.`menu_item_id` ORDER BY a.name;"
      },
      {
        "question": "Join customers, orders, menu_items, order_payments and order_items to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`payment_status`, d.`quantity` FROM `customers` a JOIN `orders` l ON a.id = l.`customer_id` JOIN `menu_items` b ON b.id = l.`menu_item_id` LEFT JOIN `order_payments` e ON e.`order_id` = l.id LEFT JOIN `order_items` d ON d.`order_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join orders, order_items and order_payments; keep records with missing details.",
        "sql": "SELECT l.id, d.`quantity`, e.`payment_status` FROM `orders` l LEFT JOIN `order_items` d ON d.`order_id` = l.id LEFT JOIN `order_payments` e ON e.`order_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_healthcare",
    "title": "Clinic",
    "tables": [
      "patients",
      "clinicians",
      "appointments",
      "services",
      "specialties",
      "specialty_clinicians",
      "appointment_followups"
    ],
    "exercise": "Count appointments per clinician and find patients without appointments.",
    "join": "SELECT a.name, b.name, l.status FROM `patients` a JOIN `appointments` l ON a.id = l.`patient_id` JOIN `clinicians` b ON b.id = l.`clinician_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `patients` ORDER BY name;"
      },
      {
        "question": "Find patients without a matching record in appointments.",
        "sql": "SELECT a.* FROM `patients` a LEFT JOIN `appointments` l ON a.id = l.`patient_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count appointments per clinicians, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `clinicians` b LEFT JOIN `appointments` l ON b.id = l.`clinician_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average minutes per appointments.",
        "sql": "SELECT l.id, AVG(d.`minutes`) AS average_value FROM `appointments` l LEFT JOIN `services` d ON l.id = d.`appointment_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Count appointments per clinician and find patients without appointments.",
        "sql": "SELECT a.name, b.name, l.status FROM `patients` a JOIN `appointments` l ON a.id = l.`patient_id` JOIN `clinicians` b ON b.id = l.`clinician_id` ORDER BY a.name;"
      },
      {
        "question": "Join patients, appointments, clinicians, appointment_followups and services to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`followup_status`, d.`minutes` FROM `patients` a JOIN `appointments` l ON a.id = l.`patient_id` JOIN `clinicians` b ON b.id = l.`clinician_id` LEFT JOIN `appointment_followups` e ON e.`appointment_id` = l.id LEFT JOIN `services` d ON d.`appointment_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join appointments, services and appointment_followups; keep records with missing details.",
        "sql": "SELECT l.id, d.`minutes`, e.`followup_status` FROM `appointments` l LEFT JOIN `services` d ON d.`appointment_id` = l.id LEFT JOIN `appointment_followups` e ON e.`appointment_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_sports",
    "title": "Sports club",
    "tables": [
      "players",
      "teams",
      "roster_entries",
      "appearances",
      "coaches",
      "coach_teams",
      "roster_checks"
    ],
    "exercise": "Sum minutes per team and find players with no roster entry.",
    "join": "SELECT a.name, b.name, l.status FROM `players` a JOIN `roster_entries` l ON a.id = l.`player_id` JOIN `teams` b ON b.id = l.`team_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `players` ORDER BY name;"
      },
      {
        "question": "Find players without a matching record in roster_entries.",
        "sql": "SELECT a.* FROM `players` a LEFT JOIN `roster_entries` l ON a.id = l.`player_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count roster_entries per teams, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `teams` b LEFT JOIN `roster_entries` l ON b.id = l.`team_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average minutes per roster_entries.",
        "sql": "SELECT l.id, AVG(d.`minutes`) AS average_value FROM `roster_entries` l LEFT JOIN `appearances` d ON l.id = d.`roster_entry_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Sum minutes per team and find players with no roster entry.",
        "sql": "SELECT a.name, b.name, l.status FROM `players` a JOIN `roster_entries` l ON a.id = l.`player_id` JOIN `teams` b ON b.id = l.`team_id` ORDER BY a.name;"
      },
      {
        "question": "Join players, roster_entries, teams, roster_checks and appearances to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`check_status`, d.`minutes` FROM `players` a JOIN `roster_entries` l ON a.id = l.`player_id` JOIN `teams` b ON b.id = l.`team_id` LEFT JOIN `roster_checks` e ON e.`roster_entry_id` = l.id LEFT JOIN `appearances` d ON d.`roster_entry_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join roster_entries, appearances and roster_checks; keep records with missing details.",
        "sql": "SELECT l.id, d.`minutes`, e.`check_status` FROM `roster_entries` l LEFT JOIN `appearances` d ON d.`roster_entry_id` = l.id LEFT JOIN `roster_checks` e ON e.`roster_entry_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_public",
    "title": "Public administration",
    "tables": [
      "residents",
      "offices",
      "cases",
      "case_updates",
      "districts",
      "district_offices",
      "case_decisions"
    ],
    "exercise": "Count cases per office and find residents without cases.",
    "join": "SELECT a.name, b.name, l.status FROM `residents` a JOIN `cases` l ON a.id = l.`resident_id` JOIN `offices` b ON b.id = l.`office_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `residents` ORDER BY name;"
      },
      {
        "question": "Find residents without a matching record in cases.",
        "sql": "SELECT a.* FROM `residents` a LEFT JOIN `cases` l ON a.id = l.`resident_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count cases per offices, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `offices` b LEFT JOIN `cases` l ON b.id = l.`office_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average days per cases.",
        "sql": "SELECT l.id, AVG(d.`days`) AS average_value FROM `cases` l LEFT JOIN `case_updates` d ON l.id = d.`case_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Count cases per office and find residents without cases.",
        "sql": "SELECT a.name, b.name, l.status FROM `residents` a JOIN `cases` l ON a.id = l.`resident_id` JOIN `offices` b ON b.id = l.`office_id` ORDER BY a.name;"
      },
      {
        "question": "Join residents, cases, offices, case_decisions and case_updates to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`decision_status`, d.`days` FROM `residents` a JOIN `cases` l ON a.id = l.`resident_id` JOIN `offices` b ON b.id = l.`office_id` LEFT JOIN `case_decisions` e ON e.`case_id` = l.id LEFT JOIN `case_updates` d ON d.`case_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join cases, case_updates and case_decisions; keep records with missing details.",
        "sql": "SELECT l.id, d.`days`, e.`decision_status` FROM `cases` l LEFT JOIN `case_updates` d ON d.`case_id` = l.id LEFT JOIN `case_decisions` e ON e.`case_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_manufacturing",
    "title": "Manufacturing",
    "tables": [
      "suppliers",
      "components",
      "purchase_orders",
      "deliveries",
      "inspectors",
      "inspector_components",
      "purchase_approvals"
    ],
    "exercise": "Compare delivered quantities by supplier and find components never ordered.",
    "join": "SELECT a.name, b.name, l.status FROM `suppliers` a JOIN `purchase_orders` l ON a.id = l.`supplier_id` JOIN `components` b ON b.id = l.`component_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `suppliers` ORDER BY name;"
      },
      {
        "question": "Find suppliers without a matching record in purchase_orders.",
        "sql": "SELECT a.* FROM `suppliers` a LEFT JOIN `purchase_orders` l ON a.id = l.`supplier_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count purchase_orders per components, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `components` b LEFT JOIN `purchase_orders` l ON b.id = l.`component_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average quantity per purchase_orders.",
        "sql": "SELECT l.id, AVG(d.`quantity`) AS average_value FROM `purchase_orders` l LEFT JOIN `deliveries` d ON l.id = d.`purchase_order_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Compare delivered quantities by supplier and find components never ordered.",
        "sql": "SELECT a.name, b.name, l.status FROM `suppliers` a JOIN `purchase_orders` l ON a.id = l.`supplier_id` JOIN `components` b ON b.id = l.`component_id` ORDER BY a.name;"
      },
      {
        "question": "Join suppliers, purchase_orders, components, purchase_approvals and deliveries to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`approval_status`, d.`quantity` FROM `suppliers` a JOIN `purchase_orders` l ON a.id = l.`supplier_id` JOIN `components` b ON b.id = l.`component_id` LEFT JOIN `purchase_approvals` e ON e.`purchase_order_id` = l.id LEFT JOIN `deliveries` d ON d.`purchase_order_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join purchase_orders, deliveries and purchase_approvals; keep records with missing details.",
        "sql": "SELECT l.id, d.`quantity`, e.`approval_status` FROM `purchase_orders` l LEFT JOIN `deliveries` d ON d.`purchase_order_id` = l.id LEFT JOIN `purchase_approvals` e ON e.`purchase_order_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_finance",
    "title": "Accounting",
    "tables": [
      "clients",
      "accounts",
      "transactions",
      "fees",
      "advisers",
      "adviser_accounts",
      "transaction_checks"
    ],
    "exercise": "Sum transaction amounts by account and identify accounts without transactions.",
    "join": "SELECT a.name, b.name, l.status FROM `clients` a JOIN `transactions` l ON a.id = l.`client_id` JOIN `accounts` b ON b.id = l.`account_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `clients` ORDER BY name;"
      },
      {
        "question": "Find clients without a matching record in transactions.",
        "sql": "SELECT a.* FROM `clients` a LEFT JOIN `transactions` l ON a.id = l.`client_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count transactions per accounts, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `accounts` b LEFT JOIN `transactions` l ON b.id = l.`account_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average amount per transactions.",
        "sql": "SELECT l.id, AVG(d.`amount`) AS average_value FROM `transactions` l LEFT JOIN `fees` d ON l.id = d.`transaction_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Sum transaction amounts by account and identify accounts without transactions.",
        "sql": "SELECT a.name, b.name, l.status FROM `clients` a JOIN `transactions` l ON a.id = l.`client_id` JOIN `accounts` b ON b.id = l.`account_id` ORDER BY a.name;"
      },
      {
        "question": "Join clients, transactions, accounts, transaction_checks and fees to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`check_status`, d.`amount` FROM `clients` a JOIN `transactions` l ON a.id = l.`client_id` JOIN `accounts` b ON b.id = l.`account_id` LEFT JOIN `transaction_checks` e ON e.`transaction_id` = l.id LEFT JOIN `fees` d ON d.`transaction_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join transactions, fees and transaction_checks; keep records with missing details.",
        "sql": "SELECT l.id, d.`amount`, e.`check_status` FROM `transactions` l LEFT JOIN `fees` d ON d.`transaction_id` = l.id LEFT JOIN `transaction_checks` e ON e.`transaction_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_events",
    "title": "Event management",
    "tables": [
      "attendees",
      "sessions",
      "registrations",
      "checkins",
      "speakers",
      "speaker_sessions",
      "registration_confirmations"
    ],
    "exercise": "Find sessions without registrations and count attendees per session.",
    "join": "SELECT a.name, b.name, l.status FROM `attendees` a JOIN `registrations` l ON a.id = l.`attendee_id` JOIN `sessions` b ON b.id = l.`session_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `attendees` ORDER BY name;"
      },
      {
        "question": "Find attendees without a matching record in registrations.",
        "sql": "SELECT a.* FROM `attendees` a LEFT JOIN `registrations` l ON a.id = l.`attendee_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count registrations per sessions, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `sessions` b LEFT JOIN `registrations` l ON b.id = l.`session_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average minutes per registrations.",
        "sql": "SELECT l.id, AVG(d.`minutes`) AS average_value FROM `registrations` l LEFT JOIN `checkins` d ON l.id = d.`registration_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Find sessions without registrations and count attendees per session.",
        "sql": "SELECT a.name, b.name, l.status FROM `attendees` a JOIN `registrations` l ON a.id = l.`attendee_id` JOIN `sessions` b ON b.id = l.`session_id` ORDER BY a.name;"
      },
      {
        "question": "Join attendees, registrations, sessions, registration_confirmations and checkins to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`confirmation_status`, d.`minutes` FROM `attendees` a JOIN `registrations` l ON a.id = l.`attendee_id` JOIN `sessions` b ON b.id = l.`session_id` LEFT JOIN `registration_confirmations` e ON e.`registration_id` = l.id LEFT JOIN `checkins` d ON d.`registration_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join registrations, checkins and registration_confirmations; keep records with missing details.",
        "sql": "SELECT l.id, d.`minutes`, e.`confirmation_status` FROM `registrations` l LEFT JOIN `checkins` d ON d.`registration_id` = l.id LEFT JOIN `registration_confirmations` e ON e.`registration_id` = l.id ORDER BY l.id;"
      }
    ]
  },
  {
    "database": "dm_transport",
    "title": "Public transport",
    "tables": [
      "drivers",
      "routes",
      "trips",
      "stop_events",
      "stations",
      "route_stations",
      "trip_checks"
    ],
    "exercise": "Calculate travel time by route and find trips without stop events.",
    "join": "SELECT a.name, b.name, l.status FROM `drivers` a JOIN `trips` l ON a.id = l.`driver_id` JOIN `routes` b ON b.id = l.`route_id` ORDER BY a.name;",
    "exercises": [
      {
        "question": "List all records alphabetically.",
        "sql": "SELECT * FROM `drivers` ORDER BY name;"
      },
      {
        "question": "Find drivers without a matching record in trips.",
        "sql": "SELECT a.* FROM `drivers` a LEFT JOIN `trips` l ON a.id = l.`driver_id` WHERE l.id IS NULL;"
      },
      {
        "question": "Count trips per routes, including those with zero matches.",
        "sql": "SELECT b.name, COUNT(l.id) AS total FROM `routes` b LEFT JOIN `trips` l ON b.id = l.`route_id` GROUP BY b.id, b.name ORDER BY total DESC;"
      },
      {
        "question": "Calculate the average minutes per trips.",
        "sql": "SELECT l.id, AVG(d.`minutes`) AS average_value FROM `trips` l LEFT JOIN `stop_events` d ON l.id = d.`trip_id` GROUP BY l.id ORDER BY average_value DESC;"
      },
      {
        "question": "Calculate travel time by route and find trips without stop events.",
        "sql": "SELECT a.name, b.name, l.status FROM `drivers` a JOIN `trips` l ON a.id = l.`driver_id` JOIN `routes` b ON b.id = l.`route_id` ORDER BY a.name;"
      },
      {
        "question": "Join drivers, trips, routes, trip_checks and stop_events to show statuses and measurements.",
        "sql": "SELECT a.name, b.name, l.id, e.`check_status`, d.`minutes` FROM `drivers` a JOIN `trips` l ON a.id = l.`driver_id` JOIN `routes` b ON b.id = l.`route_id` LEFT JOIN `trip_checks` e ON e.`trip_id` = l.id LEFT JOIN `stop_events` d ON d.`trip_id` = l.id ORDER BY a.name, l.id;"
      },
      {
        "question": "Join trips, stop_events and trip_checks; keep records with missing details.",
        "sql": "SELECT l.id, d.`minutes`, e.`check_status` FROM `trips` l LEFT JOIN `stop_events` d ON d.`trip_id` = l.id LEFT JOIN `trip_checks` e ON e.`trip_id` = l.id ORDER BY l.id;"
      }
    ]
  }
];
