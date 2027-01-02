-- "ben" robs "ida". Nobody else is close, and both have been around long enough.
local Kit = require("tests.luggage")
local Scene = setmetatable({}, {__index = require("tests.handover.scene")})
Scene.__index = Scene

function Scene.new(store, database)
    local self = setmetatable(require("tests.handover.scene").new(store, database), Scene)
    self.raids = self.sim.service.robbery
    self:stock(self.ben, {ziptie = 3, rope = 1})
    self:stock(self.ida, {haze = 5, spark = 3})
    return self
end

-- Ask for a step and return the reason of a refusal.
function Scene:raid(player, message)
    self.f.sent = {}
    player.raidCredits = nil
    self.sim.service:receive(player, "raid " .. message)
    return self:heard(player, "refused")
end

-- The last message of this kind to somebody, without its prefix.
function Scene:heard(player, kind, prefix)
    for i = #self.f.sent, 1, -1 do
        local id, text = unpack(self.f.sent[i])
        local rest = id == player.id and text:match("^" .. (prefix or "raid") .. " " .. kind .. "[ \n]?(.*)$")
        if rest then return rest end
    end
end

-- Raise the hands the way the key does.
function Scene:surrender(player)
    player.nextAction = nil
    assert(self.sim:action(player, "emote:10"))
end

-- A step that is accepted and has all the time it needs. Returns the reason if it fails at the end.
function Scene:step(player, message, seconds)
    local refusal = self:raid(player, message)
    assert(not refusal, message .. " was refused: " .. tostring(refusal))
    self:run(seconds + 0.3)
    return self:heard(player, "refused", "police")
end

function Scene:tie(player, person, kind)
    return self:step(player, ("tie %d %d"):format(person.id, kind or 1), 4)
end

function Scene:faint(player)
    player.economy.rest = 600
    require("games.linden.economy.recovery").collapse(self.sim.service, player)
end

function Scene.key(player, id)
    return Kit.at(player.economy.pocket, id)
end

return Scene
