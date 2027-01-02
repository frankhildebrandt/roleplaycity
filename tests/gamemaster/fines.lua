local Holdings = require("tests.holdings")
local Scene = require("tests.gamemaster.scene")
local Tickets = require("games.linden.records.tickets")
local Wire = require("games.linden.records.wire")
local shift = require("tests.shift")
-- A fine against a guest role belongs to the scene. Nobody can pay it, so it ends with the role, however that happens, and
-- the next game master with the same role starts without it. What the police has written down stays.
local s = Scene.new()
local sim, records = s.sim, s.sim.service.records
local tickets, role = records.tickets, "run role 40 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers"
local deleted = {}
tickets.database = {write = function(_, sql, id) if sql:find("^DELETE FROM tickets") then deleted[id] = true end end}
shift(s:player(3), 5)
records.units:update()

local function fine(number)
    s:ask(3, "file ticket " .. number .. " 0 raub:1")
    local ticket = tickets:of(number)[1]
    assert(ticket and Tickets.left(ticket) > 0, "The fine was refused")
    return ticket
end
local function held()
    s:ask(3, "file jail")
    return #s:inbox(3).files.answers.jail.rows
end

-- The own figure and everybody else keep theirs.
local own, ben = fine(s:player(1).number), fine(s:player(2).number)
s:direct(role, "started")
local number = s:player(1).number
assert(number ~= own.person and #s:inbox(1).bills == 0)
s:ask(3, "file save " .. Wire.row(0, 0, "person", 0, number, "", "", "", "") .. "\nGesucht wegen Raub\nRaub\nHafen\nVorsicht")
local written = #records.store.list
assert(written == 1)

local ends = {
    {"word", function() s:direct("stop role", "ended") end},
    {"connection", function() s:rejoin(1) end},
    {"right", function() s:grant(1, {}) s:grant(1, {gamemaster = true}) end},
}
for _, way in ipairs(ends) do
    local what, finish = unpack(way)
    if not s:player(1).guest then s:direct(role, "started") end
    local first, second = fine(number), fine(number)
    assert(#s:inbox(1).bills == 2 and held() == 4, what)
    finish()
    assert(not s:player(1).guest and #tickets:of(number) == 0 and deleted[first.id] and deleted[second.id], what)
    assert(held() == 2 and #s:inbox(1).bills == 1 and s:inbox(1).bills[1].id == own.id, what)
    assert(tickets.byID[own.id] and tickets.byID[ben.id] and #records.store.list == written, what)
end

-- After a crash the fine is still there. Whoever takes the role next does not inherit it.
tickets:issue(number, {raub = 1}, 0, "Ida", s:player(3).number)
s:grant(2, {gamemaster = true})
assert(s:ask(2, "direct " .. role) == "started" and s:player(2).number == number)
assert(#s:inbox(2).bills == 0 and #tickets:of(number) == 0)

-- Nor is anything left when the server ends during the role.
fine(number)
sim:flush()
sim.service:flush()
assert(#tickets:of(number) == 0 and #tickets.list == 2)
