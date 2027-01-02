-- The designs of the towers in Crown Point and between the wharves. A house brings its look from
-- district.lua, elsewhere its seed picks one.
local M = require("games.linden.scenery.materials")
local Tones = require("games.linden.klint.towers.tones")
local Designs = {}
local stone,brick,render,metal = M.exterior(M.concrete),M.exterior(M.brick),M.exterior(M.plaster),M.iron

-- Colours without a material are plain enamel. Lengths in metres. Each house takes one of the walls. Recess is the tone of
-- the stone below the windows against the wall, if it has no colour of its own. Sill is the opaque share of a storey,
-- deep the way from the wall back to the glass, light the width of one window between two piers and belt the number of
-- storeys from one ornamental course to the next. Guests holds the measures in front of hotel rooms.
local limestone = {name="limestone",tone="light",order="piers",walls={stone+0xbfb298,stone+0xb4a88f},recess=0.66,bars=0x716b5d,trim=stone+0xd0c5ac,
    pitch=5.0,pier=1.5,corner=2.4,rise=3.5,sill=0.29,deep=0.5,head=1.5,light=1.6,belt=7}
local buff = {name="buff",tone="sand",order="piers",walls={render+0xa88f70,render+0x9c866c,render+0xb09a7e},recess=0.74,bars=0x6e5e4c,trim=stone+0xc4b494,
    pitch=3.6,pier=1.6,corner=1.8,rise=3.4,sill=0.30,deep=0.42,head=1.8,light=2.0}
local glazed = {name="glazed",tone="light",order="piers",walls={render+0xc6c1b2,render+0xbcb7aa},spandrel=0x7f7d6c,bars=0x6f655c,trim=render+0xd6d1c4,
    pitch=4.5,pier=1.35,corner=2.0,rise=3.5,sill=0.30,deep=0.4,head=1.2,light=1.55,belt=5}
local russet = {name="russet",tone="red",order="piers",walls={render+0x7c5d4e,render+0x6d5347,render+0x866a58},recess=0.72,bars=0x553f35,trim=stone+0xb3a287,
    pitch=4.1,pier=1.6,corner=1.7,rise=3.4,sill=0.30,deep=0.38,head=1.6,light=1.2,
    guests={pitch=3.1,pier=1.3,corner=2.1,rise=3.2,sill=0.46}}
local slate = {name="slate",tone="grey",order="piers",walls={stone+0x7f8486,stone+0x8b8d8a},recess=0.60,bars=0x565d63,trim=stone+0x9aa0a3,
    pitch=5.4,pier=1.2,corner=1.8,rise=3.5,sill=0.29,deep=0.55,head=1.3,light=1.4,belt=9}
local bands = {name="bands",tone="light",order="ribbon",walls={render+0xb5afa2,render+0xa8a59c},spandrel=0x4b4a46,bars=0x3a3f42,trim=render+0xc3bdb0,
    pitch=1.55,group=3,bar=0.3,rise=3.5,sill=0.45,deep=0.6,blinds=0.16}
local aluminium = {name="aluminium",tone="grey",order="ribbon",walls={metal+0x929a9e},spandrel=0x454c51,bars=0x50575c,trim=metal+0xa4abae,
    pitch=1.5,group=4,bar=0.22,rise=3.6,sill=0.38,deep=0.45,blinds=0.14}
local bronze = {name="bronze",tone="dark",order="curtain",walls={metal+0x312c27},spandrel=M.glass+0x4a3a2b,bars=0x76695a,trim=metal+0x2b2825,
    pitch=1.5,group=3,every=2,rib=0.22,proud=0.3,rise=3.6,sill=0.34,blinds=0.10,
    guests={rib=0.34,proud=0.4,sill=0.30}}
local blue = {name="blue",tone="blue",order="curtain",walls={metal+0x52606a},spandrel=metal+0x4f7077,bars=0x76858d,trim=metal+0x6c7a83,
    pitch=1.6,group=3,every=3,rib=0.2,proud=0.2,rise=3.7,sill=0.30,blinds=0.16,
    guests={rib=0.3,proud=0.3,sill=0.28}}
local frame = {name="frame",tone="light",order="grid",walls={stone+0xaea798,stone+0xa39f95},spandrel=stone+0x8d8779,bars=0x40464a,trim=stone+0xbbb4a5,
    pitch=3.1,pier=0.6,rise=3.3,sill=0.27,deep=0.95,blinds=0.12}

-- Masses and crowns that suit the age of each facade.
local classic,slab,modern = {"terraced","stepped","notched"},{"slab","twin","chamfered"},{"shaft","round","twin"}
local list = {
    {limestone,classic,{"lantern","pyramid","temple"}}, {bands,slab,{"plant","screen"}},
    {russet,classic,{"pyramid","tanks","temple"}}, {bronze,modern,{"louvres"}},
    {glazed,{"terraced","stepped","slab"},{"lantern","tanks","temple"}}, {blue,{"chamfered","round","shaft","twin"},{"louvres","wedge","plant"}},
    {buff,classic,{"temple","pyramid","tanks"}}, {frame,slab,{"plant","screen"}},
    {slate,classic,{"lantern","pyramid","temple"}}, {aluminium,modern,{"louvres","plant","wedge"}},
}

-- One style for each wall a design may have, so that every level of detail gets the same one.
local function finishes(style)
    local found = {}
    for i,wall in ipairs(style.walls) do
        found[i] = setmetatable({wall=wall,spandrel=style.spandrel or Tones.shade(wall,style.recess)},{__index=style})
    end
    return found
end

local entries,looks = {},{}
for _,entry in ipairs(list) do
    local style = entry[1]
    entries[style.name],looks[style] = entry,finishes(style)
    style.guests = setmetatable(style.guests or {},{__index=style})
    style.guests.light,style.guests.belt,style.guests.blinds = false,false,0
end

local function pick(choices,number)
    return choices[number%#choices+1]
end

-- The tallest house is the stepped limestone landmark. Narrow lots carry plain shafts. Few crowns are lit from below.
function Designs.of(b)
    local number = math.floor(b.seed*20/17)+math.floor(b.seed/101)
    if b.h>=170 then return {style=looks[limestone][1],mass="terraced",crown="lantern",flood=true} end
    local entry = entries[b.look] or pick(list,number)
    local mass = b.w<20 and (entry[1].order=="piers" and "notched" or "chamfered") or pick(entry[2],math.floor(number/10))
    local crown = pick(entry[3],math.floor(number/3))
    return {style=pick(looks[entry[1]],math.floor(number/7)),mass=mass,crown=crown,flood=b.h>110 and (crown=="lantern" or crown=="pyramid")}
end

-- The design of this name in the colours and measures of one hotel. Its windows belong to real rooms.
function Designs.dressed(name,more)
    return setmetatable(more,{__index=entries[name][1].guests})
end

-- The street-facing part below the first setback.
function Designs.podium(b)
    return 9+b.seed%10
end

return Designs
