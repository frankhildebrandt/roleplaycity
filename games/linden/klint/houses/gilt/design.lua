-- The apartment houses of Gilt Terrace, after those of the 1910s to 1930s beside Central Park. Each one combines a
-- limestone base with a quiet shaft of brick or stone, its own rhythm of windows and its own ornament.
local M = require("games.linden.scenery.materials")
local Design = {}
local stone,brick = M.concrete,M.exterior(M.brick)
local lime,pearl,honey,grey = stone+0xe2d8c2,stone+0xd6d2c6,stone+0xd8c6a2,stone+0xbdb8ab

-- A pattern names the groups of windows from the middle of a wall outwards: P a pair, S a single one, T a wide one
-- between two slim ones. Lower is the number of storeys that belong to the base. Fill colours the panels between the
-- storeys of the groups named in accent, corner the stones at the edges of the house. Hood crowns the first storey
-- above the base. Frame and piers serve the homes, which keep the windows of their rooms.
local list = {
    {wall=lime,base=honey,trim=lime,pitch=4.9,pattern="PSP",lower=2,hood="flat",balconies="stone",joint=0.62},
    {wall=brick+0x965e49,base=lime,trim=lime,pitch=4.8,pattern="TPS",lower=1,corner=lime,accent="T",fill=lime,hood="gable",
        balconies="iron",joint=0.55,lintel=true},
    {wall=pearl,base=pearl,trim=pearl,pitch=4.5,pattern="SSP",lower=2,corner=stone+0xc4bfb2,accent="S",fill=stone+0xc4bfb2,hood="gable",
        balconies="stone",joint=0.5},
    {wall=brick+0xc2a079,base=honey,trim=honey,pitch=4.7,pattern="TP",lower=1,accent="TP",fill=brick+0x8d6547,balconies="iron",joint=0.7},
    {wall=brick+0x744a3d,base=grey,trim=lime,pitch=4.9,pattern="PPS",lower=2,corner=grey,hood="flat",balconies="iron",joint=0.62,lintel=true},
    {wall=stone+0xe6e0d0,base=grey,trim=pearl,pitch=5,pattern="TSP",lower=1,accent="T",fill=stone+0x6f8077,balconies="iron",joint=0.7},
    {wall=brick+0xb7825c,base=lime,trim=lime,pitch=4.5,pattern="PSS",lower=2,hood="flat",balconies="stone",joint=0.55,lintel=true},
}
for _,p in ipairs(list) do p.frame,p.piers = p.corner or p.trim,99 end

function Design.of(b)
    return list[math.floor(b.seed/22)%#list+1]
end

-- The side and rear walls also show this ground floor beside a shop. Clubs and venues bring their own.
function Design.clad(b)
    return b.style=="luxury" and not b.club
end

function Design.whole(b)
    return Design.clad(b) and not (b.store or b.shop)
end

-- Real rooms lie behind the windows of a home, so those stay where they are.
function Design.dresses(b)
    return b.style=="luxury" and not b.pictures and not b.cuts
end

return Design
