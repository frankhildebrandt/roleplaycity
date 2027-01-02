local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Money = require("games.linden.economy.money")
local Scene = require("tests.cast.scene")
local Wounds = require("games.linden.combat.wounds")
-- The death of the main figure ends that one alone. The account goes on with any other.
local s = Scene.new()
local sim = s.sim
local second = s:create("Mila Sand", 41)
second.economy.cash = 55
local saved = assert(Game.profile.encode(second))
assert(s:figure("play 1") == nil)

local function collapse()
    local me = s:player(1)
    for id = 1, 4 do s:player(id).economy.hunger, s:player(id).economy.thirst = 0, 0 end
    Wounds.inflict(sim.service, me, 100, "shot")
    assert(me.economy.rest > 0)
    return me
end

-- A new connection, without the registration that the other tests get for free.
local function login()
    local roles = s:player(1).teamRoles
    sim:leave(1)
    s.f:join(1, "Test", true)
    s:grant(1, roles)
end

local function consent()
    s:ask(1, "fate end ask")
    sim.tick = sim.tick + 60
    s:ask(1, "fate end yes")
end

local first = collapse()
assert(s:figure("play 2") == "hurt", "Nobody runs away from an injury")
consent()
assert(first.dead and s:player(1) == first)
local entry = sim.service.fates.register:death("Test:0")
assert(entry.account == "Test" and not sim.service.fates.register:death(second.name .. ":0"))

-- The registration of the next figure leads to the others as well.
sim.tick = sim.tick + 61
s.server:receive(1, 0, "depart")
local draft = s:player(1)
assert(draft ~= first and not draft.created and draft.account == "Test" and s:inbox(1).cast)
assert(s:figure("back") == nil)
assert(s:player(1).name == second.name and Game.profile.encode(s:player(1)) == saved)
assert(s:figure("main 2") == "main" and s:figures() == "Test West [Mila Sand*]")
s:rejoin(1)
assert(s:player(1).characterName == "Mila Sand")

-- The place of the dead figure is free for a new one.
assert(s:figure("play 1") == nil and not s:player(1).created)
local heir = s:register("Lotte Kruse", 30)
assert(heir.number ~= first.number and heir.line == 1 and s:figures() == "[Lotte Kruse] Mila Sand*")

-- A further figure dies with its own log, still under the account.
assert(s:figure("play 2") == nil)
collapse()
consent()
entry = sim.service.fates.register:death(second.name .. ":0")
assert(entry.account == "Test" and entry.person == "Mila Sand")
login()
assert(s:player(1).name == second.name and not s:player(1).created, "A login goes on with the next figure")
assert(s:player(1).economy.cash == Money.cash)
assert(s:figure("back") == nil and s:player(1).characterName == "Lotte Kruse")

-- It is the same one however the player gets there.
assert(s:figure("main 1") == "main")
collapse()
consent()
assert(s:figure("main 2") == "main")
login()
assert(s:player(1).name == second.name and s:figure("play 1") == nil)
assert(not s:player(1).created and s:player(1).economy.cash == Money.cash and s:player(1).line == 2)
heir = s:register("Lotte Kruse", 31)

-- Two dead figures in a row do not hide the third one.
assert(s:figure("main 1") == "main")
s:create("Ove Brandt", 63)
for _, number in ipairs({2, 1}) do
    assert(s:figure("play " .. number) == nil)
    if not s:player(1).created then s:register("Mila Sand", 41) end
    collapse()
    consent()
    sim.tick = sim.tick + 61
    s.server:receive(1, 0, "depart")
end
assert(not s:player(1).created and s:figure("back") == nil)
assert(not s:player(1).created and s:player(1).name == second.name and s:figure("back") == nil)
assert(s:player(1).characterName == "Ove Brandt" and s:figure("back") == "gone")
assert(s:figure("play 1") == nil)
heir = s:register("Lotte Kruse", 32)

-- The project leadership finds every figure by the account. A guest role can neither be marked nor die.
s:grant(1, {gamemaster = true})
s:direct("run role 30 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers", "started")
s:grant(3, {leadership = true})
s:ask(3, "fate find test")
local list = table.concat(s:heard(3, "^fate list"))
assert(list:find("Lotte Kruse", 1, true) and list:find("Mila Sand", 1, true), list)
s:ask(3, "fate find Jonte")
assert(not table.concat(s:heard(3, "^fate list")):find("Ahlers", 1, true))
s:ask(3, "fate flag " .. s:player(1).number .. " Vereinbart")
assert(#s:heard(3, "^fate refused gone") == 1)
local guest = collapse()
consent()
assert(not guest.dead and s:player(1) == guest and #s:heard(1, "^fate failed") == 1)
s:direct("stop role", "ended")
assert(s:player(1).characterName == "Lotte Kruse" and not s:player(1).dead and s:player(1).economy.rest == 0)
