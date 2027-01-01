-- Two officers, somebody of the clinic and two civilians on a long, level street.
local Economy = require("games.linden.economy.service")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local Wire = require("games.linden.records.wire")
local shift = require("tests.shift")
local Scene = {field = {x = -108, z = 80}, shift = shift}
Scene.__index = Scene

function Scene.new(store, database)
    local f = Fixture.new(store, database)
    local self = setmetatable({f = f, sim = f.sim, police = f.sim.service.police}, Scene)
    self.chief, self.officer = f:join(1, "Mira"), f:join(2, "Emil")
    self.ben, self.ida, self.doctor = f:join(3, "Ben"), f:join(4, "Ida"), f:join(5, "Nora")
    shift(self.chief, 5)
    shift(self.officer, 1)
    for i, player in ipairs({self.chief, self.officer, self.ben, self.ida, self.doctor}) do
        self:put(player, Scene.field.x, Scene.field.z + 8 * i)
    end
    self:run(0.6)
    return self
end

function Scene:put(player, x, z, yaw)
    player.x, player.z, player.yaw, player.move, player.speed = x, z, yaw or 0, nil, 0
    self.sim.interest:update(player)
    self.sim.world.occupants:update(player)
end

-- Stand in front of somebody, face to face.
function Scene:face(officer, person)
    self:put(officer, person.x, person.z + 1.2, 0)
end

-- Change what somebody has the way every booking does.
function Scene:change(player, change)
    local draft = Record.decode(Record.encode(player.economy))
    change(draft)
    assert(Economy.commit(self.sim, player, draft))
end

-- Fill the pockets with nothing but these goods.
function Scene:pocket(player, goods)
    self:change(player, function(e) e.pocket = Kit.fill("pocket", goods) end)
end

function Scene:run(seconds)
    for _ = 1, math.ceil(seconds * 60 - 1e-6) do self.sim:step() end
end

function Scene:ask(player, message)
    self.f.sent = {}
    self.f:send(player, "police " .. message)
end

-- The last answer of this kind, split into its lines.
function Scene:answer(player, verb)
    for i = #self.f.sent, 1, -1 do
        local id, text = unpack(self.f.sent[i])
        if id == player.id and (text == "police " .. verb or text:match("^police " .. verb .. "[ \n]")) then
            return Wire.split(text:sub(8), "\n")
        end
    end
end

function Scene:refused(player, message, reason)
    self:ask(player, message)
    local answer = self:answer(player, "refused")
    assert(answer, message .. " was accepted")
    assert(answer[1] == "refused " .. reason, message .. ": " .. answer[1] .. " instead of " .. reason)
end

function Scene:accepted(player, message)
    self:ask(player, message)
    local answer = self:answer(player, "refused")
    assert(not answer, message .. ": " .. (answer and answer[1] or ""))
end

function Scene:close()
    self.sim:flush()
end

return Scene
