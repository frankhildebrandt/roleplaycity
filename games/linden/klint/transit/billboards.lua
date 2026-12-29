local M = require("games.linden.scenery.materials")
local iron,steel = M.iron+0x353934,M.iron+0x676863

local function rack(k,y,wall)
    k:box(0,y+1.35,-0.172,6.17,2.88,0.17,iron)
    if k.detail > 2 then return end
    for s=-1,1,2 do
        if not wall then
            k:box(s*2.15,y+0.805,-0.32,0.14,4.17,0.151,steel)
            k:rod(s*2.15,y+2.42,-0.34,s*2.15,y-1.11,-2.61,0.081,iron)
            k:box(s*2.15,y-1.11,-1.47,0.22,0.17,2.56,steel)
            k:rod(s*2.15,y+2.42,-0.34,-s*2.15,y-0.8,-0.34,0.04,iron)
        end
        k:box(2.42*s,y+1.35,-0.264,0.072,2.84,0.044,steel)
    end
    for i=-1,1 do
        local x = i*2.23
        k:rod(x,y+2.72,-0.21,x,y+3.09,0.69,0.045,iron)
        k:box(x,y+3.12,0.68,0.91,0.12,0.26,steel)
        k:box(x,y+3.048,0.68,0.79,0.04,0.2,0x18fff2c9)
    end
end

return function(site)
    for _,p in ipairs(require("games.linden.klint.transit.boards")) do
        local yaw = math.rad(p.angle)
        site.part(rack,p.x,p.z,p.angle,p.y,p.wall)
        site.light(p.x+1.52*math.sin(yaw),p.y+2.39,p.z+1.52*math.cos(yaw),4.3,0xffddb4,1.26)
    end
end
