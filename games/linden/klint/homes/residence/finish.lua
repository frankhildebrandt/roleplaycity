local M = require("games.linden.scenery.materials")
local Finish = {ceiling=0xeeeae0}
local brass = M.lacquer+0xb8965c

-- Smooth painted walls, wood under foot and pale stone where it gets wet. Neighbouring storeys differ in tone.
Finish.looks = {
    {floor=M.planks+0x7a5238,wall={0xe9e1d2,0x7f8f88,0xd8cab2},trim=0xf2ecdf,tile=0xd6d0c4,splash=0xc3cbc6},
    {floor=M.planks+0x4b3529,wall={0xe2dbce,0x4f5f66,0xc9b69b},trim=0xe6dfd0,tile=0x8c8880,splash=0xd8d2c5},
    {floor=M.planks+0x9a7450,wall={0xefe9dd,0xa9886c,0x9aa7a4},trim=0xf2ecdf,tile=0xe0d9cb,splash=0x74857f},
}
-- The estate at the southern shore is light throughout: oiled oak, limestone and warm white.
Finish.estate = {{floor=M.planks+0xa9825c,wall={0xf1ece2,0xb9a78f,0xdfd6c6},trim=0xf4efe4,tile=M.concrete+0xcabfac,splash=0xd8d0c2}}
-- Lobby, landings and salons wear walnut panels below a brass rail.
Finish.hall = {floor=0xcfc6b4,wall=0xe6dcc8,trim=brass,dado={M.planks+0x5c3d2a}}
Finish.salon = {floor=M.planks+0x5c3d2a,wall=0x4d5d5a,trim=brass,dado={M.planks+0x4b3224}}

return Finish
