-- Two civilians face to face on a long, level street, and what the server told them.
local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Scene = setmetatable({}, {__index = require("tests.police.scene")})
Scene.__index = Scene

function Scene.new(store, database)
    local self = setmetatable(require("tests.police.scene").new(store, database), Scene)
    self:face(self.ben, self.ida)
    self.ben.yaw = math.pi
    return self
end

-- All things and cents of these people together.
function Scene.total(id, ...)
    local count = 0
    for _, player in ipairs({...}) do count = count + Carried.count(player.economy, id) end
    return count
end

function Scene.content(player)
    return Codec.content(player.economy.pocket) .. "." .. Codec.content(player.economy.worn)
end

-- Empty hands and bags and nothing but these goods in the pockets.
function Scene:stock(player, goods)
    self:change(player, function(e)
        e.pocket, e.worn = Kit.fill("pocket", goods), require("games.linden.economy.bags").new("worn")
    end)
end

function Scene:pass(player, message)
    self.f.sent = {}
    self.f:send(player, "pass " .. message)
end

-- The last answer to somebody, without the prefix.
function Scene:told(player)
    for i = #self.f.sent, 1, -1 do
        local id, text = unpack(self.f.sent[i])
        if id == player.id and text:sub(1, 5) == "pass " then return text:sub(6) end
    end
end

-- "ida" gets an offer of the first thing of this kind in a container of "ben".
function Scene:offer(bag, id, count)
    self.ben.nextHandover = nil
    self:pass(self.ben, ("offer %d %s %d"):format(self.ida.id, Kit.at(bag, id), count or 0))
    return self:told(self.ben)
end

function Scene:both(message)
    for _, player in ipairs({self.ben, self.ida}) do
        local text = self:told(player)
        assert(text == message, player.name .. " got " .. tostring(text) .. " instead of " .. message)
    end
end

return Scene
