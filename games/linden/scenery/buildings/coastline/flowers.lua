local Materials = require("games.linden.scenery.materials")
local blooms = {0xd6344c, 0xf86e70, 0xffbd9c, 0xf4cc78, 0xee5345}
local ivy = Materials.leaves + 0x4f793d

-- Crease each geranium head around a raised centre. The sloping petals catch light at different angles.
local function bloom(k, x, y, z, s, r, color)
    local d, tip = s*r, z+s*0.044
    k:tri(x,y,tip, x+d,y,z, x+0.58*d,y+r,z, color)
    k:tri(x,y,tip, x+0.58*d,y+r,z, x-0.47*d,y+0.81*r,z, color)
    k:tri(x,y,tip, x-0.47*d,y+0.81*r,z, x-d,y+0.13*r,z, color)
    k:tri(x,y,tip, x-d,y+0.13*r,z, x-0.64*d,y-0.91*r,z, color)
    k:tri(x,y,tip, x-0.64*d,y-0.91*r,z, x+0.52*d,y-0.83*r,z, color)
    k:tri(x,y,tip, x+0.52*d,y-0.83*r,z, x+d,y,z, color)
end

return function(k, x, y, z, width, paint)
    local s = z > 0 and 1 or -1
    k:box(x, y, z+s*0.263, width, 0.235, 0.28, paint)
    k:box(x, y+0.107, z+s*0.261, width+0.066, 0.069, 0.33, 0xe9d2a9)
    k:box(x, y+0.184, z+s*0.268, width-0.058, 0.112, 0.274, ivy)
    local n = math.ceil(width / 0.198)
    local pick = math.floor(x*8)+k.b.seed
    for i = 1, n do
        local u = x + s*((i-0.5)/n-0.5)*(width-0.057)
        local v = y + 0.255 + (i*3+pick)%5*0.029
        local t = z+s*(0.326 + i%3*0.04)
        local color = blooms[(pick + i%3%2) % #blooms + 1]
        k:tri(u-s*0.111,y+0.19,t, u+s*0.104,y+0.19,t, u+s*0.036,v+0.045,t-s*0.12, ivy)
        k:tri(u-s*0.043,y+0.2,t, u+s*0.119,v+0.046,t-s*0.047, u-s*0.003,v,t-s*0.142, ivy)
        bloom(k, u, v, t, s, 0.072+(i+pick)%3*0.018, color)
        if i%2 == 1 then
            local endY = y-0.148+(pick+i)%5*0.034
            k:tri(u-0.102*s,y+0.192,z+s*0.423, u+0.035*s,endY,z+s*0.452, u+0.079*s,y+0.216,z+s*0.411, ivy)
            k:tri(u-0.146*s,endY+0.055,z+s*0.462, u+0.04*s,y+0.058,z+s*0.439, u-0.025*s,y+0.132,z+s*0.435, ivy)
        end
    end
end
