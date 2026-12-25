pub fn script(name: &str) -> Option<&'static str> {
    match name {
        "dm_university" => Some(include_str!("../../practice/dm_university.sql")),
        "dm_company" => Some(include_str!("../../practice/dm_company.sql")),
        "dm_projects" => Some(include_str!("../../practice/dm_projects.sql")),
        "dm_retail" => Some(include_str!("../../practice/dm_retail.sql")),
        "dm_library" => Some(include_str!("../../practice/dm_library.sql")),
        "dm_logistics" => Some(include_str!("../../practice/dm_logistics.sql")),
        "dm_hotel" => Some(include_str!("../../practice/dm_hotel.sql")),
        "dm_restaurant" => Some(include_str!("../../practice/dm_restaurant.sql")),
        "dm_healthcare" => Some(include_str!("../../practice/dm_healthcare.sql")),
        "dm_sports" => Some(include_str!("../../practice/dm_sports.sql")),
        "dm_public" => Some(include_str!("../../practice/dm_public.sql")),
        "dm_manufacturing" => Some(include_str!("../../practice/dm_manufacturing.sql")),
        "dm_finance" => Some(include_str!("../../practice/dm_finance.sql")),
        "dm_events" => Some(include_str!("../../practice/dm_events.sql")),
        "dm_transport" => Some(include_str!("../../practice/dm_transport.sql")),
        _ => None,
    }
}

pub fn migration(name: &str) -> Option<&'static str> {
    match name {
        "dm_university" => Some(include_str!("../../practice/migrations/dm_university.sql")),
        "dm_company" => Some(include_str!("../../practice/migrations/dm_company.sql")),
        "dm_projects" => Some(include_str!("../../practice/migrations/dm_projects.sql")),
        "dm_retail" => Some(include_str!("../../practice/migrations/dm_retail.sql")),
        "dm_library" => Some(include_str!("../../practice/migrations/dm_library.sql")),
        "dm_logistics" => Some(include_str!("../../practice/migrations/dm_logistics.sql")),
        "dm_hotel" => Some(include_str!("../../practice/migrations/dm_hotel.sql")),
        "dm_restaurant" => Some(include_str!("../../practice/migrations/dm_restaurant.sql")),
        "dm_healthcare" => Some(include_str!("../../practice/migrations/dm_healthcare.sql")),
        "dm_sports" => Some(include_str!("../../practice/migrations/dm_sports.sql")),
        "dm_public" => Some(include_str!("../../practice/migrations/dm_public.sql")),
        "dm_manufacturing" => Some(include_str!("../../practice/migrations/dm_manufacturing.sql")),
        "dm_finance" => Some(include_str!("../../practice/migrations/dm_finance.sql")),
        "dm_events" => Some(include_str!("../../practice/migrations/dm_events.sql")),
        "dm_transport" => Some(include_str!("../../practice/migrations/dm_transport.sql")),
        _ => None,
    }
}

pub fn added_table(name: &str) -> Option<&'static str> {
    match name {
        "dm_university" => Some("attendance"),
        "dm_company" => Some("assignment_reviews"),
        "dm_projects" => Some("allocation_reviews"),
        "dm_retail" => Some("order_payments"),
        "dm_library" => Some("loan_reminders"),
        "dm_logistics" => Some("shipment_inspections"),
        "dm_hotel" => Some("booking_payments"),
        "dm_restaurant" => Some("order_payments"),
        "dm_healthcare" => Some("appointment_followups"),
        "dm_sports" => Some("roster_checks"),
        "dm_public" => Some("case_decisions"),
        "dm_manufacturing" => Some("purchase_approvals"),
        "dm_finance" => Some("transaction_checks"),
        "dm_events" => Some("registration_confirmations"),
        "dm_transport" => Some("trip_checks"),
        _ => None,
    }
}

pub fn enrichment(name: &str) -> Option<(&'static str, &'static str)> {
    match name {
        "dm_university" => Some(("students", include_str!("../../practice/enrichment/dm_university.sql"))),
        "dm_company" => Some(("employees", include_str!("../../practice/enrichment/dm_company.sql"))),
        "dm_projects" => Some(("consultants", include_str!("../../practice/enrichment/dm_projects.sql"))),
        "dm_retail" => Some(("customers", include_str!("../../practice/enrichment/dm_retail.sql"))),
        "dm_library" => Some(("members", include_str!("../../practice/enrichment/dm_library.sql"))),
        "dm_logistics" => Some(("customers", include_str!("../../practice/enrichment/dm_logistics.sql"))),
        "dm_hotel" => Some(("guests", include_str!("../../practice/enrichment/dm_hotel.sql"))),
        "dm_restaurant" => Some(("customers", include_str!("../../practice/enrichment/dm_restaurant.sql"))),
        "dm_healthcare" => Some(("patients", include_str!("../../practice/enrichment/dm_healthcare.sql"))),
        "dm_sports" => Some(("players", include_str!("../../practice/enrichment/dm_sports.sql"))),
        "dm_public" => Some(("residents", include_str!("../../practice/enrichment/dm_public.sql"))),
        "dm_manufacturing" => Some(("suppliers", include_str!("../../practice/enrichment/dm_manufacturing.sql"))),
        "dm_finance" => Some(("clients", include_str!("../../practice/enrichment/dm_finance.sql"))),
        "dm_events" => Some(("attendees", include_str!("../../practice/enrichment/dm_events.sql"))),
        "dm_transport" => Some(("drivers", include_str!("../../practice/enrichment/dm_transport.sql"))),
        _ => None,
    }
}
