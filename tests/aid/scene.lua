-- A helper and a patient a step apart on a long, level street. The helper looks towards -z.
local Fixture = require("tests.economy.fixture")
local Scene = {x = -108, z = 80}
Scene.__index = Scene

function Scene.new()
    local f = Fixture.new()
    local self = setmetatable({f = f, sim = f.sim, got = {}}, Scene)
    self.helper, self.patient = f:join(1, "Nora"), f:join(2, "Emil")
    self:place(1)
    return self
end

function Scene:at(player, x, z, yaw)
    player.x, player.z, player.yaw = x, z, yaw or 0
    self.sim.interest:update(player)
    self.sim.world.occupants:update(player)
end

function Scene:place(distance)
    self:at(self.helper, Scene.x, Scene.z)
    self:at(self.patient, Scene.x, Scene.z - distance)
end

function Scene:run(seconds)
    for _ = 1, math.ceil(seconds * 60 - 1e-6) do self.sim:step() end
end

function Scene:send(player, message) self.f:send(player, "aid " .. message) end

-- The last message about first aid that somebody received.
function Scene:last(player)
    for i = #self.f.sent, 1, -1 do
        local id, text = unpack(self.f.sent[i])
        if id == player.id and text:sub(1, 4) == "aid " then return text:sub(5) end
    end
end

-- Carry out a measure from start to end.
function Scene:treat(id)
    local Measures = require("games.linden.aid.measures")
    self:send(self.helper, id == "look" and "look 2" or "do " .. id .. " 2")
    local answer = self:last(self.helper)
    assert(answer == ("begin %s %d"):format(id, Measures[id].seconds), id .. ": " .. tostring(answer))
    self:run(Measures[id].seconds + 0.05)
end

return Scene
