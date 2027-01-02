-- Both figures are on the disk as soon as the hands have met. A crash right before or after never doubles the thing.
local Profiles = require("engine.profiles")
local Scene = require("tests.handover.scene")
local Service = require("games.linden.handover.service")

local function crash(seconds, expected)
    local directory = os.tmpname()
    os.remove(directory)
    assert(os.ensureDirectory(directory))
    local s = Scene.new(Profiles.new(directory))
    s:stock(s.ben, {haze = 4})
    s:stock(s.ida, {haze = 1})
    assert(s:offer(s.ben.economy.pocket, "haze", 3):match("^sent"))
    s:pass(s.ida, "accept")
    s:run(seconds)
    local names = {}
    for _, player in pairs(s.sim.players) do names[#names + 1] = player.name end
    local reboot = require("tests.economy.fixture").new(Profiles.new(directory))
    local ben, ida = reboot:join(3, s.ben.name), reboot:join(4, s.ida.name)
    assert(not ben.state.pass and not ida.state.pass)
    assert(Scene.total("haze", ben) == 4 - expected and Scene.total("haze", ida) == 1 + expected, seconds)
    for _, name in ipairs(names) do os.remove(s.f.store:path(name)) end
    os.remove(directory)
end

crash(Service.contact - 0.3, 0)
crash(Service.contact + 0.2, 3)
