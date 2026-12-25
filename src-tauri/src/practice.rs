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
