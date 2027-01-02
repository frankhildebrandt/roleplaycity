-- Sums up attacks. Every blow between people who already fight each other belongs to the same encounter, which ends after a
-- pause. Only the facts are collected, nobody is judged or punished.
local Scene = require("games.linden.reports.scene")
-- "rest" and "longest" in seconds. A slow vehicle below "slow" km/h counts only with several victims, hits or a collapse.
local Incidents = {rest = 30, longest = 180, slow = 30, hits = 3}
Incidents.__index = Incidents

function Incidents.new(sim, post)
    return setmetatable({sim = sim, post = post, open = {}}, Incidents)
end

local function find(self, by, of)
    for _, incident in ipairs(self.open) do
        if incident.people[by.name] or incident.people[of.name] then return incident end
    end
end

local function begin(self, of)
    local incident = {event = Scene.at(self.sim, of, {kind = "suspicion", at = math.floor(clock.unix()), blows = {}}),
                      people = {}, rows = {}, from = self.sim.tick}
    self.open[#self.open + 1] = incident
    return incident
end

local function row(incident, by, of, means)
    local key = by.name .. " " .. of.name .. " " .. means
    local blow = incident.rows[key]
    if not blow then
        blow = {by = Scene.person(by), of = Scene.person(of), means = means, hits = 0, distance = 0}
        incident.rows[key] = blow
        incident.event.blows[#incident.event.blows + 1] = blow
    end
    return blow
end

-- "speed" in km/h stands for a vehicle.
function Incidents:add(by, of, means, distance, speed)
    local incident = find(self, by, of) or begin(self, of)
    incident.people[by.name], incident.people[of.name], incident.last = true, true, self.sim.tick
    local blow = row(incident, by, of, means)
    blow.hits, blow.distance = blow.hits + 1, math.max(blow.distance, distance)
    blow.speed = speed and math.max(blow.speed or 0, 1, math.floor(speed + 0.5)) or nil
    return blow
end

-- Somebody who gets nudged by a slow car is no case for the team.
local function serious(incident)
    local victims, count, hits = {}, 0, 0
    for _, blow in ipairs(incident.event.blows) do
        if not blow.speed or blow.speed >= Incidents.slow or blow.down then return true end
        if not victims[blow.of.account] then victims[blow.of.account], count = true, count + 1 end
        hits = hits + blow.hits
    end
    return count > 1 or hits >= Incidents.hits
end

-- Report what has ended, or everything when the server ends.
function Incidents:update(ending)
    for i = #self.open, 1, -1 do
        local incident, tick = self.open[i], self.sim.tick
        if ending or tick - incident.last >= Incidents.rest * 60 or tick - incident.from >= Incidents.longest * 60 then
            table.remove(self.open, i)
            incident.event.seconds = math.floor((incident.last - incident.from) / 60 + 0.5)
            if serious(incident) then self.post(incident.event) end
        end
    end
end

return Incidents
