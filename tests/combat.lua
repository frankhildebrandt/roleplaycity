require("tests.combat.codec")
require("tests.combat.server")
require("tests.combat.care")
require("tests.combat.network")
if not dedicated then
    require("tests.combat.control")
    require("tests.combat.armed")
end
