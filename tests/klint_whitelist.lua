local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local shift = require("tests.shift")
local Protocol = require("engine.protocol")
local Arrivals = require("games.linden.klint.airport.arrivals")
local Scanner = require("games.linden.klint.airport.scanner")
local Conditions = require("games.linden.economy.recovery")

local f = Fixture.new()
local sim, world = f.sim, f.sim.world
local function join(id, name, roles)
    local p, inbox = f:join(id, name)
    p.teamRoles = roles
    return p, inbox
end
local function position(p, x, z)
    p.x, p.z = x, z
    sim.interest:update(p)
    world.occupants:update(p)
end
local function ticks(n, p, x, z)
    for _ = 1, n do
        if p then sim:input(p, {x=x, z=z, run=true}) end
        sim:step()
    end
end
local function said(id, text)
    for _, entry in ipairs(f.sent) do
        if entry[1] == id and entry[2]:find(text, 1, true) then return true end
    end
    return false
end
local function alarm(p)
    return Scanner.active({objects=world.objects, open=assert(Protocol.readSnapshot(Protocol.snapshot(sim, p), Game)).open})
end

-- A passenger without the role sets off the frame. The gate stays shut and everyone nearby sees the alarm.
local guest = join(1, "Guest", {})
local listed = join(2, "Listed", {whitelist=true})
local officer, desk = join(3, "Officer", {support=true})
position(guest, 59.85, 13080)
position(officer, 66, 13081)
position(listed, 62, 13081)
ticks(6)
assert(not alarm(officer))
ticks(150, guest, 0, -1)
assert(guest.z > 13073.3 and guest.z < 13073.7 and not world.open[world.objects.airportSecurity.id])
assert(alarm(officer) and alarm(guest))
ticks(200)
assert(not alarm(officer) and not Scanner.active(world))

-- Walking back is quiet. The narrow space beside the frame is measured as well.
ticks(120, guest, 0, 1)
assert(guest.z > 13076 and not Scanner.active(world))
position(guest, 57.9, 13078)
ticks(90, guest, 0, -1)
assert(guest.z < 13075.6 and Scanner.active(world))
ticks(200)

-- The whitelist opens the gate without an alarm. Its open leaves still stop the next passenger.
position(guest, 60.8, 13074.4)
position(listed, 59.3, 13080)
for _ = 1, 400 do
    if listed.z < 13071.8 then break end
    ticks(1, listed, 0, -1)
end
assert(listed.z < 13071.8 and not Scanner.active(world))
position(guest, 59.85, 13074.4)
assert(world.open[world.objects.airportSecurity.id] and not world:blocked(59.85, 13073, Game.radius))
ticks(40, guest, 0, -1)
assert(guest.z > 13073.3)

-- Only the team receives the marks, whichever team role it has. The mark disappears with the assignment.
assert(desk.marks[1] and desk.marks[3] and not desk.marks[2])
assert(not f.inbox[1].marks and not f.inbox[2].marks)
assert(not said(1, "marks") and not said(2, "marks"))
guest.teamRoles = {whitelist=true}
ticks(6)
assert(guest.whitelisted and not desk.marks[1])
officer.teamRoles = {}
ticks(6)
assert(not desk.marks)
officer.teamRoles = {leadership=true}
ticks(6)
assert(desk.marks[3])

-- A team member admits one waiting guest at the counter. Only that officer reads anything about it.
local Grants = require("engine.grants")
local pipe = {requests={}}
function pipe:begin(data)
    if self.closed then return false end
    self.requests[#self.requests+1], self.answer = data, ""
    return true
end
function pipe:poll() return self.answer end
function pipe:reset() self.answer = nil end
local grants = Grants.new(pipe)
sim.service.grants = grants
local function counter(p) position(p, 65.54, 13075.3) p.nextAction = nil end
local function press(p)
    ticks(9)
    return sim:action(p, "use")
end
local function told(text) return desk.arrival and desk.arrival.text:find(text, 1, true) end
guest.teamRoles, guest.whitelisted = {}, nil
position(guest, 66.5, 13078.15)
position(listed, 62, 13081)
counter(officer)
for _, role in ipairs({"team", "support", "moderation", "development", "leadership"}) do
    officer.teamRoles = {[role]=true}
    assert(press(officer) and pipe.requests[#pipe.requests] == "Officer Guest", role)
    assert(told("Whitelist wird vergeben") and not press(officer) and told("läuft noch"))
    pipe.answer = "refused"
    grants:update(clock.now())
    assert(told("Teamrolle") and not guest.whitelisted and not grants.job)
end
for answer, text in pairs({denied="Lindenboten", unknown="nicht erreichbar", granted="Whitelist vergeben"}) do
    assert(press(officer))
    grants:update(clock.now())
    assert(grants.job)
    pipe.answer = answer
    grants:update(clock.now())
    assert(told(text) and not grants.job, answer)
end
assert(press(officer))
grants:update(clock.now()+20)
assert(told("nicht erreichbar") and not grants.job)
pipe.closed = true
assert(not press(officer) and told("nicht erreichbar"))
pipe.closed = nil
position(listed, 66.1, 13078.5)
assert(not press(officer) and told("nur eine Person"))
position(listed, 62, 13081)

-- Without a team role, without a guest or for an admitted guest, E only operates the chair.
local count = #pipe.requests
for _, case in ipairs({{{whitelist=true}, {}}, {{team=true}, {whitelist=true}}}) do
    officer.teamRoles, guest.teamRoles = case[1], case[2]
    officer.whitelisted = nil
    counter(officer)
    assert(press(officer) and officer.state.sitting and press(officer) and not officer.state.sitting)
end
assert(#pipe.requests == count)
sim.service.grants = nil
officer.teamRoles, guest.teamRoles = {leadership=true}, {whitelist=true}
position(officer, 66, 13081)
ticks(6)
for _, id in ipairs({1, 2}) do assert(not said(id, "arrival ") and not f.inbox[id].arrival) end

-- A withdrawal ends whatever the player is doing and wakes them up on the floor of an empty cell.
local function cell(p) return tonumber(Arrivals.zone(p.x, p.z)) end
local function withdraw(p)
    p.teamRoles = {}
    ticks(6)
    assert(cell(p) and p.state.ragdoll and not p.whitelisted, "Not detained at " .. p.x .. " / " .. p.z)
    assert(not world:blocked(p.x, p.z, Game.radius) and p.state.floor == 0)
    ticks(160)
    assert(cell(p) and not p.state.ragdoll and not p.down)
    ticks(150, p, -1, 0)
    assert(cell(p), "Left the closed cell")
    assert(not sim:action(p, "travel:kai"))
end
withdraw(guest)
assert(cell(guest) == 1 and desk.marks[1])

local car = world.vehicles.list[1]
position(listed, car.x + 2.2, car.z)
for _ = 1, 8 do
    if sim:action(listed, "ride") and listed.state.car then break end
    ticks(9)
end
assert(listed.state.car)
withdraw(listed)
assert(not listed.state.car and not car.driver and cell(listed) == 2)

-- An officer on duty who loses the whitelist can neither open the cell nor pass the staff doors.
local cop = join(4, "Cop", {whitelist=true})
ticks(6)
shift(cop, 2)
withdraw(cop)
position(cop, 112.4, 13076 + 6*(cell(cop)-1))
assert(world:nearDoor(cop, Game.reach).custody and not sim:action(cop, "use"))
officer.teamRoles = {team=true}
position(officer, 109.7, cop.z)
position(cop, 114.4, cop.z)
assert(sim:action(officer, "use"))

-- An unconscious player stays unconscious, in the cell.
local sleeper = join(5, "Sleeper", {whitelist=true})
ticks(6)
sleeper.economy.rest = 40
Conditions.asleep(sim.service, sleeper)
sleeper.teamRoles = {}
ticks(200)
assert(cell(sleeper) and sleeper.state.ragdoll and sleeper.economy.rest > 0)

-- The role may also disappear while the player is away. Restored profiles remember the last confirmation.
local away = join(6, "Away", {whitelist=true})
ticks(6)
sim:leave(6)
assert(f.store:read("Away"):match("^linden7 2 "))
away = assert(sim:join(6, "Away"))
Game.characters.join(away)
sim.service:join(away)
assert(away.whitelisted and not Arrivals.zone(away.x, away.z))
ticks(12)
assert(not Arrivals.zone(away.x, away.z), "An unverified session must not look like a withdrawal")
withdraw(away)
assert(f.store:read("Away"):match("^linden7 0 "))
sim:leave(6)
away = assert(sim:join(6, "Away"))
sim.service:join(away)
assert(cell(away))
sim:leave(6)

-- The old counter stamp neither opens the gates nor counts as a withdrawn role.
local old = join(7, "Old", {whitelist=true})
ticks(6)
local record = Game.profile.encode(old):gsub("^linden7 2 ", "linden7 1 ")
local copy = Game.spawn(8, "Old")
assert(Game.profile.restore(world, copy, sim.players, record, Game.radius) and not copy.whitelisted)
assert(not Game.profile.restore(world, Game.spawn(8, "Old"), sim.players, (record:gsub("^linden7 1 ", "linden7 3 ")), Game.radius))

-- Withdrawing everybody at once still finds a separate, secured spot for each of them.
local crowd = {}
for id = 8, 128 do
    local p = join(id, "Crowd" .. string.char(97 + math.floor(id/26), 97 + id%26), {whitelist=true})
    crowd[#crowd+1] = p
end
ticks(6)
for _, p in ipairs(crowd) do p.teamRoles = {} end
ticks(12)
for i, p in ipairs(crowd) do
    local zone = Arrivals.zone(p.x, p.z)
    assert((tonumber(zone) or zone == "holding") and not p.whitelisted, p.name .. " in " .. tostring(zone))
    for j = 1, i-1 do
        assert((p.x-crowd[j].x)^2 + (p.z-crowd[j].z)^2 >= (2*Game.radius)^2 - 1e-9)
    end
end

-- Nobody outside the team ever read a word about roles, the lane or the cell.
for _, entry in ipairs(f.sent) do
    assert(entry[1] == officer.id or not entry[2]:find("^arrival "), entry[2])
end
