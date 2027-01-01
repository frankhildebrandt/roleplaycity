local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Handler = require("games.linden.klint.freight.handler")
local heap = require("games.linden.klint.freight.heap")
local Salvage = {handler={x=-7.4,z=0}}
local wall, seam = M.concrete+0x6b6457, 0x3f3b35
local scrap = M.palette(M.iron, {0x86412d, 0x595c5c, 0x734937, 0x3e494a, 0x655644})
local smear = {1,0.6,1.3,0.7,1.1,0.5,0.9,1.2}

function Salvage.populate(cell,x,z)
    for _, dx in ipairs({-7, 8}) do
        for side = -1, 1, 2 do
            cell.solids[#cell.solids+1] = {
                x=x+dx, z=z+side*9, w=dx < 0 and 11.6 or 9.2, d=11.6, h=dx < 0 and 3.8 or 3.31,
            }
        end
    end
    Handler.populate(cell,x+Salvage.handler.x,z+Salvage.handler.z)
end

-- Taper the dark bore inwards so only the exposed end of the pipe needs a cap.
local function bundles(k)
    for s = -1, 1, 2 do k:box(0,0.17,s*4, 9.2,0.3,1,M.planks+0x554331) end
    for layer = 0, 2 do
        for i = 0, 7-layer do
            local x, y = (i-3.5+layer*0.5)*1.1, 0.87+layer*0.95
            local color = scrap[(i+layer)%#scrap+1]
            k:rod(x,y,-5.75, x,y,5.75, 0.546,color,k.detail < 2 and 10 or 6)
            if k.detail < 2 then
                for s = -1, 1, 2 do k:tube(x,y,s*5.76,x,y,s*5.74, 0.452,0,10,0x211f1f) end
            end
        end
    end
end

-- Stacked ballast blocks interlock by their studs. The joints are drawn on the outer face.
local function blocks(k)
    k:box(0,1.2,0,11.6,2.4,0.6,wall)
    if k.detail > 1 then return end
    for i = -4,4 do k:box(i*1.28,2.46,0,0.5,0.13,0.34,wall) end
    for row = 0,2 do
        if row > 0 then Paint.face(k,0,row*0.8,0.306,11.6,0.035,seam) end
        for i = -3,3 do
            local x = (i+row%2*0.5)*1.6
            if math.abs(x) < 5.6 then Paint.face(k,x,row*0.8+0.4,0.306,0.03,0.78,seam) end
        end
    end
end

local function bunker(k, seed)
    for turn = 0,270,90 do blocks(k:at(0,0,0,turn):at(0,0,5.5)) end
    heap(k,seed,5.2,5.2,4.1)
    if k.detail > 0 then return end
    for turn = 0,270,90 do
        local face = k:at(0,0,0,turn)
        for i = 1,7 do
            local x,drop = (seed+turn/30+i*3.7)%11-5.5,0.4+(i*5+turn/90)%4*0.35
            Paint.face(face,x,2.4-drop/2,5.812,0.05+i%3*0.04,drop,M.concrete+0x5a4639)
        end
    end
end

-- The tracks and the falling scrap leave rust and oil between the two bunkers.
local function ground(k)
    for i = -2,2 do
        Paint.spot(k,-7+i*2.3,0.0335,(i%2-0.5)*2.2,1.3+i%3*0.4,0.9,M.concrete+0x51473e,smear,M.concrete+0x66635e)
    end
    for i = 1,16 do
        local a = i*2.4
        k:box(-7+math.cos(a)*(3.4+i%3*0.7),0.06,math.sin(a)*2.7,0.2+i%4*0.1,0.05,0.12+i%3*0.06,scrap[i%#scrap+1])
    end
end

function Salvage.draw(k, seed)
    for s = -1, 1, 2 do
        bunker(k:at(-7,0,s*9),seed+s)
        bundles(k:at(8,0,s*9))
    end
    if k.detail == 0 then ground(k) end
    Handler.draw(k:at(Salvage.handler.x,0,Salvage.handler.z),seed%2 == 0 and -84 or 97)
end

return Salvage
