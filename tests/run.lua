local found = false
local suites = {"world", "seating", "streaming", "island", "island_map", "objects", "cafe", "workshop",
                "venues", "environment", "station", "autohaus", "kneipe", "krankenhaus", "motel",
                "polizei", "restaurant", "shop",
                "protocol", "controls", "identity", "editor", "motion", "audio", "network", "contacts", "phone", "capacity"}
for _, suite in ipairs(suites) do
    if not arg[2] or arg[2] == suite then
        found = true
        require("tests." .. suite)
        print("PASS " .. suite)
    end
end
assert(found, "Unknown test suite")
