local Scene = require("tests.gamemaster.scene")
-- Whom an announcement reaches, when, and that it disappears again.
local s = Scene.new()

local function shown(id)
    local list = {}
    for _, entry in pairs(s:inbox(id).announcements) do list[#list + 1] = entry.sender .. ": " .. entry.text end
    return table.concat(list, "|")
end

local function reached(...)
    local expected = {}
    for _, id in ipairs({...}) do expected[id] = true end
    for id in pairs(s.sim.players) do assert((shown(id) ~= "") == (expected[id] or false), "Connection " .. id) end
end

s:direct("run notice all 0 5 Hafenamt\tSturmflut ab 20 Uhr. Räumt die Kaje!", "started")
reached(1, 2, 3, 4)
assert(shown(2) == "Hafenamt: Sturmflut ab 20 Uhr. Räumt die Kaje!")
local notice = s:inbox(2).notices[1]
assert(notice.title == "Hafenamt" and notice.app == "announcement" and s:inbox(2).fresh == 1)

-- Whoever joins later reads the same one with its age, and after a new connection once more.
s:wait(120)
local _, late = s.f:join(5, "Rieke")
s:wait(1)
assert(shown(5) == shown(2) and clock.now() - late.announcements["1"].at >= 120)
s.sim:leave(5)
s.f:join(5, "Rieke")
s:wait(1)
reached(1, 2, 3, 4, 5)
assert(#s:inbox(2).notices == 1, "Nobody hears it twice")

-- It ends by itself on every phone.
s:wait(180)
reached()
assert(#s:inbox(2).notices == 0 and s:inbox(2).fresh == 0 and #s:inbox(1).direction.running == 0)

s:direct("run notice klint 0 5 Flughafen\tAlle Flüge gestrichen", "started")
reached(4)
s:put(5, s:player(4).x + 20, 20000)
s:wait(1)
reached(4, 5)
s:direct("stop notice 2", "ended")
reached()
s:direct("run notice lindenholm 0 5 Küster\tDie Glocke schlägt", "started")
reached(1, 2, 3)
s:direct("stop notice 3", "ended")
s:direct("stop notice 3", "gone")

-- The middle of the radius stays where the game master stood.
s:direct("run notice near 25 5 Stimme\tHörst du das?", "started")
reached(1, 2)
s:put(1, -108, 300)
s:put(3, -110, 90)
s:wait(1)
reached(1, 2, 3)
s:direct("stop notice 4", "ended")
reached()

for i = 1, 5 do s:direct("run notice all 0 " .. i .. " Amt\tNummer " .. i, "started") end
s:direct("run notice all 0 5 Amt\tNummer 6", "full")
assert(#s:inbox(1).direction.running == 5)
s:wait(60)
assert(#s:inbox(1).direction.running == 4)
