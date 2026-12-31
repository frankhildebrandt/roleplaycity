local Kit = require("games.linden.scenery.buildings.kit")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Wall = require("games.linden.scenery.buildings.wall")
local M = require("games.linden.scenery.materials")
local windows = require("games.linden.klint.houses.windows")
local tower = require("games.linden.klint.houses.towers")
local roof = require("games.linden.klint.houses.roofs")
local skin = {
    tenement=M.exterior(M.brick)+0x854836, finance=M.concrete+0x9b9586,
    loft=M.exterior(M.brick)+0x78483c, mill=M.salt+0x714338,
    estate=M.exterior(M.plaster)+0x9f907c,
}
local stone = M.exterior(M.concrete)+0x80776d
local Shell = {}

-- Preserve the actual block silhouette, including tower setbacks above the shop.
local function tier(k,b,scale,low,high,color)
    local w,d = (b.w-0.18)*scale,(b.d-0.18)*scale
    for s=-1,1,2 do
        local face = Wall.new(k,w,s*d/2,color)
        local side = Wall.new(Frame.turn(k),d,s*w/2,color)
        local base = low==0 and 4.12 or low
        face.bottom,side.bottom = base,base
        windows(face,b,base,high-0.39)
        windows(side,b,base,high-0.39,true)
    end
    k:box(0,high-0.195,0,w+0.18,0.39,d+0.18,M.iron+0x393e41)
end

function Shell.draw(g,cell,house,detail)
    local b = house
    if detail<3 then
        b = setmetatable({x=house.x-cell.x,z=house.z-cell.z},{__index=house})
    end
    local k = Kit.new(g,b,detail)
    -- The sill leaves a 16 cm strip between its end and the outside corner.
    if detail==0 then k.drainInset=0.09 end
    local first,color = g:vertexCount(),skin[b.style]
    if b.style=="finance" then tower(k,b,color,tier)
    else
        tier(k,b,1,0,b.h,color)
        roof(k,b,color)
    end
    local wing = (b.w-14.4)/2
    k:box(0,1.88,-6.1,b.w,4.24,b.d-12.2,stone)
    k:box(0,4.01,0,b.w+0.02,0.24,b.d+0.08,stone)
    for s=-1,1,2 do
        k:box(s*(7.2+wing/2),1.88,(b.d-12.2)/2,wing,4.24,12.2,stone)
        if detail<2 then
            local count = math.floor(wing/2.5)
            for i=1,count do
                local x = s*(7.2+(i-0.5)*wing/count)
                k:panel(x,1.93,b.d/2+0.015,wing/count-0.48,2.38,M.glass+0x36434b)
                k:box(x,0.71,b.d/2,wing/count-0.32,0.12,0.34,color)
            end
        end
    end
    if detail<2 then g:wallUV(first,b.x,b.y,b.z,b.w,b.d) end
end

function Shell.fit(cell,b)
    local function fill(x,z,w,d,y)
        local solid = {x=b.x+x,y=y,z=b.z+z,w=w,d=d,h=b.h-y,volume=true}
        cell.solids[#cell.solids+1] = solid
    end
    fill(0,-6,b.w,b.d-12,0)
    fill(0,(b.d-12)/2,14,12,3.75)
    for s=-1,1,2 do fill(s*(b.w+14)/4,(b.d-12)/2,(b.w-14)/2,12,0) end
end

return Shell
