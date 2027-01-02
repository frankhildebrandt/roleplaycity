-- A doctor, a figure that may die and somebody of the project leadership on the level street of the first aid tests.
local Needs = require("games.linden.economy.needs")
local Scene = require("tests.aid.scene")
local Wounds = require("games.linden.combat.wounds")
local Fate = setmetatable({}, {__index = Scene})
Fate.__index = Fate

function Fate.new()
    local self = setmetatable(Scene.new(), Fate)
    self.helper.state.duty = 8
    self.boss = self.f:join(3, "Ada")
    self.boss.teamRoles = {leadership = true}
    return self
end

function Fate:fate(player, message) self.f:send(player, "fate " .. message) end

-- The last message of a kind that somebody received, without its first word.
function Fate:heard(player, kind)
    for i = #self.f.sent, 1, -1 do
        local id, text = unpack(self.f.sent[i])
        if id == player.id and text:sub(1, #kind + 1) == kind .. " " then return text:sub(#kind + 2) end
    end
end

function Fate:flag(player) self:fate(self.boss, "flag " .. player.number .. " Vereinbart mit Emil") end
function Fate:lift(player) self:fate(self.boss, "lift " .. player.number .. " Doch nicht") end

-- Nobody else may faint from hunger during the long waits of these tests.
function Fate:shoot(player)
    for _, other in pairs(self.sim.players) do other.economy.hunger, other.economy.thirst = 0, 0 end
    Wounds.inflict(self.sim.service, player, 100, "shot")
    assert(player.economy.rest > 0 and player.state.ragdoll)
end

-- Let the time on the ground pass up to its last seconds.
function Fate:wait(left) self.f:advance(self.patient.economy.rest - left) end

-- Ask, wait for the second question and answer it.
function Fate:consent(player)
    self:fate(player, "end ask")
    self.sim.tick = self.sim.tick + 60
    self:fate(player, "end yes")
end

function Fate:leave(player)
    self.sim.service:leave(player)
    self.sim:leave(player.id)
end

-- Continue on a server that only has the profiles.
function Fate:restart()
    for _, player in pairs({self.helper, self.boss, self.patient}) do
        if self.sim.players[player.id] == player then self:leave(player) end
    end
    self.f = require("tests.economy.fixture").new(self.f.store)
    self.sim = self.f.sim
    self.helper, self.boss = self.f:join(1, "Nora"), self.f:join(3, "Ada")
    self.helper.state.duty, self.boss.teamRoles = 8, {leadership = true}
end

Fate.rescue = Needs.rescue
return Fate
