-- Whatever ends an offer early leaves everything where it was, and both learn the reason.
local Kit = require("tests.luggage")
local Scene = require("tests.handover.scene")
local Service = require("games.linden.handover.service")
local s = Scene.new()
local sim, ben, ida = s.sim, s.ben, s.ida
s:stock(ben, {haze = 5, spark = 3, pistol = 1})
s:stock(ida, {})
local before, hers = Scene.content(ben), Scene.content(ida)

local function unchanged(what)
    assert(Scene.content(ben) == before and Scene.content(ida) == hers, what)
    assert(not ben.handover and not ida.handover and not ben.state.pass and not ida.state.pass and not next(sim.service.handover.active), what)
end

local function offered() assert(s:offer(ben.economy.pocket, "haze", 1):match("^sent"), s:told(ben)) end

local function home()
    for _, player in ipairs({ben, ida}) do
        local state = player.state
        state.cuffs, state.device, state.carry, state.floor, player.device, player.speed = nil, nil, nil, 0, nil, 0
        state.ragdoll, player.economy.rest = nil, 0
    end
    s:put(ida, Scene.field.x, Scene.field.z + 32)
    s:face(ben, ida)
end

-- Before the consent.
offered()
s:pass(ida, "decline")
s:both("end declined")
unchanged("declined")
offered()
s:pass(ben, "decline")
assert(ben.handover)
s:pass(ben, "cancel")
s:both("end cancelled")
offered()
s:run(Service.wait + 0.2)
s:both("end timeout")
unchanged("timeout")
s:pass(ida, "accept")
assert(not s:told(ida) and not ida.state.pass)

-- Between the consent and the contact, and while an offer is still open.
local function away() s:put(ida, Scene.field.x, Scene.field.z + 40) end
local function wall() ida.state.floor = 1 end
local function load()
    s:change(ida, function(e)
        e.pocket = Kit.fill("pocket", {spirit = 16})
        for _, hand in ipairs({"left", "right"}) do Kit.wear(e, hand, require("games.linden.economy.bags").article("bat")) end
    end)
end
local ends = {
    {"far", away}, {"far", wall}, {"busy", function() ben.state.cuffs = 1 end}, {"busy", function() ida.state.cuffs = 2 end},
    {"busy", function() ida.state.device = 1 end}, {"busy", function() ben.state.carry = 3 end},
    {"changed", function() s:stock(ben, {haze = 4, spark = 3, pistol = 1}) end},
    {"changed", function() s:stock(ben, {spark = 3, pistol = 1}) end},
    {"full", load}, {"error", function() s.f.store.failed = true end},
}
for i, entry in ipairs(ends) do
    for _, started in ipairs({false, true}) do
        home()
        s:stock(ben, {haze = 5, spark = 3, pistol = 1})
        s:stock(ida, {})
        offered()
        if started then
            s:pass(ida, "accept")
            s:both("begin")
            s:run(0.3)
        end
        s.f.sent = {}
        entry[2]()
        local mine, theirs = Scene.content(ben), Scene.content(ida)
        if not started then s:pass(ida, "accept") end
        s:run(Service.contact + 0.2)
        s:both("end " .. entry[1])
        s.f.store.failed = nil
        assert(Scene.content(ben) == mine and Scene.content(ida) == theirs, i .. entry[1])
        assert(not ben.handover and not ida.handover and not ben.state.pass and not ida.state.pass)
    end
end

-- What cannot even be asked for.
home()
s:stock(ben, {haze = 5, spark = 3, pistol = 1})
s:stock(ida, {})
local function refused(reason, message)
    ben.nextHandover = nil
    s:pass(ben, message or ("offer %d %s 0"):format(ida.id, Kit.at(ben.economy.pocket, "haze")))
    assert(s:told(ben) == "refused " .. reason, tostring(s:told(ben)) .. " instead of " .. reason)
    assert(not s:told(ida) and not ben.handover)
end
refused("invalid", "offer")
refused("invalid", "offer 4 pocket 1 -1")
refused("invalid", "offer 4 pocket 0 1")
refused("offline", "offer 99 pocket 1 0")
refused("far", "offer " .. ben.id .. " pocket 1 0")
refused("changed", "offer " .. ida.id .. " pocket 1 9")
refused("changed", "offer " .. ida.id .. " nothing 1 0")
refused("changed", "offer " .. ida.id .. " locker 1 0")
refused("changed", "offer " .. ida.id .. " pocket 99 0")
away()
refused("far")
home()
ben.state.cuffs = 2
refused("busy")
ben.state.cuffs = nil
ida.economy.rest, ida.state.ragdoll = 100, true
refused("busy")
home()
offered()
s:pass(ben, ("offer %d pocket 1 0"):format(ida.id))
assert(s:told(ben) == "refused wait")
ben.nextHandover = nil
s:pass(ben, ("offer %d pocket 1 0"):format(ida.id))
assert(s:told(ben) == "refused busy")
s:pass(ida, "decline")

-- A collapse and a lost connection, before and after the contact. Nothing exists twice or not at all.
local function count() return Scene.total("haze", ben, ida) end
offered()
s:pass(ida, "accept")
s:run(0.3)
require("games.linden.economy.recovery").collapse(sim.service, ben)
s:both("end busy")
assert(count() == 5)
home()
for _, leaver in ipairs({"ben", "ida"}) do
    for _, met in ipairs({false, true}) do
        home()
        s:stock(ben, {haze = 5})
        s:stock(ida, {})
        offered()
        s:pass(ida, "accept")
        s:run(met and Service.contact + 0.2 or 0.3)
        assert((ben.state.passed == true) == met)
        local gone, other = s[leaver], leaver == "ben" and ida or ben
        sim:leave(gone.id)
        assert(s:told(other) == (met and "end done" or "end offline"), s:told(other))
        assert(not other.handover and not other.state.pass)
        s.f:join(gone.id, gone.name)
        s[leaver] = sim.players[gone.id]
        ben, ida = s.ben, s.ida
        assert(count() == 5 and Scene.total("haze", ida) == (met and 1 or 0), leaver)
    end
end
s:close()
