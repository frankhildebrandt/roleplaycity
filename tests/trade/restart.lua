-- A crash before the second confirmation leaves both as they were, one after it finds both with the result.
local Profiles = require("engine.profiles")
local Scene = require("tests.trade.scene")
local Service = require("games.linden.trade.service")

local function crash(booked)
    local directory = os.tmpname()
    os.remove(directory)
    assert(os.ensureDirectory(directory))
    local s = Scene.new(Profiles.new(directory))
    s:stock(s.ben, {haze = 4})
    s:stock(s.ida, {spark = 2})
    s:open()
    local wallet, hers = s.ben.economy.cash, s.ida.economy.cash
    assert(not s:put(s.ben, s.ben.economy.pocket, "haze", 3) and not s:put(s.ida, s.ida.economy.pocket, "spark") and not s:pay(s.ida, 900))
    s:run(Service.settle + 0.1)
    s:confirm(s.ida)
    if booked then s:confirm(s.ben) end
    local names = {}
    for _, player in pairs(s.sim.players) do names[#names + 1] = player.name end
    local reboot = require("tests.economy.fixture").new(Profiles.new(directory))
    local ben, ida = reboot:join(3, s.ben.name), reboot:join(4, s.ida.name)
    assert(Scene.total("haze", ben) == (booked and 1 or 4) and Scene.total("haze", ida) == (booked and 3 or 0))
    assert(Scene.total("spark", ben) == (booked and 2 or 0) and Scene.total("spark", ida) == (booked and 0 or 2))
    assert(ben.economy.cash == wallet + (booked and 900 or 0) and ida.economy.cash == hers - (booked and 900 or 0))
    for _, name in ipairs(names) do os.remove(s.f.store:path(name)) end
    os.remove(directory)
end

crash(false)
crash(true)
