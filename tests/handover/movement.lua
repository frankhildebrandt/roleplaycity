-- The picture of a finished trade: both turn to each other, the hands meet, and everything that interrupts it leaves no trace.
local Scene = require("tests.handover.scene")
local Service = require("games.linden.handover.service")
local s = Scene.new()
local ben, ida, display = s.ben, s.ida, s.sim.service.handover

local function over(name)
    for _, player in ipairs({ben, ida}) do
        for _, key in ipairs({"pass", "passPeer", "passLeft", "passGood", "passed"}) do assert(player.state[key] == nil, (name or "") .. " " .. key) end
        assert(not player.handover)
    end
    assert(not next(display.active))
end

ben.yaw = 1
display:show(ben, ida, "pack")
assert(ben.state.pass == 1 and ida.state.pass == 2 and ben.state.passPeer == ida.id and ida.state.passPeer == ben.id)
assert(ben.state.passGood == "pack" and ida.state.passGood == "pack" and math.abs(ben.yaw) < 1e-6)
s:run(Service.contact - 0.2)
assert(not ben.state.passed)
s:run(0.4)
assert(ben.state.passed and ida.state.passed)
s:run(Service.length - Service.contact)
over()

-- Seats decide where somebody looks, and a full right hand leaves the movement to the left one.
ben.state.sitting, ben.yaw = true, 2
ben.standing = {x = ben.x, z = ben.z, yaw = 2}
s:change(ben, function(e) e.worn.slots[4] = require("games.linden.economy.bags").article("bat") end)
display:show(ben, ida)
assert(ben.yaw == 2 and ben.state.passLeft and not ida.state.passLeft and not ben.state.passGood)
display:interrupt(ida)
over()

-- Somebody on the same bench to the left gets the left hand, to the right or ahead the right one.
s:stock(ben, {})
for yaw, side in pairs({[0] = false, [math.pi / 2] = false, [-math.pi / 2] = true}) do
    ben.yaw, ben.standing.yaw = yaw, yaw
    s:put(ida, ben.x, ben.z - 1.2)
    display:show(ben, ida)
    assert((ben.state.passLeft or false) == side and not ida.state.passLeft, yaw)
    display:interrupt(ben)
end
ben.state.sitting = false
s:face(ben, ida)

for name, change in pairs({
    cuffs = function() ida.state.cuffs = 2 end, phone = function() ben.state.device = 1 end,
    gesture = function() ben.state.wave, ben.state.emote = 2, 2 end,
    distance = function() s:put(ida, Scene.field.x, Scene.field.z + 60) end,
    leaving = function() s.sim:leave(ida.id) end,
}) do
    display:show(ben, ida)
    change()
    s:run(0.2)
    over(name)
    if name == "leaving" then ida = s.f:join(4, "Ida") end
    ida.state.cuffs, ben.state.device, ben.device, ben.state.wave, ben.state.emote = nil, nil, nil, 0, nil
    s:put(ida, Scene.field.x, Scene.field.z + 32)
    s:face(ben, ida)
end
s:close()
