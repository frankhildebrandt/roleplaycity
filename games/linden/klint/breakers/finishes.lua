-- The materials of the houses. Every look is the handwriting of one architect: masonry, slab edges, timber, frames,
-- openings, railing and roof belong together.
local M = require("games.linden.scenery.materials")
local Finishes = {}
-- Trowelled render and dressed slab edges keep a crisp line, rough stone may chip.
local smooth,ashlar,cedar = M.wear,M.flags,M.planks

local function finish(stone,trim,wood,metal,glass,more)
    local p = more or {}
    p.stone,p.trim,p.wood,p.metal,p.glass,p.lit = stone,trim,wood,metal,M.glass+glass,M.lit+glass
    p.soffit = p.soffit or wood
    return p
end

-- The bespoke houses at 2 and 6 Crown Walk and the villa on Net Loft Road keep their own materials.
Finishes.chalk = finish(M.concrete+0xc5bca9,M.plaster+0xeee9db,M.planks+0x976444,M.iron+0x292d2e,0x4e6874)
Finishes.flint = finish(M.concrete+0x605e58,M.plaster+0x36393a,M.planks+0xb37a4e,M.iron+0x21242a,0x425962)
Finishes.copper = finish(M.concrete+0x786f65,M.plaster+0xcebba3,M.planks+0x845c3e,M.iron+0x394845,0x425659)

-- Openings are given as the share of a bay, the sill and the head. Without them a wall is glazed from floor to ceiling.
local narrow,tall = {share=0.52,sill=0.86,head=2.42},{share=0.66,sill=0.14,head=2.62}
local looks = {
    shingle = finish(cedar+0xb3b1a9,smooth+0xf0ebdf,cedar+0xa3a199,M.lacquer+0xe6e2d6,0x4e6874,
        {base=M.concrete+0xbdb29d,window=narrow,rail="bars",pitched=M.roof+0x817a6e,door=M.lacquer+0x35505f,soffit=smooth+0xe3dccb}),
    limestone = finish(ashlar+0xe3d6bd,smooth+0xe6dcc7,M.planks+0x715845,M.lacquer+0x3b332c,0x526265,
        {window=tall,rail="glass",door=M.lacquer+0x3d3029,soffit=M.planks+0xa48a6b}),
    stucco = finish(M.plaster+0xf0ebdf,smooth+0xf4f0e5,M.planks+0xa0866a,M.lacquer+0x45494a,0x49637a,
        {mixed=true,rail="solid",door=M.lacquer+0x2f4653}),
    mission = finish(M.plaster+0xe0caa7,smooth+0xeadfc9,M.planks+0x6c4d38,M.lacquer+0x3d3027,0x526265,
        {window={share=0.46,sill=0.72,head=2.4},rail="bars",pitched=M.roof+0xb27d5a,door=M.lacquer+0x5b3329}),
    pavilion = finish(smooth+0xdfd3bd,smooth+0xe8dfcd,M.planks+0xa68c6c,M.lacquer+0x4b4339,0x4e6874,
        {rail="glass"}),
    coral = finish(M.plaster+0xe8d3bb,smooth+0xf6f1e5,M.planks+0x9a7a58,M.lacquer+0xe9e5da,0x49637a,
        {window=narrow,rail="solid",shutter=M.lacquer+0x7b9c94,door=M.lacquer+0x587f78,soffit=smooth+0xf0e9da}),
    slate = finish(ashlar+0xa39b8d,smooth+0x5b554c,M.planks+0xa78a69,M.lacquer+0x2b2c2d,0x425962,
        {mixed=true,rail="glass",door=M.planks+0xa78a69}),
    dune = finish(cedar+0xb0a48f,smooth+0xd3c9b6,cedar+0xbaae99,M.lacquer+0x4a453e,0x425659,
        {base=M.concrete+0xbdb29d,mixed=true,rail="bars",door=M.lacquer+0x3e4b45,soffit=M.planks+0xa99274}),
}
Finishes.looks = looks
local order = {"limestone","shingle","stucco","mission","pavilion","coral","slate","dune"}
local placed = {}

local function distance(b,name)
    local gap = 1e6
    for _,o in ipairs(placed) do
        if o.name==name then gap = math.min(gap,(o.x-b.x)^2+(o.z-b.z)^2) end
    end
    return gap
end

-- Take the handwriting whose last work stands furthest away, so that neighbours never share one.
function Finishes.choose(b,name)
    if not name then
        local best = -1
        for i=0,#order-1 do
            local other = order[(math.floor(b.seed/19)+i)%#order+1]
            local gap = distance(b,other)
            if gap>best then name,best = other,gap end
        end
    end
    placed[#placed+1] = {name=name,x=b.x,z=b.z}
    return looks[name]
end

return Finishes
