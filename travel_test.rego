package travel_test

import data.travel

tool_call(cities) := {
        "attributes": {"request": {"http": {"method": "POST", "path": "/mcp"}}},
        "parsed_body": {"method": "tools/call", "params": {"arguments": {"cities": cities}}},
}

hotel_message(cities) := {
        "attributes": {"request": {"http": {"method": "POST", "path": "/hotel"}}},
        "parsed_body": {"params": {"message": {"parts": [{"data": {"cities": cities}}]}}},
}

list := {"Darjeeling": "Landslide warning"}

test_open_city_is_allowed if {
        travel.decision.allowed with input as tool_call(["Goa"]) with data.restricted_cities as list
}

test_restricted_city_is_refused if {
        not travel.decision.allowed with input as tool_call(["Goa", "Darjeeling"])
                with data.restricted_cities as list
}

test_restricted_city_is_refused_for_the_hotel_agent if {
        not travel.decision.allowed with input as hotel_message(["Darjeeling"])
                with data.restricted_cities as list
}

test_call_without_cities_is_refused if {
        not travel.decision.allowed with input as {
                "attributes": {"request": {"http": {"method": "POST", "path": "/mcp"}}},
                "parsed_body": {"method": "tools/call", "params": {"arguments": {}}},
        }
}