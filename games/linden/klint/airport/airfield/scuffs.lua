local Paint = require("games.linden.scenery.traces.paint")
local Scuffs = {}

local function grain(seed)
    local v = math.sin(seed*12.9898)*43758.5453
    return v-math.floor(v)
end

-- A painted band that has rubbed off in places. Its remains have slanted, uneven ends.
function Scuffs.stripe(k,from,to,y,h,z,color,seed)
    local count = math.ceil((to-from)/0.17)
    local pitch = (to-from)/count
    for i=1,count do
        local worn = grain(seed+i*3)<0.36
        local a = from+(i-1+(worn and 0.3*grain(seed+i) or 0))*pitch
        local b = from+(i-(worn and 0.25+0.4*grain(seed+i*13) or 0))*pitch
        local low,high = y-h/2+0.12*h*grain(seed+i*5),y+h/2-0.12*h*grain(seed+i*7)
        local slant = worn and 0.3*pitch*(grain(seed+i*11)-0.5) or 0
        k:tri(a,low,z,b-slant,low,z,b,high,z,color)
        k:tri(a,low,z,b,high,z,a+slant,high,z,color)
    end
end

-- Scratches and chips on an upright panel: X, Y, length, height and angle of each.
function Scuffs.chips(k,z,color,marks)
    for _,m in ipairs(marks) do Paint.face(k,m[1],m[2],z,m[3],m[4],color,m[5]) end
end

return Scuffs
