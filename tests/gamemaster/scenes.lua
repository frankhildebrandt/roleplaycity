local Scene = require("tests.gamemaster.scene")
-- Prepared steps keep their order, run on their own and are shared by all game masters.
local s = Scene.new()
s:grant(2, {gamemaster = true})
s:direct("scene Sturmnacht am Hafen", "created")
for _, order in ipairs({"weather storm 120 30", "clock 1380 60 30", "notice lindenholm 0 30 Hafenamt\tBleibt in den Häusern!"}) do
    s:direct("keep 1 " .. order, "kept")
end
s:direct("keep 1 weather snow 0 10", "invalid")
assert(not next(s.tools.sky.active) and #s.tools.announcements.list == 0, "Preparing sets nothing off")
s:direct("view", nil)
for _, id in ipairs({1, 2}) do
    local scene = s:inbox(id).direction.scenes[1]
    assert(scene.name == "Sturmnacht am Hafen" and #scene.steps == 3 or id == 2)
end
assert(s:ask(2, "direct view") == nil)
assert(s:inbox(2).direction.scenes[1].steps[3].sender == "Hafenamt")

s:direct("play 1 3", "started")
assert(#s.tools.announcements.list == 1 and not next(s.tools.sky.active))
assert(s:ask(2, "direct play 1 1") == "started" and s.tools.sky.active.weather.by == s:player(2).characterName)
s:direct("cut 1 2", "removed")
s:direct("play 1 3", "gone")
assert(#s:inbox(2).direction.scenes[1].steps == 2)
for i = 1, 8 do s:direct("keep 1 clock " .. i .. " 0 5", "kept") end
s:direct("keep 1 clock 9 0 5", "full")

-- A step this version cannot read does nothing and can be removed.
s.tools.scenes.list[1].steps[10] = "quake 9"
s:direct("play 1 10", "invalid")
s:direct("cut 1 10", "removed")

-- Every use is in the log with its name, the latest first.
local log = s:inbox(1).direction.log
assert(log[1].name == s:player(1).characterName and log[1].deed:find("Szene Sturmnacht am Hafen", 1, true))
assert(math.abs(log[1].at - clock.unix()) < 60)
local found
for _, entry in ipairs(log) do found = found or entry.name == s:player(2).characterName and entry.deed:find("Wetter") end
assert(found)
s:direct("remove 1", "removed")
assert(#s:inbox(1).direction.scenes == 0 and #s:inbox(2).direction.scenes == 0)
for i = 1, 40 do s:direct("scene Szene " .. i, "created") end
s:direct("scene Szene 41", "full")
s:direct("view", nil)
assert(#s:inbox(1).direction.scenes == 40 and #s:inbox(1).direction.log <= 60)
