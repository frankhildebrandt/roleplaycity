local M = require("games.linden.scenery.materials")
local Spill = require("games.linden.scenery.traces.models.spills")
local Repair = require("games.linden.scenery.traces.models.repairs")
local polished, black = M.asphalt+0x373837, M.asphalt+0x2e2f2e

-- Cut every corner twice, keeping both ends in place.
local function smooth(path)
    for _ = 1,2 do
        local n,result = #path,{path[1],path[2]}
        for i = 1,n-3,2 do
            local x,z,u,v = path[i],path[i+1],path[i+2],path[i+3]
            for _,t in ipairs({0.25,0.75}) do
                result[#result+1],result[#result+2] = x+(u-x)*t,z+(v-z)*t
            end
        end
        result[#result+1],result[#result+2] = path[n-1],path[n]
        path = result
    end
    return path
end

-- Both wheel tracks follow the centreline of the bus. Neighbouring spans share their edge.
local function track(k,y,color,path)
    for side = -1,1,2 do
        local a,b
        for i = 1,#path/2 do
            local x,z = path[2*i-1],path[2*i]
            local p,q = math.max(1,i-1),math.min(#path/2,i+1)
            local dx,dz = path[2*q-1]-path[2*p-1],path[2*q]-path[2*p]
            local len = math.sqrt(dx*dx+dz*dz)
            dx,dz = dx/len,dz/len
            local function rim(offset) return {x-dz*offset,z+dx*offset} end
            local c,d = rim(side*1.04-0.19),rim(side*1.04+0.19)
            if a then
                k:tri(a[1],y,a[2],b[1],y,b[2],d[1],y,d[2],color)
                k:tri(a[1],y,a[2],d[1],y,d[2],c[1],y,c[2],color)
            end
            a,b = c,d
        end
    end
end

-- Local +Z points away from the gate. The drivers swing wide before they back into a rank or the shop.
local routes = {
    {0.0375,polished,smooth({-11,-37,-10,-31,-6.4,-25,-3.6,-17,-3.1,-6,-3.2,8,-2.9,21,-1.2,28,2.4,32,8,33.4})},
    {0.0382,polished,smooth({3.4,-27,3.1,-14,3.3,2,3,15,3.5,26})},
    {0.0389,black,smooth({2.9,-16,3.6,-20.5,5.6,-23.2,8.9,-24.1})},
    {0.0389,black,smooth({3.1,1,3.5,7.5,5.4,10.7,8.9,11.8})},
    {0.0396,black,smooth({-3.1,-2,-3.9,-8,-6.3,-12,-11.4,-13.6})},
}

local function traffic(k)
    if k.detail > 1 then return end
    for _,p in ipairs(routes) do track(k,unpack(p)) end
    if k.detail > 0 then return end
    for i,p in ipairs({{-1.2,-21},{4.6,-3},{-4.4,13},{1.1,25}}) do
        Spill.oelhaut(k:at(p[1],0.041,p[2],i*71))
        Spill.tropfspur(k:at(p[1]+1.3,0.041,p[2]+2.2,i*37))
    end
    for i,p in ipairs({{-0.4,-9},{5.1,19},{-5.2,24}}) do Repair.teerflicken(k:at(p[1],0.041,p[2],i*53)) end
end

return function(site)
    site.part(traffic,1043,12120,0)
end
