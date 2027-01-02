-- Which offices still work after dusk. Whole floors are lit or empty, and on the others a few bays glow side by side.
local M = require("games.linden.scenery.materials")
local Lights = {}
local group = 4

local function share(a,b,c)
    local n = (a*a*47+a*101+b*7919+b*b*31+c*6151)%65521
    return (n*n+n*89)%65521/65521
end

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
