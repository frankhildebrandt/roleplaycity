-- Which offices still work after dusk. Whole floors are lit or empty, and on the others a few bays glow side by side.
local M = require("games.linden.scenery.materials")
local share = require("games.linden.klint.towers.tones").share
local Lights = {}
local group = 4

-- About four tenths of the glass are lit.
function Lights.on(seed,level,side,bay)
    local mood = share(seed,level,0)
    if mood<0.15 then return true end
    if mood>0.80 then return share(seed,level,side*53+bay)<0.05 end
    return share(seed,level,side*53+math.floor(bay/group)+1)<0.42
end

-- Lamps behind the parapet light the stone of a crown from below.
function Lights.crown(style)
    return setmetatable({wall=M.backlit+style.wall%0x1000000,trim=M.backlit+style.trim%0x1000000},{__index=style})
end

return Lights
