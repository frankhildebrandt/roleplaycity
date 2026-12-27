local found = false
local suites = {"world", "seating", "streaming", "island", "island_map", "objects", "cafe", "workshop",
                "venues", "environment", "station", "autohaus", "kneipe", "krankenhaus", "motel",
                "polizei", "restaurant", "shop",
                "protocol", "rigid", "controls", "identity", "editor", "motion", "audio", "network", "contacts", "phone", "capacity",
                "lookout", "activation", "corners", "nature", "facades", "visibility", "accessories", "cosmetics",
                "doors", "profiles", "baudi_haus", "baudi_hof", "baudi_markt", "mode_haus", "mode_salon", "friseur",
                "characters", "settings", "hair", "hair_picker",
                "hair_motion", "prop_catalog", "gestures"}
if dedicated then suites = {"protocol", "network", "capacity", "profiles", "rigid"} end
if arg[2] == "admissions" then suites = {"admissions"} end
for _, suite in ipairs(suites) do
    if not arg[2] or arg[2] == suite then
        found = true
        require("tests." .. suite)
        print("PASS " .. suite)
    end
end
assert(found, "Unknown test suite")
