local Scene = require("tests.cast.scene")
-- Only the verified role of the team opens the choice, and nobody else gets as much as an answer.
local s = Scene.new()
local cast = s.sim.service.cast
assert(s:inbox(1).cast and s:figures() == "[Test West*]" and not next(cast.accounts))

for _, roles in ipairs({{}, {support = true, moderation = true, development = true, leadership = true, gamemaster = true}}) do
    s:grant(1, roles)
    assert(not s:inbox(1).cast)
    for _, request in ipairs({"new", "play 1", "back", "main 1", ""}) do
        local before = s:player(1)
        assert(s:figure(request) == nil and #s:heard(1, "figure") == 0 and s:player(1) == before, request)
    end
end
s:grant(1, {team = true})
assert(s:inbox(1).cast and not s:inbox(2).cast)

-- Broken and impossible requests change nothing.
local me = s:player(1)
for _, request in ipairs({"", "money", "new x", "play x", "play -1", "main 1 2", "NEW"}) do
    assert(s:figure(request) == nil and s:player(1) == me, request)
end
for _, request in ipairs({"play", "play 1", "play 2", "play 99999999999999999999", "main 7", "back"}) do
    assert(s:figure(request) == "gone" and s:player(1) == me, request)
end

-- What a logout would take away has to be settled first.
local function refused(status, change, back)
    change(me)
    assert(s:figure("new") == status and s:player(1) == me, status)
    back(me)
end
refused("hurt", function(p) p.economy.rest = 5 end, function(p) p.economy.rest = 0 end)
refused("busy", function(p) p.state.cuffs = 1 end, function(p) p.state.cuffs = nil end)
refused("vehicle", function(p) p.rental = {} end, function(p) p.rental = nil end)
refused("error", function(p) p.economy.cash = 1 s.f.store.failed = true end, function() s.f.store.failed = false end)

-- Two requests at once are one too many, also across the change of the figure.
assert(s:figure("new") == nil)
s.sim.tick = s.sim.tick - 61
assert(s:figure("back") == "wait")
assert(s:figure("back") == nil and s:player(1).characterName == "Test West")

-- Losing the role closes the choice. The figure stays until the next login.
s:create("Mila Sand", 41)
s:grant(1, {})
assert(not s:inbox(1).cast and s:figure("play 1") == nil and s:player(1).characterName == "Mila Sand")
s:rejoin(1)
assert(s:player(1).characterName == "Test West")

-- A guest role and a hidden figure come first.
s:grant(1, {team = true, gamemaster = true})
s:direct("run hide", "started")
assert(s:figure("play 2") == "away")
s:direct("stop hide", "ended")
s:direct("run role 30 " .. s:player(2).state.look .. " Jonte Ahlers", "started")
local guest = s:player(1)
assert(not s:figure("new") and not s:figure("play 2") and s:player(1) == guest and not s:inbox(1).cast)
s:direct("stop role", "ended")
assert(s:player(1).characterName == "Test West" and s:figures() == "[Test West*] Mila Sand")
