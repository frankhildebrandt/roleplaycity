require("tests.diving.sites")
require("tests.diving.scenery")
require("tests.diving.codec")
require("tests.diving.movement")
require("tests.diving.breath")
if not dedicated then
    require("tests.diving.controls")
    require("tests.diving.pose")
    require("tests.diving.view")
    require("tests.diving.feedback")
end
require("tests.diving.network")
