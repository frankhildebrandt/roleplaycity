local Parasol = require("games.linden.scenery.coast.beach").parasol
local Balcony = require("games.linden.scenery.traces.models.balcony")
local Coast = require("games.linden.scenery.coast.frame")
local hedge = require("games.linden.scenery.gardens.hedge")
local Planting = require("games.linden.scenery.gardens.planting")
local shrub = require("games.linden.scenery.planter.shrub")
local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.breakers.masonry")
local Yard = {}
local privet,mulch = M.leaves+0x49632f,M.soil+0x4a3b2e
local slab,joint = M.flags+0xb9b0a0,M.wear+0x6b655b
local teak,canvas,shell = M.planks+0x9a7047,0xece5d6,M.concrete+0xcfc5b4
local leaves = M.palette(M.leaves,{0x34472d,0x456331,0x557638,0x75914c,0x91a858})
local cloths = {0x31536a,0xb9a27d,0x6c7f6d}

-- The plots lie on level ground, so every root starts at the base of the house.
local function level() return 0 end
local function here() return 0,0 end

local function row(k,box,seed)
    local own = k:at(box.u,0,box.v,box.turn)
    if box.wall then return Masonry.fence(own,box.width,box.h,box.wall) end
    if k.detail==3 then return own:box(0,box.h/2,0,box.width,box.h,0.76,privet) end
    hedge(own,{width=box.width,h=box.h,seed=seed,paint=1,point=here},level)
end

local function border(k,box,seed)
    if k.detail==3 then return end
    local own = k:at(box.u,0,box.v,box.turn)
    own:box(0,-0.06,0,box.width,0.18,0.82,mulch)
    Planting.border(own,{kind="roses",width=box.width,h=box.h,seed=seed,point=here},level)
end

local function lounger(k,cloth)
    k:box(0,0.27,0.1,0.66,0.07,1.9,teak)
    k:box(0,0.345,0.35,0.6,0.08,1.36,cloth)
    k:tri(-0.3,0.37,-0.3,0.3,0.37,-0.3,0.3,0.84,-0.85,cloth)
    k:tri(-0.3,0.37,-0.3,0.3,0.84,-0.85,-0.3,0.84,-0.85,cloth)
    k:tri(-0.33,0.3,-0.3,0.33,0.8,-0.89,0.33,0.3,-0.3,teak)
    k:tri(-0.33,0.3,-0.3,-0.33,0.8,-0.89,0.33,0.8,-0.89,teak)
    for s=-1,1,2 do
        for _,z in ipairs({-0.75,0.95}) do k:box(s*0.27,0.12,z,0.06,0.24,0.06,teak) end
    end
end

-- Every piece stands on the terrace in the frame of the house: distance from the middle, from the rear wall, width, depth, height.
local function bowl(u) return {u,3.3,0.56,0.56,0.9,draw="tree"} end
local function shade() return {0,2.25,0.16,0.16,2.9,draw="parasol"} end
local settings = {
    {shade(),{0.95,2.1,0.7,2,0.5,draw="lounger"},{-0.95,2.1,0.7,2,0.5,draw="lounger"}},
    {shade(),{0.42,2.25,0.55,0.55,0.7,draw="table"},{1.15,2.25,0.5,0.5,0.85,draw="chair",turn=-90},
        {-0.55,2.25,0.5,0.5,0.85,draw="chair",turn=90}},
}

function Yard.furniture(b)
    local list = {}
    for _,piece in ipairs(settings[b.seed%#settings+1]) do list[#list+1] = piece end
    for s=-1,1,2 do list[#list+1] = bowl(s*(b.w/2-0.9)) end
    return list
end

local draw = {lounger=lounger,table=Balcony.kaffeetisch,chair=Balcony.drahtstuhl}
function draw.tree(k)
    k:bevel(0,0.25,0,0.56,0.5,0.56,shell,0.03)
    k:box(0,0.49,0,0.46,0.04,0.46,mulch)
    shrub(k.g,k.x,k.y+0.5,k.z,0.37,0.72,k.x+k.z,leaves,6,k.detail==0 and 16 or nil)
end

local function parasol(k,own)
    local site = {x=own.x,y=own.y,z=own.z,yaw=own.yaw,color=canvas}
    Parasol(Coast.new(k.g,{x=0,z=0},site,k.detail),site)
end

local function terrace(k,b)
    local t = b.lot.terrace
    k:box(0,t.top/2-0.15,t.v,t.w,t.top+0.3,t.d,slab)
    if k.detail>1 then return end
    if k.detail==0 then
        for i=1,math.floor(t.w/1.2) do k:joint(i*1.2-t.w/2,t.top+0.002,t.v,0.014,t.d,0.5) end
        for i=1,3 do k:joint(0,t.top+0.002,t.v+i*0.95-t.d/2,t.w,0.014,0.5) end
    end
    for _,piece in ipairs(Yard.furniture(b)) do
        local own = k:at(piece[1],t.top,-b.d/2-piece[2],piece.turn)
        if piece.draw=="parasol" then parasol(k,own)
        else draw[piece.draw](own,cloths[b.seed%#cloths+1]) end
    end
end

function Yard.draw(k,b)
    for i,box in ipairs(b.lot.hedges) do row(k,box,b.seed%97+i*13) end
    for i,box in ipairs(b.lot.borders) do border(k,box,b.seed%89+i*11) end
    if b.lot.terrace then terrace(k,b) end
end

return Yard
