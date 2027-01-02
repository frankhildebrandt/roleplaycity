local Edge = require("games.linden.klint.towers.edge")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Sites = require("games.linden.klint.hotels.sites")
local Wall = require("games.linden.scenery.buildings.wall")
local design = require("games.linden.klint.oldtown.design")
local oldHouses = require("games.linden.klint.oldtown").houses
local oldWindows = require("games.linden.klint.oldtown.windows")
local portals = require("games.linden.klint.oldtown.portals")
local residences = {villa=require("games.linden.klint.breakers.villa"),apartments=require("games.linden.klint.breakers.apartments")}
local shell = require("games.linden.klint.hotels.shell")
local windows = require("games.linden.klint.houses.windows")
local tint, suites, offices = Rooms.tint, Rooms.plan({frontage={kind="hotel"}}), Rooms.plan({frontage={kind="offices"}})

local function ignore() end
local mesh = setmetatable({},{__index=function() return ignore end})

local function motif(color)
    return color%256-math.floor(color/65536)%256-24
end

-- Spell a row as one letter per room. Equal rooms may only form a short series, pairs and trios may not stand there
-- three times running.
local function varied(row,alike)
    local text = {}
    for i,style in ipairs(row) do text[i] = string.char(65+style) end
    text = table.concat(text)
    for _,series in ipairs({"([^@])"..("%1"):rep(alike),"([^@][^@])%1%1","([^@][^@][^@])%1%1"}) do assert(not text:find(series),text) end
end

local function tone(color)
    return color%0x1000000-motif(color)
end

-- A varied row changes nothing but the motif, which still belongs to the use of the house. Offices share one tone as well.
local function row(plan,seed)
    local known,list,shown,first = {},{},{}
    for _,style in ipairs(plan) do known[style] = true end
    for i=1,16 do
        local plain,color = tint(plan,seed+i*11),tint(plan,seed+i*11,list)
        shown[i] = motif(color)
        assert(known[shown[i]] and math.floor(plain/0x1000000)==math.floor(color/0x1000000))
        if i==1 then first = tone(color) end
        assert(tone(color)==(plan==offices and first or tone(plain)))
        assert(i>(plan==offices and 1 or 2) or plain==color)
    end
    varied(shown,plan==suites and 3 or 2)
end

for _,kind in ipairs({"hotel","offices","villa","terrace","warehouse","workshop","loft","sail loft","textile studio",
        "sculpture studio","photo studio","publisher","nightclub"}) do
    local plan = Rooms.plan({frontage={kind=kind}})
    for seed=1,2000 do row(plan,seed*37) end
end
local stairs = {}
for i=1,12 do assert(tint(Rooms.stairs,i,stairs)==tint(Rooms.stairs,i)) end

-- Collect the tint of every pane by its place, and the motifs of each row from left to right.
-- With a reach in pane widths, a wider gap such as a wooden field or an open doorway interrupts the row.
-- On towers the equal panes side by side belong to one office, and the glass in front of the slabs has no room.
local function collect(draw,detail,reach)
    local panel,panes,rows,last = Kit.panel,{},{},{}
    local frames,count = {},0
    function Kit.panel(frame,x,y,z,w,_,color,side)
        local material = color-color%0x1000000
        if material~=M.lit and material~=M.glass then return end
        if not frames[frame] then frames[frame],count = count,count+1 end
        local wall,at = table.concat({frames[frame],side and "side" or "front",side and x or z,y},":"),side and z or x
        panes[wall..":"..at] = color
        rows[wall] = rows[wall] or {}
        if reach and last[wall] and at-last[wall]>reach*w then table.insert(rows[wall],-1) end
        last[wall] = at
        table.insert(rows[wall],motif(color))
    end
    local pane = Edge.pane
    function Edge.pane(edge,u,_,low,_,_,color)
        local material,style = color-color%0x1000000,motif(color)
        if material~=M.lit and material~=M.glass or style<0 or style>12 then return end
        if not frames[edge] then frames[edge],count = count,count+1 end
        local wall = frames[edge]..":"..low
        local row = rows[wall] or {}
        if last[wall]~=color then row[#row+1] = style end
        panes[wall..":"..u],rows[wall],last[wall] = color,row,color
    end
    draw(detail)
    Kit.panel,Edge.pane = panel,pane
    return panes,rows
end

local function same(a,b,bits)
    for spot,color in pairs(a) do assert(b[spot] and bits(b[spot])==bits(color),spot) end
    for spot in pairs(b) do assert(a[spot],spot) end
end

local function whole(color) return color end
local function light(color) return math.floor(color/0x1000000) end

-- Both near detail levels show the same rooms. Without the memory of a row the same lamps burn.
local function check(draw,alike,reach)
    local panes,rows = collect(draw,0,reach)
    for _,styles in pairs(rows) do varied(styles,alike) end
    same(panes,(collect(draw,1)),whole)
    Rooms.tint = function(plan,key,_,lit) return tint(plan,key,nil,lit) end
    local plain = collect(draw,0)
    Rooms.tint = tint
    same(panes,plain,light)
    return rows,panes
end

-- The offices above Velvet Finch, the workshops above Aftercut and a wall with real flats behind two openings.
for _,b in ipairs({
    {style="finance",seed=83953,w=35,d=31,h=12},
    {style="loft",seed=72575,w=17.9,d=32,h=33,frontage={kind="sail loft"}},
    {style="estate",seed=4711,w=35,d=16,h=20,cuts={front={{[3]=true,[7]=true}}}},
}) do
    b.x,b.y,b.z,b.facing = 0,0,0,1
    for _,side in ipairs({false,true}) do
        local rows = check(function(detail)
            local face = Wall.new(Kit.new(mesh,b,detail),b.w-0.24,(b.d-0.24)/2,0)
            face.bottom = 4.12
            windows(face,b,4.12,b.h-0.39,side)
        end,2)
        assert(next(rows),"No furnished panes")
    end
end

local painted,landings = 0,0
for _,b in ipairs(oldHouses) do
    if not b.shed and not b.home and b.floors>1 then
        local wall,p = design(b)
        local function frame(detail)
            local k = Frame.new(mesh,{x=0,z=0},b,detail)
            k.b,k.panel = b,Kit.panel
            return k
        end
        local rows = check(function(detail) oldWindows(frame(detail),b,wall,p,b.w,b.d/2,true) end,2)
        painted = painted+(next(rows) and 1 or 0)
        if not b.shop then
            rows = check(function(detail) portals(frame(detail),b,p,b.w,b.d/2,0) end,2,1.5)
            landings = landings+(next(rows) and 1 or 0)
        end
    end
end
assert(painted>800 and landings>400)

-- The closed houses of the Breakers and the blocks around real homes. A villa somebody lives in has no painted rooms.
require("games.linden")
local breakers = {villa=0,apartments=0}
for _,b in ipairs(oldHouses) do
    if b.home and not b.interior and not (b.home=="villa" and b.residents) then
        check(function(detail) residences[b.home](Frame.new(mesh,{x=0,z=0},b,detail),b) end,2,1.5)
        breakers[b.home] = breakers[b.home]+1
    end
end
assert(breakers.villa==82 and breakers.apartments==20)

-- Most windows above the lobby of a hotel still show a guest room.
for _,s in ipairs(Sites) do
    local guests,all = 0,0
    local _,panes = check(function(detail) shell(mesh,{x=0,z=0},s,detail) end,3)
    for spot,color in pairs(panes) do
        if not spot:find(":1.98:",1,true) then all,guests = all+1,guests+(motif(color)==9 and 1 or 0) end
    end
    assert(guests>all*0.6,("%s · %d of %d"):format(s.name,guests,all))
end
