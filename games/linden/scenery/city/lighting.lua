local C = require("games.linden.scenery.traces.palette")
local Lighting = {}
local glass, steel, brass = 0x18ffdf98, 0x24454a, 0xc98e48

-- A cast iron crook carries a copper shade and an exposed enamel reflector.
function Lighting.lantern(k)
    if k.detail > 1 then
        k:box(0,2.073,0, 0.158,4.389,0.158,steel)
        k:box(0,4.211,0.409, 0.125,0.11,0.871,steel)
        k:box(0,3.951,0.72, 0.301,0.33,0.301,glass)
        k:post(0,4.063,0.72, 0.406,0.179,steel,0.112,5)
        return
    end
    k:post(0,-0.12,0, 0.105,4.52,steel,0.065,6)
    k:rod(0,4.22,0, 0,4.22,0.76, 0.053,steel)
    k:post(0,3.8,0.72, 0.165,0.31,glass,0.115,7)
    k:post(0,4.063,0.72, 0.404,0.17,0x45736a,0.11,8)
    if k.detail > 0 then return end
    k:post(0,-0.12,0, 0.206,0.714,steel,0.157)
    k:post(0,0.568,0, 0.178,0.116,brass,0.114)
    k:post(0,3.99,0.72, 0.398,0.075,brass,0.431)
    k:post(0,3.78,0.72, 0.175,0.055,steel,0.18)
    k:rod(0,3.63,0, 0,4.22,0.592, 0.034,steel)
    k:ball(0,4.42,0, 0.11,brass)
end

-- Coloured signal pennants hang from the low points between warm festoon bulbs.
local flags = {0xbc3c30, 0xf1bc52, 0x167272, 0xf5ebca, 0x467c97}
local function cable(t)
    return 12*t-6, 4.93 - 3.46*t*(1-t), math.sin(t*math.pi)*0.27
end

function Lighting.line(k, item)
    for s = -1, 1, 2 do
        k:post(s*6,-0.06,0, 0.12,5.21,steel,0.064,6)
        if k.detail < 2 then
            k:post(s*6,-0.06,0, 0.194,0.57,C.stone,0.171,7)
            k:post(s*6,5.08,0, 0.114,0.17,brass,0.056,5)
        end
    end
    local x, y, z = cable(0)
    for i = 1, 20 do
        local u, v, w = cable(i/20)
        if k.detail == 0 then
            k:rod(x,y,z, u,v,w, 0.018,C.coal,3)
        elseif i%4 == 0 then
            local a, b, d = cable((i-4)/20)
            k:rod(a,b,d, u,v,w, 0.024,C.coal,3)
        end
        if i%2 == 1 then
            local tint = flags[(math.floor(i/2)+item.seed)%#flags+1]
            local a, b = u-0.234, v-0.64-i%3*0.048
            k:hem(math.min(y, v), function()
                k:tri(x,y,z, a,b,w+0.115, u,v,w, tint)
                k:tri(x,y,z, u,v,w, a,b,w+0.115, tint)
            end)
        elseif k.detail < 2 then
            if k.detail == 0 then k:box(x,y-0.067,z, 0.074,0.156,0.074,steel) end
            k:oval(x,y-0.201,z, 0.095,0.121,0.095,4,glass)
        end
        x, y, z = u, v, w
    end
end

return Lighting
