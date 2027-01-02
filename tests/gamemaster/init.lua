-- All parts, or only one: roleplaycity-server test gamemaster role
for _, part in ipairs({"rights", "announcements", "sky", "scenes", "role", "theft", "lodging", "hidden", "unseen", "ending", "goods", "garage", "fines"}) do
    if not arg[3] or arg[3] == part then require("tests.gamemaster." .. part) end
end
