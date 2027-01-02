local Houses = require("games.linden.klint.houses")
local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local Threshold = require("games.linden.klint.clubs.threshold")
local Backrooms = require("games.linden.klint.clubs.backrooms")
local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Seats = require("games.linden.seats")
local ends = require("games.linden.klint.houses.ends")
local Shell = {}
local finishes = {
    rubyrooms={M.wear+0x682434,M.planks+0x6e4842,0x24131a},
    aftercut={M.brick+0x393341,M.concrete+0x343542,0x181a24},
    velvetfinch={M.plaster+0x1b423c,M.planks+0x533627,0x273b35},
}

-- The service wing starts behind the public room. Each club brings its own length.
function Shell.seam(p) return Rooms.seam+p.extra end
function Shell.back(p) return Rooms.back+p.extra end

-- Collect boxes and seats in metres from the entrance. A turn in radians applies to free-standing pieces.
function Shell.solid(cell,origin)
    return function(x,z,w,d,h,y,yaw)
        local box = {x=origin.x+x,y=y or 0,z=origin.z+z,w=w,d=d,h=h,volume=true}
        if yaw then box.cos,box.sin = math.cos(yaw),math.sin(yaw) end
        cell.solids[#cell.solids+1] = box
    end
end

function Shell.seat(cell,origin)
    return function(x,z,yaw) Seats.add(cell,origin.x-cell.x+x,origin.z-cell.z+z,math.rad(yaw)) end
end

-- Extend the public room and move the entire service wing with it.
function Shell.fit(cell,b,design)
    local p,back = b.club,Shell.back(b.club)
    local center = b.x-p.origin.x
    local solid = Shell.solid(cell,p.origin)
    local function trim(x,y,z,w,h,d,part)
        if part=="back" then
            -- Two overlapping sections keep the lining continuous and below the acoustic wall cutoff.
            local span = w/2+0.001
            for i=-1,1,2 do solid(x+i*(w-span)/2,z,span,d,h,y-h/2) end
        else
            solid(x,z,w,d,h,y-h/2)
        end
    end
    solid(center,-(b.d+back)/2,b.w,b.d-back,b.h)
    local loft = design.loft
    if loft then solid(0,loft.back/2,14,-loft.back,b.h-loft.top,loft.top) end
    local open = loft and -loft.back or 0
    solid(0,-(back+open)/2,14,back-open,b.h-3.75,3.75)
    solid(0,0,2.2,0.24,1.08,2.67)
    for s=-1,1,2 do
        local wing = b.w/2-7+s*center
        solid(s*(7+wing/2),-back/2,wing,back,b.h)
        solid(s*4.05,0.04,5.9,0.32,3.75)
        -- Close the sliding pocket between the leaf face at -0.28 and the wall at -0.12.
        solid(s*1.67,-0.2,1.14,0.16,2.67)
        Threshold.pocket(s,trim)
        if p.id=="rubyrooms" then solid(s*3.23,0.32,3.19,0.38,2.76) end
    end
    Rooms.fit(function(x,z,...) solid(x,z-p.extra,...) end)
    Backrooms.solids(solid,Shell.seam(p))
    design.solids(solid)
    if design.seats then
        design.seats(Shell.seat(cell,p.origin))
    end
    solid(p.dj.x,p.dj.z,0.42,0.42,1.73)
    cell.venues = cell.venues or {}
    local room = {target=p,x=p.origin.x,z=p.origin.z-back/2,rx=7,rz=back/2}
    cell.venues[#cell.venues+1] = room
    -- Bind once to this grid's entrance. Distant scenery has no installed doors.
    for _,door in ipairs(cell.doors or {}) do
        if door.id==p.origin.door then
            room.door,room.title,room.club = door,p.name,true
            cell.clubRoom = room
            break
        end
    end
end

-- Retain the tower setbacks, fire escapes, factory windows and original roofline.
function Shell.block(g,cell,b,detail)
    local center = b.x-b.club.origin.x
    if detail<3 then b = setmetatable({x=b.x-cell.x,z=b.z-cell.z},{__index=b}) end
    Houses.draw(g,b,detail)
    if detail>2 then return end
    local first = g:vertexCount()
    local k = Kit.new(g,b,detail)
    local base = Masonry.scheme(b).base
    for s=-1,1,2 do
        local wing = b.w/2-7.12+s*center
        k:panel(s*(7+wing/2)-center,1.81,b.d/2-0.12,wing,4.62,base)
        local count = math.floor(wing/2.9)
        for i=1,count do
            local x = s*(7+(i-0.5)*wing/count)-center
            k:box(x,1.87,b.d/2,wing/count-0.45,2.95,0.26,M.iron+0x313336)
            k:panel(x,1.87,b.d/2+0.14,wing/count-0.68,2.72,M.glass+0x36474a)
            k:box(x,2.52,b.d/2+0.18,wing/count-0.56,0.07,0.08,0xb9975c)
        end
    end
    if b.club.id~="rubyrooms" then ends(k,b) end
    return first
end

-- A loft leaves the ceiling of the front hall to its own design.
function Shell.room(k,p,loft)
    local length = Shell.seam(p)-0.2
    local wall,floor,ceiling = unpack(finishes[p.id])
    k:box(0,-0.05,-length/2,14,0.12,length,floor)
    local open = loft and -loft.back or 0
    k:box(0,3.82,-(length+open)/2,14,0.14,length-open,ceiling)
    Rooms.draw(k,-p.extra,wall,floor)
    for s=-1,1,2 do
        k:box(s*7.04,1.87,-length/2,0.08,3.76,length,wall)
        k:box(s*6.977,0.11,-length/2,0.046,0.2,length,M.planks+p.brand.color)
        k:box(s*6.965,3.56,-length/2,0.075,0.19,length-0.02,p.brand.color)
    end
end

return Shell
