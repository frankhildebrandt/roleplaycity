-- Cuffs together with the ways of sitting, lying and dancing, as the server sees them.
local Game = require("games.linden")
local Doors = require("games.linden.doors")
local Dance = require("games.linden.gestures.dance")
local Poles = require("games.linden.poles")
local Postures = require("games.linden.postures")
local Scene = require("tests.police.scene")
local s = Scene.new()
local sim, ben = s.sim, s.ben
local function act(action)
    sim.tick = sim.tick + 30
    return sim:action(ben, action)
end

-- A running dance ends at once, on the street as well as at a pole, and no other one begins.
for _, place in ipairs({{x = Scene.field.x, z = Scene.field.z, dance = 13}, {x = Poles[1].x + 0.5, z = Poles[1].z + 0.3, dance = 38}}) do
    s:put(ben, place.x, place.z)
    ben.state.floor = 0
    assert(act("emote:" .. place.dance) and Dance.current(ben.state) == place.dance)
    s.police.bonds:cuff(ben, 2)
    assert(not Dance.current(ben.state) and not ben.dance and ben.state.wave == 0)
    for id = 1, Dance.last do assert(not act("emote:" .. id) and not Dance.available(ben), id) end
    assert(not act("wave") and not act("watch") and not act("take"))
    s.police.bonds:cuff(ben)
end

-- Sitting and lying stay possible with every pose, and the cuffs stay on.
local support = Postures.support
for kind, list in pairs({seat = Postures.seat, bed = Postures.bed}) do
    Postures.support = function() return {kind = kind, has = setmetatable({}, {__index = function() return true end})} end
    s:put(ben, Scene.field.x, Scene.field.z)
    ben.state.sitting, ben.state.bed = kind == "seat", kind == "bed" and 1 or nil
    s.police.bonds:cuff(ben, 1)
    for _, id in ipairs(list) do assert(act("pose:" .. id) and ben.state.pose == id and ben.state.cuffs == 1, id) end
    assert(act("pose:0") and not ben.state.pose)
    s.police.bonds:cuff(ben)
end
Postures.support, ben.state.sitting, ben.state.bed = support, false, nil

-- Hands behind the back open a door only without the police around, so nobody is locked in for good.
local Restraint = require("games.linden.police.restraint")
local interaction, toggle = Game.interaction, Doors.toggle
local opened
Game.interaction = function() return "open", {id = 1, x = ben.x, z = ben.z} end
Doors.toggle = function() opened = true return true end
for _, case in ipairs({{1, 3, true}, {2, 3, false}, {1, 40, true}, {2, 40, true}}) do
    s.police.bonds:cuff(ben, case[1])
    for i, officer in ipairs({s.chief, s.officer}) do s:put(officer, ben.x + case[2] + i, ben.z) end
    opened = false
    act("use")
    assert(opened == case[3], ("cuffs %d, police %d m away"):format(case[1], case[2]))
    s.police.bonds:cuff(ben)
end
Game.interaction, Doors.toggle = interaction, toggle
assert(not Restraint.reaches({cuffs = 2}, "hoist", false))
s:close()
