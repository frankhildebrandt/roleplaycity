local Stamps = require("games.linden.scenery.trodden.stamps")
local body = require("games.linden.scenery.trodden.body")
local vehicle = require("games.linden.scenery.trodden.vehicle")
local Trodden = {reach = 34}
Trodden.__index = Trodden

function Trodden.new()
    return setmetatable({people = {}, cars = {}}, Trodden)
end

local function near(eye, at)
    return (at.x - eye.x)^2 + (at.z - eye.z)^2 < Trodden.reach^2
end

-- Those who sit in a car, lie in a bed, swim or are upstairs touch no plant.
local function afoot(state)
    return not (state.car or state.bed or state.depth or (state.floor or 0) ~= 0)
end

-- Every client finds the people and vehicles on the plants around its camera itself. Nothing travels over the network.
function Trodden:update(renderer, world, actors, avatars, eye)
    local stamps, people, cars = Stamps.new(), {}, {}
    for id, actor in pairs(actors) do
        local motion = avatars[id] and avatars[id].motion
        if motion and afoot(actor.state) and near(eye, actor) then
            local track = self.people[id]
            if not track or track.motion ~= motion then track = {motion = motion} end
            people[id] = track
            body(stamps, track, actor, avatars[id])
        end
    end
    for id, car in pairs(world.vehicles and world.vehicles.list or {}) do
        if near(eye, car) then
            cars[id] = self.cars[id] or {}
            vehicle(stamps, cars[id], world.vehicles, car)
        end
    end
    self.people, self.cars = people, cars
    if #stamps > 0 then renderer:tread(stamps) end
end

return Trodden
