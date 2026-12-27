local found = false
for _, suite in ipairs({"world", "seating", "streaming", "protocol", "controls", "editor", "audio", "network", "capacity"}) do
    if not arg[2] or arg[2] == suite then
        found = true
        require("tests." .. suite)
        print("PASS " .. suite)
    end
end
assert(found, "Unknown test suite")
