-- All parts, or only one: roleplaycity-server test cast lives
for _, part in ipairs({"rights", "lives", "main", "login", "account", "death", "phone", "business", "goods", "garage"}) do
    if not arg[3] or arg[3] == part then require("tests.cast." .. part) end
end
