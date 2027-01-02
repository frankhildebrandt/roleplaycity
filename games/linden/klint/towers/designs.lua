-- The designs of the towers in Crown Point and between the wharves. A house brings its look from
-- district.lua, elsewhere its seed picks one.
local M = require("games.linden.scenery.materials")
local Designs = {}
local stone,brick,render,metal = M.exterior(M.concrete),M.exterior(M.brick),M.exterior(M.plaster),M.iron

-- Colours without a material are plain enamel. Lengths in metres. Sill is the opaque share of a storey, deep the way from the wall back to the glass.
local limestone = {name="limestone",tone="light",order="piers",wall=stone+0xc6b99e,spandrel=0x5d5a50,bars=0x716b5d,trim=stone+0xd6cbb2,
    pitch=3.3,pier=1.05,corner=1.9,rise=3.4,sill=0.40,deep=0.5,head=1.5}
local buff = {name="buff",tone="sand",order="piers",wall=render+0xb39a78,spandrel=0x5b4c3e,bars=0x6e5e4c,trim=stone+0xcdbd9c,
    pitch=2.9,pier=1.15,corner=2.3,rise=3.3,sill=0.44,deep=0.42,head=1.8}
local glazed = {name="glazed",tone="light",order="piers",wall=render+0xcfcabd,spandrel=0x6a4a3c,bars=0x6f655c,trim=render+0xdcd7cb,
    pitch=2.7,pier=0.95,corner=1.5,rise=3.4,sill=0.42,deep=0.4,head=1.2}
local russet = {name="russet",tone="red",order="piers",wall=render+0x85604e,spandrel=0x43332c,bars=0x553f35,trim=stone+0xc0ae8f,
    pitch=3.1,pier=1.3,corner=2.1,rise=3.2,sill=0.46,deep=0.38,head=1.6}
local slate = {name="slate",tone="grey",order="piers",wall=stone+0x7f858a,spandrel=0x394047,bars=0x565d63,trim=stone+0x9aa0a3,
    pitch=3.0,pier=0.85,corner=1.4,rise=3.5,sill=0.36,deep=0.55,head=1.3}
local bands = {name="bands",tone="light",order="ribbon",wall=render+0xbdb7a9,spandrel=0x4b4a46,bars=0x3a3f42,trim=render+0xcbc5b7,
    pitch=1.55,group=3,bar=0.3,rise=3.5,sill=0.45,deep=0.6}
local aluminium = {name="aluminium",tone="grey",order="ribbon",wall=metal+0x929a9e,spandrel=0x454c51,bars=0x50575c,trim=metal+0xa4abae,
    pitch=1.5,group=4,bar=0.22,rise=3.6,sill=0.38,deep=0.45}
local bronze = {name="bronze",tone="dark",order="curtain",wall=metal+0x312c27,spandrel=M.glass+0x2b2723,bars=0x40372d,trim=metal+0x2b2825,
    pitch=1.5,group=3,every=2,rib=0.34,proud=0.4,rise=3.6,sill=0.30}
local blue = {name="blue",tone="blue",order="curtain",wall=metal+0x52606a,spandrel=M.glass+0x33485a,bars=0x5c6b76,trim=metal+0x6c7a83,
    pitch=1.6,group=3,every=3,rib=0.3,proud=0.3,rise=3.7,sill=0.28}
local frame = {name="frame",tone="light",order="grid",wall=stone+0xb9b2a3,spandrel=stone+0x8d8779,bars=0x40464a,trim=stone+0xc7c0b1,
    pitch=3.1,pier=0.6,rise=3.3,sill=0.27,deep=0.95}

-- Masses and crowns that suit the age of each facade.
local classic,slab,modern = {"terraced","stepped","notched"},{"slab","twin","chamfered"},{"shaft","round","twin"}
local list = {
    {limestone,classic,{"lantern","pyramid","temple"}}, {bands,slab,{"plant","screen"}},
    {russet,classic,{"pyramid","tanks","temple"}}, {bronze,modern,{"louvres"}},
    {glazed,{"terraced","stepped","slab"},{"lantern","tanks","temple"}}, {blue,modern,{"louvres","wedge","plant"}},
    {buff,classic,{"temple","pyramid","tanks"}}, {frame,slab,{"plant","screen"}},
    {slate,classic,{"lantern","pyramid","temple"}}, {aluminium,modern,{"louvres","plant","wedge"}},
}

local entries = {}
for _,entry in ipairs(list) do entries[entry[1].name] = entry end

local function pick(choices,number)
    return choices[number%#choices+1]
end

-- The tallest house is the stepped limestone landmark. Narrow lots carry plain shafts. Few crowns are lit from below.
function Designs.of(b)
    local number = math.floor(b.seed*20/17)+math.floor(b.seed/101)
    if b.h>=170 then return {style=limestone,mass="terraced",crown="lantern",flood=true} end
    local entry = entries[b.look] or pick(list,number)
    local mass = b.w<20 and (entry[1].order=="piers" and "notched" or "chamfered") or pick(entry[2],math.floor(number/10))
    local crown = pick(entry[3],math.floor(number/3))
    return {style=entry[1],mass=mass,crown=crown,flood=b.h>110 and (crown=="lantern" or crown=="pyramid")}
end

-- The design of this name in the colours and measures of one house.
function Designs.dressed(name,more)
    return setmetatable(more,{__index=entries[name][1]})
end

-- The street-facing part below the first setback.
function Designs.podium(b)
    return 9+b.seed%10
end

return Designs
