local Scene = require("tests.gamemaster.scene")
-- Only a verified game master reaches the tools, and nobody else gets as much as an answer.
local s = Scene.new()
local requests = {"view", "run weather storm 0 10", "run clock 60 0 10", "run notice all 0 5 Amt\tHallo",
    "run role 30 " .. s:player(2).state.look .. " Jonte Ahlers", "scene Abend", "keep 1 clock 60 0 10", "play 1 1 clock 60 0 10",
    "cut 1 1 clock 60 0 10", "remove 1", "stop weather", "stop role", "stop notice 1", "nonsense", ""}

local function untouched()
    return not next(s.tools.sky.active) and #s.tools.announcements.list == 0 and #s.tools.scenes.list == 0
        and #s.tools.journal.list == 0
end

for _, roles in ipairs({{}, {team = true, support = true, moderation = true, development = true, leadership = true}}) do
    s:grant(2, roles)
    assert(not s:inbox(2).direction)
    for _, request in ipairs(requests) do
        assert(s:ask(2, "direct " .. request) == nil and #s:heard(2, "direct") == 0, request)
    end
    assert(untouched() and not s:player(2).guest)
end

-- A role without a registered figure is not enough.
local draft = s.f:join(5, "Rieke", true)
s:grant(5, {gamemaster = true})
assert(not draft.created and not s:inbox(5).direction and s:ask(5, "direct view") == nil)

-- Broken requests of a game master change nothing either.
assert(s:inbox(1).direction)
for _, request in ipairs({"run", "run weather", "run weather snow 0 10", "run weather rain 601 10", "run weather rain 0 0",
    "run weather rain 0 241", "run clock 1440 0 10", "run clock -1 0 10", "run clock 1e3 0 10", "run notice mars 0 5 A\tB",
    "run notice near 5 5 A\tB", "run notice all 0 5 \tB", "run notice all 0 5 A\t", "run notice all 0 5 A\tB\tC",
    "run notice all 0 5 " .. ("A"):rep(33) .. "\tB", "run notice all 0 5 A\t" .. ("B"):rep(2000), "run role 17 x Jo Ahl",
    "run role 30 zz Jonte Ahlers", "run role 30 " .. s:player(2).state.look .. " ", "scene  ", "scene " .. ("x"):rep(33)}) do
    s:direct(request, "invalid")
end
for _, request in ipairs({"keep 9 clock 60 0 10", "keep x", "play 1 1", "cut 1 1", "remove 1", "stop weather", "stop role",
    "stop notice 1", "stop", "stop money"}) do
    s:direct(request, "gone")
end
for _, request in ipairs({"", "money 5", "RUN weather rain 0 10"}) do s:direct(request, nil) end
assert(untouched())

-- Two requests at once are one too many.
s:direct("run weather rain 0 10", "started")
s.sim.tick = s.sim.tick - 15
s:direct("run weather storm 0 10", "wait")
assert(s.tools.sky.active.weather.order.sky == "rain")

-- Without the role the tools close, and what was set off still ends by itself.
s:grant(1, {})
assert(not s:inbox(1).direction and s:ask(1, "direct view") == nil and s:ask(1, "direct stop weather") == nil)
s:wait(601)
assert(not s.tools.sky.active.weather)
