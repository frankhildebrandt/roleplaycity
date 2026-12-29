package.path = "./?.lua;./?/init.lua;" .. package.path
require("tests.passengers.boarding")
require("tests.passengers.bus")
require("tests.passengers.exits")
require("tests.passengers.journey")
require("tests.passengers.windows")
if opus then require("tests.passengers.voice") end
if Rig then
    require("tests.passengers.pose")
    require("tests.passengers.transitions")
end
