local Boarding = require("games.linden.vehicles.boarding")
local Chassis = require("games.linden.vehicles.chassis")
local Seating = require("games.linden.vehicles.seating")
local Passage = {}
Passage.__index = Passage
local min, max, pi = math.min, math.max, math.pi
local aisle, stand = 0.1, 0.42

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

local function mix(a, b, t)
    return a + (b - a) * t
end

local function toLocal(car, x, z)
    local dx, dz, c, s = x - car.x, z - car.z, math.cos(car.yaw), math.sin(car.yaw)
    return dx*c - dz*s, dx*s + dz*c
end

-- Put the stretches of a way together. A way in reads from the street to the seat, a way out is the same one backwards.
local function plan(self, car, seat, x)
    local entry, place, other = Seating.door(car, seat), Seating.place(car, seat), Seating.across(car, seat)
    if x * entry.side < 0 and other then entry, self.first = Seating.door(car, other), Seating.place(car, other) end
    self.entry, self.last = entry, place
    self.first = self.first or place
    self.door = {x = entry.x + entry.side * stand, z = entry.z}
    self.hall, self.inside = Boarding.hall(entry, self.first), Boarding.inside(entry, self.first)
    self.cross = self.first == place and 0 or Boarding.cross
end

-- Somebody gets in from a place next to the car, or out to one. Nothing for those who appear from somewhere else.
local function new(car, seat, x, z, yaw, out)
    if car.spec.cycle or car.tumbling then return end
    local u, v = toLocal(car, x, z)
    local self = setmetatable({car = car, out = out, time = 0, x = u, z = v, yaw = yaw - car.yaw}, Passage)
    plan(self, car, seat, u)
    local distance = math.sqrt((u - self.door.x)^2 + (v - self.door.z)^2)
    if distance > 4 or math.abs(car.speed) > 3 then return end
    self.walk = max(Boarding.open, Boarding.walk(distance))
    self.pace = distance / self.walk
    self.length = self.walk + self.inside + self.cross
    return self
end

-- Watch the states of all players for a change of seat.
function Passage.observe(fleet, players, dt)
    fleet.passages, fleet.seen = fleet.passages or {}, fleet.seen or {}
    for id in pairs(fleet.seen) do
        if not players[id] then fleet.seen[id], fleet.passages[id] = nil, nil end
    end
    for id, player in pairs(players) do
        local state, last = player.state or {}, fleet.seen[id]
        local way = fleet.passages[id]
        if last and last.car ~= state.car then
            way = nil
            if state.car and not last.car and fleet.list[state.car] then
                way = new(fleet.list[state.car], state.seat or 1, last.x, last.z, last.yaw, false)
            elseif last.car and not state.car and fleet.list[last.car] and not state.ragdoll then
                way = new(fleet.list[last.car], last.seat, player.x, player.z, player.yaw, true)
            end
        elseif way then
            way.time = way.time + dt
            if way.time >= way.length then way = nil end
        end
        last = last or {}
        last.car, last.seat, last.x, last.z, last.yaw = state.car, state.seat or 1, player.x, player.z, player.yaw
        fleet.seen[id], fleet.passages[id], player.boarding = last, way, way and true or nil
    end
end

-- Walk up to the door and turn the back to the seat.
local function outside(self, t)
    local far = smooth(t)
    local back = -self.entry.side * pi / 2
    local yaw = back
    if self.pace > 0.6 then
        yaw = math.atan2(self.x - self.door.x, self.z - self.door.z) + (self.out and pi or 0)
        if self.out then yaw = yaw + Chassis.angle(back - yaw) * smooth(3*t - 2)
        else yaw = yaw + Chassis.angle(back - yaw) * smooth(2.5*t - 1.5) end
    end
    local settle = self.out and smooth(1 - 2.5*t) or smooth(1 - 4*t)
    return mix(self.x, self.door.x, far), mix(self.z, self.door.z, far), yaw + Chassis.angle(self.yaw - yaw) * settle, 0, 0
end

-- Sit down sideways first, then swing the legs in.
local function sit(self, t)
    local place, inward = self.first, smooth((t - 0.08) / 0.62)
    local turn = smooth((t - 0.45) / 0.55)
    return mix(self.door.x, place.x, inward), mix(self.door.z, place.z, inward),
        -self.entry.side * pi / 2 * (1 - turn), smooth(t / 0.62), inward
end

-- Step into the bus and go along the aisle to the seat.
local function board(self, t)
    local place, entry = self.last, self.entry
    local way = place.aisle or aisle
    local points = {{self.door.x, self.door.z}, {way, entry.z}, {way, place.z}, {place.x, place.z}}
    local total, lengths = 0, {}
    for i = 2, #points do
        lengths[i] = math.sqrt((points[i][1] - points[i-1][1])^2 + (points[i][2] - points[i-1][2])^2)
        total = total + lengths[i]
    end
    local walked, rest = min(1, t * self.inside / (self.inside - 0.5)) * total, nil
    rest = walked
    local x, z, yaw = place.x, place.z, 0
    for i = 2, #points do
        if rest <= lengths[i] and lengths[i] > 0 then
            local a, b, share = points[i-1], points[i], rest / lengths[i]
            x, z = mix(a[1], b[1], share), mix(a[2], b[2], share)
            yaw = math.atan2(a[1] - b[1], a[2] - b[2]) + (self.out and pi or 0)
            break
        end
        rest = rest - lengths[i]
    end
    local down = smooth((t * self.inside - (self.inside - 0.75)) / 0.65)
    return x, z, Chassis.angle(yaw) * (1 - smooth(1.6 * down)), down, smooth(walked / 0.5)
end

-- Where the body is now: the place and heading in the world, how far it sits, how far it has climbed in and how fast it
-- walks.
function Passage:sample()
    local t = self.out and self.length - self.time or self.time
    local car, x, z, yaw, seated, inward = self.car, nil, nil, nil, nil, nil
    local pace = 0
    self.shift = nil
    if t < self.walk then
        x, z, yaw, seated, inward = outside(self, t / self.walk)
        pace = self.pace
    elseif t < self.walk + self.inside then
        local share = (t - self.walk) / self.inside
        x, z, yaw, seated, inward = (self.hall and board or sit)(self, share)
        if self.hall and seated == 0 then pace = Boarding.pace end
    else
        local share = smooth((t - self.walk - self.inside) / max(0.01, self.cross))
        local a, b = self.first, self.last
        self.shift = {x = mix(a.x, b.x, share), y = mix(a.y, b.y, share) + 0.02 * math.sin(pi * share),
                      z = mix(a.z, b.z, share), legs = b.legs}
        x, z, yaw, seated, inward = self.shift.x, self.shift.z, 0, 1, 1
    end
    x, z = Chassis.point(car, x, z)
    self.inward, self.turned = inward, seated == 1 and 1 - min(1, math.abs(yaw) / (pi/2)) or 0
    return x, z, car.yaw + yaw, seated, pace
end

return Passage
