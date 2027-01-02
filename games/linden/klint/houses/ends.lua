local Frame = require("games.linden.scenery.buildings.coastline.frame")
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Masonry = require("games.linden.klint.houses.masonry")
local canopy = require("games.linden.klint.houses.canopy")
local Gilt = require("games.linden.klint.houses.gilt.design")
local Ground = require("games.linden.klint.houses.gilt.ground")
local iron, zinc = M.iron+0x32383a, M.iron+0x626260
local print = M.exterior(M.plaster)

-- Three-colour block prints on the blank ends of former printing halls.
local function mural(k, x, z, seed)
    local s = z > 0 and 1 or -1
    local ink = print + (seed%2 == 0 and 0x343a3d or 0x334343)
    local oxide = print + (seed%3 == 0 and 0xa57b45 or 0x9b4935)
    local paper = print + 0xb5ab94
    k:panel(x, 2.08, z, 9.16, 3.14, ink)
    local u, v = x + s*(1.85+seed%5*0.19), z+s*0.014
    for i = 1, 24 do
        local a, b = (i-1)*math.pi/12, i*math.pi/12
        k:tri(u,2.1,v, u+s*1.25*math.cos(a),2.1+1.25*math.sin(a),v,
              u+s*1.25*math.cos(b),2.1+1.25*math.sin(b),v, oxide)
    end
    for i = 0, 17 do
        local h = 0.28 + ((seed+i*i*7)%23)*0.073
        k:panel(x+s*(i-8.5)*0.467, 0.82+h/2, z+s*0.03, 0.42,h, paper)
    end
    for i = 0, 5 do
        local a, b = x+s*(0.62-i*0.76), x+s*(0.32-i*0.76)
        local d = z+s*0.049
        k:tri(a,1.52,d, a+s*0.34,3.37,d, b-s*1.07,1.63,d, oxide)
    end
end

-- The rear wall is drawn turned around, so its place counts the other way. Walkable homes name their own pictures.
local function room(b, x, z, side)
    if not b.pictures then return Rooms.tint(Rooms.plan(b,true),b.seed+math.floor(x*7+z*13)) end
    if side then return b.pictures(z,true,0,x) end
    return b.pictures(-z,false,0,-x)
end

local function grille(k, x, z, width, grand, side, shallow)
    local s = z > 0 and 1 or -1
    local h = grand and 2.9 or 1.65
    k:panel(x, 1.97, z, width, h, iron)
    local b = k.b
    local tint = b.store and M.glass+0x39464d or room(b,x,z,side)
    k:panel(x, 1.97, z+s*0.024, width-0.18, h-0.21, tint)
    k:panel(x, 1.97, z+s*0.046, 0.085, h, iron)
    k:panel(x, 2.35, z+s*0.052, width, 0.078, iron)
    if k.detail > 0 then return end
    k:box(x, 1.93-h/2, z, width+0.22, 0.14, shallow and 0.19 or 0.28, zinc)
    if not grand then
        for i = -3, 3 do k:panel(x+i*width/7, 1.97, z+s*0.08, 0.039, h, iron) end
    end
end

-- A walled-up window keeps its sill and its lintel.
local function blind(k, x, z, width, trim)
    local s = z > 0 and 1 or -1
    k:panel(x, 1.97, z+s*0.02, width, 1.65, Masonry.infill)
    k:panel(x, 2.88, z+s*0.03, width+0.3, 0.22, trim)
    k:panel(x, 1.1, z+s*0.03, width+0.22, 0.14, trim)
end

local function service(k, x, z, shallow)
    local s = z > 0 and 1 or -1
    k:panel(x,1.36,z, 1.76,2.72, iron)
    k:panel(x,1.29,z+s*0.023, 1.56,2.58, zinc)
    k:box(x,2.83,z, 2.05,0.17,shallow and 0.2 or 0.47, iron)
    if k.detail > 0 then return end
    for i = 1, 5 do k:panel(x,1.75+i*0.094,z+s*0.038, 0.95,0.058, iron) end
    k:box(x+s*0.56,1.09,z+s*0.095, 0.22,0.044,0.085, iron)
end

-- Bays taken by houses/front/flank.lua on the side towards a cross street stay empty here.
return function(k, b, taken)
    if Gilt.clad(b) then return Ground.yard(k, b) end
    local side = Frame.turn(k)
    local grand = b.style == "luxury" or b.style == "finance"
    local back = Frame.turn(Frame.turn(k))
    local rear = b.d/2-0.066
    local bays = 2*math.floor(b.w/6.4)+1
    for i=1,bays do
        local x = (i-(bays+1)/2)*b.w/bays
        if x==0 then
            service(back,0,rear)
        else
            grille(back,x,rear,b.w/bays*0.72,grand)
        end
    end
    if not grand and b.seed%3~=0 then
        canopy(back,0,3.54,rear+0.17,3.27,b.seed)
    end
    local count = math.floor(b.d/3.2)
    local step = b.d/count
    local shallow = b.w < 18
    local trim = Masonry.scheme(b).trim
    for s = -1, 1, 2 do
        local z = s*(b.w/2-0.063)
        local art = b.style == "loft" and (b.seed+s)%3 ~= 0
        if art then mural(side, 0, z, b.seed) end
        for i = 1, count do
            local x = (i-(count+1)/2)*step
            local free = not (taken and s == b.flank and taken[i])
            if free and i == 2 and not grand and not art then
                service(side, x, z, shallow)
                if (b.seed+s)%3~=0 then
                    canopy(s==1 and side or Frame.turn(back),s*x,3.57,math.abs(z)+0.21,step+0.27,b.seed+3)
                end
            elseif free and (not art or math.abs(x)>6.3) then
                if grand or (i+b.seed)%5 ~= 0 then grille(side, x, z, step*(grand and 0.82 or 0.64), grand, true, shallow)
                else blind(side, x, z, step*0.64, trim) end
            end
        end
    end
end
