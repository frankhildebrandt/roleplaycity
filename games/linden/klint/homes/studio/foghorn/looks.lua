local M = require("games.linden.scenery.materials")
-- Foghorn lives in honey-coloured oak, ochre, oxblood and copper. A look gives floor, wall, skirting, dado and ceiling.
local oak,walnut = M.planks+0x9a6a3e,M.planks+0x5d3c26
local brick = M.brick+0x85604c

local function look(floor,wall,trim,dado,ceiling) return {floor=floor,wall=wall,trim=trim,dado=dado,ceiling=ceiling} end

local Looks = {
    hall=look(M.concrete+0xbfae90,M.plaster+0xe0cfae,0x7a4a2c,M.planks+0x64402a,0xe9dcc0),
    plain=look(M.concrete+0x8d8678,0xcfc4ac,0x4a4238,nil,0xd8d0bf),
    vacant=look(M.concrete+0xa39a89,0xe4ddcd,0xc8bda6,nil,0xe6e0d3),
    studio=look(oak,M.plaster+0xd9b078,0x5d3a24,M.planks+0x6a4429,0xe6d5b6),
    wash=look(M.concrete+0x6f6a60,0xe2d3b4,0x5d3a24,nil,0xe6dcc6),
    lock=look(M.wool+0x5a2a24,0x3a2c25,0x2a201b,nil,0x2e2621),
    live=look(oak,M.plaster+0xb9794a,0x4c2f1e,M.planks+0x7a4d2e,0x3b2c22),
    control=look(walnut,M.plaster+0x8e4a35,0x3f281a,M.planks+0x6a4429,0x352820),
    booth=look(M.wool+0x7c3328,0x5b3a2a,0x33231a,nil,0x392b23),
    edit=look(M.wool+0x54604c,M.plaster+0xc39a62,0x4c2f1e,nil,0x4a3a2c),
    master=look(walnut,0x40504b,0x2b201a,nil,0x322a24),
    rehearsal=look(oak,brick,0x4c2f1e,nil,0x41342a),
    writers=look(oak,M.plaster+0xa8b09a,0x5d3a24,nil,0xe6dcc6),
    well=look(M.concrete+0x8c877b,0xd6ccb4,0x6b432a,0x8a5a3c,0xd8d0bf),
    landing=look(M.concrete+0xb5a589,M.plaster+0xddcbaa,0x6b432a,M.planks+0x64402a,0xe9dcc0),
}

Looks.sash = M.lacquer+0x4a3424

-- The painter, the photographer, the potter and the tailor of the four ateliers, from west to east and upwards.
local function atelier(scene,floor,wall,night)
    return {scene=scene,day=look(floor,wall,0xe6dccb,nil,0xece6da),night=look(oak,night,0xe6dccb,nil,0xece6da)}
end
Looks.ateliers = {
    atelier("painter",M.planks+0xb58d63,0xe9e3d6,0x8fa39c),
    atelier("photographer",M.concrete+0x9b958b,0xdcd8cf,0x6d7a80),
    atelier("potter",M.concrete+0xb0a594,M.brick+0xb59a86,0xc9a98a),
    atelier("tailor",M.planks+0x8a5f3e,0xd9cdb6,0x9c6a5c),
}
Looks.loft = {
    day=look(walnut,brick,0x3b2519,nil,0xdccdb0),
    night=look(walnut,M.plaster+0xcdb795,0x3b2519,nil,0xe6dcc6),
}

return Looks
