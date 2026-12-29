local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Salvage = {}
local iron, oxide = M.iron+0x353b3a, M.iron+0x78442e
local scrap = M.palette(M.iron, {0x86412d, 0x595c5c, 0x734937, 0x3e494a, 0x655644})

function Salvage.populate(cell,x,z)
    for _, dx in ipairs({-7, 8}) do
        for side = -1, 1, 2 do
            cell.solids[#cell.solids+1] = {
                x=x+dx, z=z+side*9, w=dx < 0 and 11.6 or 9.2, d=11.6, h=dx < 0 and 3.8 or 3.31,
            }
        end
    end
end

-- Cut pipes wait on sleepers in triangular bundles. Dark end caps suggest the bore.
local function bundles(k)
    for s = -1, 1, 2 do k:box(0,0.17,s*4, 9.2,0.3,1,M.planks+0x554331) end
    for layer = 0, 2 do
        for i = 0, 7-layer do
            local x, y = (i-3.5+layer*0.5)*1.1, 0.87+layer*0.95
            local color = scrap[(i+layer)%#scrap+1]
            k:rod(x,y,-5.75, x,y,5.75, 0.546,color,k.detail < 2 and 10 or 6)
            if k.detail < 2 then
                for s = -1, 1, 2 do k:rod(x,y,s*5.74,x,y,s*5.76, 0.452,0x211f1f,10) end
            end
        end
    end
end

local function bunker(k, seed)
    k:box(0,0.84,0, 11.4,1.66,11.4,oxide)
    for s = -1, 1, 2 do
        k:box(5.58*s,1.19,0, 0.44,2.4,11.6,M.concrete+0x655e52)
        k:box(0,1.19,5.58*s, 11.2,2.4,0.44,M.concrete+0x655e52)
    end
    k:tube(0,1.42,0, 0,3.54,0, 5.35,2.2,7,iron)
    if k.detail > 1 then return end
    for i = 1, 72 do
        local a, r = i*2.4+seed, math.sqrt(i/72)*4.2
        local x, z = math.sin(a)*r, math.cos(a)*r
        local y = 3.46-0.085*r*r+0.29*math.sin(4*a)
        local color = scrap[i%#scrap+1]
        k.g:box(k.x+x,y,k.z+z, 1.8+i%4*0.17,0.34+i%3*0.14,1.13,color,a,math.sin(a)*0.45,0.2)
        if i%5 == 0 then k:rod(x-1,y,z, x+1,y+0.68,z+0.96, 0.25,oxide,6) end
    end
    if k.detail == 0 then
        for i = 1, 4 do Paint.face(k,i*1.6-4,1.21,5.81,0.52,1.7,0x9f742b,23) end
    end
end

function Salvage.draw(k, seed)
    for s = -1, 1, 2 do
        bunker(k:at(-7,0,s*9),seed+s)
        bundles(k:at(8,0,s*9))
    end
end

return Salvage
