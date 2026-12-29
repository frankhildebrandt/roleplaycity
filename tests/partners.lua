require("tests.partners.state")
require("tests.partners.consent")
require("tests.partners.handover")
require("tests.partners.crowd")
if not dedicated then
    require("tests.partners.ui")
    require("tests.partners.pose")
    require("tests.partners.camera")
end
if arg[3] ~= "local" then require("tests.partners.network") end
