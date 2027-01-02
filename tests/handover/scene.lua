-- Two civilians face to face on a long, level street.
local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Scene = setmetatable({}, {__index = require("tests.police.scene")})
Scene.__index = Scene

function Scene.new(store, database)
    local self = setmetatable(require("tests.police.scene").new(store, database), Scene)
    self:face(self.ben, self.ida)
    self.ida.yaw = math.pi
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

return Scene
