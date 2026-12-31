local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Wall = require("games.linden.scenery.buildings.wall")
local windows = require("games.linden.klint.houses.windows")

local function ignore() end
local mesh = setmetatable({},{__index=function() return ignore end})

local function motif(color)
    return color%256-math.floor(color/65536)%256-24
end

-- Spell a row as one letter per room and look for a group of up to three letters that stands there three times running.
local function varied(row)
    local text = {}
    for i,style in ipairs(row) do text[i] = string.char(65+style) end
    text = table.concat(text)
    for size=1,3 do
        local group = "("..("."):rep(size)..")%1%1"
        assert(not text:find(group),text)
    end
end

-- A varied row changes nothing but the motif, which still belongs to the use of the house.
local function row(plan,seed)
    local known,list,shown = {},{},{}
    for _,style in ipairs(plan) do known[style] = true end
    for i=1,16 do
        local plain,tint = Rooms.tint(plan,seed+i*11),Rooms.tint(plan,seed+i*11,list)
        shown[i] = motif(tint)
        assert(known[shown[i]] and plain-motif(plain)==tint-shown[i])
        assert(i>2 or plain==tint)
    end
    varied(shown)
end

for _,kind in ipairs({"hotel","offices","villa","terrace","warehouse","workshop","loft","sail loft","textile studio",
        "sculpture studio","photo studio","publisher","nightclub"}) do
    local plan = Rooms.plan({frontage={kind=kind}})
    for seed=1,2000 do row(plan,seed*37) end
end
local stairs = {}
for i=1,12 do assert(Rooms.tint(Rooms.stairs,i,stairs)==Rooms.tint(Rooms.stairs,i)) end

-- Draw one wall of a house and keep the tint of every pane by its place, and the motifs row by row.
local function paint(b,detail,side)
    b.x,b.y,b.z,b.facing = 0,0,0,1
    local k,panes,rows = Kit.new(mesh,b,detail),{},{}
    function k:panel(x,y,_,_,_,color)
        local material = color-color%0x1000000
        if material~=M.lit and material~=M.glass then return end
        panes[x..":"..y] = color
        rows[y] = rows[y] or {}
        table.insert(rows[y],motif(color))
    end
    local face = Wall.new(k,b.w-0.24,(b.d-0.24)/2,0)
    face.bottom = 4.12
    windows(face,b,4.12,b.h-0.39,side)
    return panes,rows
end

local function same(a,b)
    for spot,color in pairs(a) do assert(b[spot]==color,spot) end
    for spot in pairs(b) do assert(a[spot],spot) end
end

-- The offices above Velvet Finch, the workshops above Aftercut and a wall with real flats behind two openings.
local houses = {
    {style="finance",seed=83953,w=35,d=31,h=12},
    {style="loft",seed=72575,w=17.9,d=32,h=33,frontage={kind="sail loft"}},
    {style="estate",seed=4711,w=35,d=16,h=20,cuts={front={{[3]=true,[7]=true}}}},
}
local first = {}
for i,b in ipairs(houses) do
    local rows
    first[i],rows = paint(b,0)
    assert(next(rows),"No furnished panes")
    for _,styles in pairs(rows) do varied(styles) end
    for _,styles in pairs(select(2,paint(b,0,true))) do varied(styles) end
end
for i=#houses,1,-1 do
    same(first[i],(paint(houses[i],1)))
    same(first[i],(paint(houses[i],0)))
end
