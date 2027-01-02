-- The materials of the houses. Every look is the handwriting of one architect: masonry, slab edges, timber, frames,
-- openings, railing and roof belong together.
local M = require("games.linden.scenery.materials")
local Finishes = {}
-- Trowelled render and dressed slab edges keep a crisp line, rough stone may chip.
local smooth,ashlar = M.wear,M.flags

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
-- Towards the garden every villa opens up in one, two or three wide fronts of sliding doors. Timber is oiled and even.
local narrow,tall = {share=0.52,sill=0.86,head=2.42},{share=0.62,sill=0.14,head=2.62}
local looks = {
    limestone = finish(smooth+0xe2d7c0,smooth+0xefe7d6,smooth+0x66503f,M.lacquer+0x4a3a2c,0x526265,
        {window=tall,garden=2,bond=smooth+0xb3a78f,rail="glass",door=M.lacquer+0x3d3029,gate=M.lacquer+0x54402f}),
    whitewash = finish(smooth+0xefe5d1,smooth+0xf6f2e8,smooth+0x745b47,M.lacquer+0x2a2d2e,0x4e6874,
        {window=narrow,garden=3,rail="bars",pitched=M.roof+0x555a5c,door=M.lacquer+0x2e4a57,gate=M.lacquer+0xe9e4d8}),
    stucco = finish(smooth+0xf3eee2,smooth+0xf8f5ec,smooth+0x695240,M.lacquer+0x3b4244,0x49637a,
        {mixed=true,garden=1,rail="solid",door=M.lacquer+0x2f4653,gate=M.lacquer+0x3b4244}),
    mission = finish(M.plaster+0xe5ceae,smooth+0xefe2c8,smooth+0x513c2e,M.lacquer+0x3d2b20,0x526265,
        {window={share=0.46,sill=0.72,head=2.4},garden=3,rail="bars",pitched=M.roof+0xb27d5a,door=M.lacquer+0x5b3329,
            gate=M.lacquer+0x5a3b28}),
    pavilion = finish(smooth+0xe0d2b8,smooth+0xf1ebdd,smooth+0x775c47,M.lacquer+0x4b4339,0x4e6874,
        {garden=1,bond=smooth+0xb5a88e,rail="glass",door=M.lacquer+0x8a4b31,gate=M.lacquer+0xe6dfd0}),
    coral = finish(M.plaster+0xe8cdb2,smooth+0xf6f1e5,smooth+0x7b624e,M.lacquer+0xe9e5da,0x49637a,
        {window=narrow,garden=2,rail="solid",shutter=M.lacquer+0x7b9c94,door=M.lacquer+0x587f78,gate=M.lacquer+0xf0eadc,
            soffit=smooth+0xf0e9da}),
    anthracite = finish(smooth+0x4b4c4a,smooth+0x33322f,smooth+0x7f6249,M.lacquer+0x87653f,0x425962,
        {mixed=true,garden=1,bond=smooth+0x393a38,rail="glass",door=M.lacquer+0x87653f,gate=M.lacquer+0x3a3834}),
    cedar = finish(smooth+0x664a3b,smooth+0xeee5d3,smooth+0x664a3b,M.lacquer+0x2e2a26,0x425659,
        {base=M.concrete+0xc6bca8,mixed=true,garden=2,slats=smooth+0x3e2b21,rail="glass",door=M.lacquer+0x2e2a26,
            gate=M.lacquer+0x3c322a,soffit=smooth+0x98795e}),
    prairie = finish(M.brick+0x7f6055,smooth+0xe6dac2,smooth+0x574032,M.lacquer+0x33291f,0x4e6069,
        {base=smooth+0xd8ccb5,window={share=0.58,sill=0.72,head=2.5},garden=3,rail="solid",pitched=M.roof+0x6b5647,
            door=M.lacquer+0x6f2f25,gate=M.lacquer+0x4b382b,soffit=smooth+0xa98c6d}),
}
-- The apartment houses take coarser stone and sawn boards, which suit their size.
local flats = {
    limestone = finish(ashlar+0xe3d6bd,smooth+0xe6dcc7,M.planks+0x715845,M.lacquer+0x3b332c,0x526265,{soffit=M.planks+0xa48a6b,bond=smooth+0xab9f88}),
    stucco = finish(M.plaster+0xf0ebdf,smooth+0xf4f0e5,M.planks+0xa0866a,M.lacquer+0x45494a,0x49637a),
    mission = finish(M.plaster+0xe0caa7,smooth+0xeadfc9,M.planks+0x6c4d38,M.lacquer+0x3d3027,0x526265),
    pavilion = finish(smooth+0xdfd3bd,smooth+0xe8dfcd,M.planks+0xa68c6c,M.lacquer+0x4b4339,0x4e6874,{bond=smooth+0xaa9d85}),
    coral = finish(M.plaster+0xe8d3bb,smooth+0xf6f1e5,M.planks+0x9a7a58,M.lacquer+0xe9e5da,0x49637a,{soffit=smooth+0xf0e9da}),
    slate = finish(ashlar+0xa39b8d,smooth+0x5b554c,M.planks+0xa78a69,M.lacquer+0x2b2c2d,0x425962,{bond=smooth+0x746c60}),
    anthracite = finish(smooth+0x565654,smooth+0x3c3a36,smooth+0x7f6249,M.lacquer+0x87653f,0x425962,{bond=smooth+0x40403e,soffit=M.planks+0xa48a6b}),
    brick = finish(M.brick+0x7f6055,smooth+0xe6dac2,smooth+0x574032,M.lacquer+0x33291f,0x4e6069,{soffit=M.planks+0xa48a6b}),
    cedar = finish(smooth+0xe7dcc6,smooth+0xf1eadb,smooth+0x664a3b,M.lacquer+0x2e2a26,0x425659,{bond=smooth+0xb5a88f,soffit=smooth+0x98795e}),
}
local order = {"limestone","prairie","stucco","cedar","mission","pavilion","anthracite","coral","whitewash"}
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
    return (b.home=="apartments" and flats or looks)[name]
end

return Finishes
