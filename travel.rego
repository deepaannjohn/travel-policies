# Compliance rule: nobody may travel to a restricted city.
# The list of cities is in data.json.
package travel

# If nothing below says yes, the answer is no.
default decision := {
        "allowed": false,
        "http_status": 403,
        "body": "Refused by the travel policy",
}

request := input.attributes.request.http

# Requests without a city list: reading the agent card, or listing the tools.
decision := {"allowed": true} if request.method in {"GET", "DELETE"}

decision := {"allowed": true} if {
        startswith(request.path, "/mcp")
        is_string(input.parsed_body.method)
        input.parsed_body.method != "tools/call"
}

# Requests with a city list: allowed if no city is restricted.
decision := {"allowed": true} if {
        is_array(cities)
        count(restricted) == 0
}

decision := {"allowed": false, "http_status": 403, "body": reason} if {
        count(restricted) > 0
        reason := sprintf("Travel is not allowed to %s", [concat(", ", restricted)])
}

restricted contains text if {
        some city in cities
        why := data.restricted_cities[city]
        text := sprintf("%s (%s)", [city, why])
}

# Where the city list is, in an MCP tool call and in an A2A message.
cities := input.parsed_body.params.arguments.cities if startswith(request.path, "/mcp")

cities := input.parsed_body.params.message.parts[0].data.cities if startswith(request.path, "/hotel")