local C = require("games.linden.scenery.traces.palette")
local Materials = require("games.linden.scenery.materials")
local Lanterns = require("games.linden.scenery.city.lanterns")
local Lighting = {}
local glass, steel, brass = 0x18ffdf98, Materials.iron + 0x24454a, 0xc98e48

-- Transform each fixed lens once. Only its brightness changes as the sun sets.
function Lighting.place(item, street)
    local bulb = street and Lanterns.forItem(item) or item.model.light
    local y, z, radius, color, power = unpack(bulb)
    return {
        x = item.x + z*math.sin(item.yaw), y = (item.y or 0) + y, z = item.z + z*math.cos(item.yaw),
        radius = radius, color = color or 0xffbc73, power = power or 1, open = street,
    }
end

function Lighting.emit(renderer, lamp, power)
    renderer:light(lamp.x, lamp.y, lamp.z, lamp.radius, lamp.color, lamp.power*power, lamp.open)
end

-- Coloured signal pennants hang from the low points between warm festoon bulbs.
local flags = {0xbc3c30, 0xf1bc52, 0x167272, 0xf5ebca, 0x467c97}
local function cable(t)
    return 12*t-6, 4.93 - 3.46*t*(1-t), math.sin(t*math.pi)*0.27
end

-- One pool below the centre bulb serves the whole string.
local _, low, bow = cable(0.5)
local drop = 0.201
Lighting.festoon = {low-drop-0.155, bow, 6.1, glass%0x1000000, 0.8}

function Lighting.line(k, item)
    local sides = k.detail == 0 and 6 or 4
    for s = -1, 1, 2 do
        k:post(s*6,-0.06,0, 0.12,5.21,steel,0.064,6)
        if k.detail < 2 then
            k:post(s*6,-0.06,0, 0.194,0.57,C.stone,0.171,7)
            k:post(s*6,5.08,0, 0.114,0.17,brass,0.056,5)
        end
        if k.detail == 0 then k:post(s*6,4.889,0, 0.086,0.082,Materials.iron+C.zinc,0.079,6) end
    end
    local x, y, z = cable(0)
    for i = 1, 10 do
        local u, v, w = cable(i/10)
        if k.detail == 0 then
            k:rod(x,y,z, u,v,w, 0.018,C.coal,3)
        elseif i%2 == 0 then
            local a, b, d = cable((i-2)/10)
            k:rod(a,b,d, u,v,w, 0.024,C.coal,3)
        end
        local tint = flags[(i-1+item.seed)%#flags+1]
        local a, b, c = (x+u)/2, (y+v)/2, (z+w)/2
        local tip = b-0.64-i%3*0.048
        k:hem(math.min(y,b), function()
            k:tri(x,y,z, a-0.234,tip,c+0.115, a,b,c, tint)
            k:tri(x,y,z, a,b,c, a-0.234,tip,c+0.115, tint)
        end)
        if i < 10 and k.detail < 2 then
            k:post(u,v-0.12,w, 0.049,0.164,steel,0,sides)
            k:oval(u,v-drop,w, 0.095,0.121,0.095,sides,glass)
        end
        x, y, z = u, v, w
    end
end

return Lighting
