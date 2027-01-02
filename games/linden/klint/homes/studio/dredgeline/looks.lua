local M = require("games.linden.scenery.materials")
-- Dredgeline keeps its concrete bare and paints over it in coral, seafoam and ink. A look gives floor, wall, skirting,
-- dado and ceiling.
local grey,raw,black = M.concrete+0x8f9290,M.concrete+0xa9aaa5,0x22272b

local function look(floor,wall,trim,dado,ceiling) return {floor=floor,wall=wall,trim=trim,dado=dado,ceiling=ceiling} end

local Looks = {
    hall=look(M.concrete+0x74797a,raw,black,nil,0x555b5e),
    plain=look(grey,0xb9bcb8,0x3a4144,nil,0x9da19e),
    vacant=look(grey,0xe2e3df,0xbfc2bd,nil,0xe3e4e0),
    studio=look(M.concrete+0x7d8282,raw,black,nil,0x4a5054),
    lounge=look(M.planks+0xa98e6c,raw,black,nil,0x3a4044),
    wash=look(M.concrete+0x43494c,0xdfe3df,black,nil,0xcfd3cf),
    lock=look(M.wool+0x2b3236,0x22282c,black,nil,0x1d2225),
    live=look(M.planks+0x8b7357,M.plaster+0x5c6a70,black,M.concrete+0x7e8385,0x24292d),
    control=look(M.wool+0x3a4449,M.plaster+0x2f3b42,black,nil,0x20262a),
    booth=look(M.wool+0x8c3b2e,0x31393e,black,nil,0x22282c),
    stone=look(M.concrete+0x6f7475,M.brick+0x8d9290,black,nil,0x2b3135),
    cell=look(M.wool+0x49545a,0x56636a,black,nil,0x2b3135),
    master=look(M.wool+0x2c4a49,0x24383a,black,nil,0x1d2629),
    video=look(M.concrete+0x63686a,0x2a2f33,black,nil,0x191d20),
    stage=look(M.planks+0x5f5145,M.plaster+0x343d43,black,nil,0x1f2427),
    office=look(M.planks+0xa98e6c,0xdcdfda,black,nil,0x8f9592),
    well=look(M.concrete+0x7d8282,M.concrete+0xa7aaa6,0xe06a4e,nil,0xb4b7b2),
    landing=look(M.concrete+0x7d8282,M.plaster+0xc9ccc6,black,M.lacquer+0x35494d,0xdfe1dc),
}

Looks.sash = M.lacquer+0x262c30

-- The muralist, the metal sculptor, the sneaker maker and the dancer of the four ateliers.
local function atelier(scene,floor,wall,night)
    return {scene=scene,day=look(floor,wall,0xd9dbd5,nil,0xe7e8e3),night=look(M.planks+0xa98e6c,night,0xd9dbd5,nil,0xe7e8e3)}
end
Looks.ateliers = {
    atelier("muralist",M.concrete+0x9a9d99,0xe4e5df,0x6f9a93),
    atelier("welder",M.concrete+0x777c7c,M.brick+0xa3a6a0,0x59656b),
    atelier("sneakers",M.planks+0xb39a76,0xd8dbd5,0xd08a70),
    atelier("dancer",M.planks+0xb89a70,0xe7ddd0,0x7b6f92),
}
Looks.loft = {
    day=look(M.concrete+0xa2a5a0,M.concrete+0xc0c2bc,black,nil,0xdddfd9),
    night=look(M.planks+0x94785a,0x41565a,black,nil,0xd6d9d3),
}

return Looks
