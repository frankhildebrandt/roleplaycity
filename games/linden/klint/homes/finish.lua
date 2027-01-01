local M = require("games.linden.scenery.materials")
local Residence = require("games.linden.klint.homes.residence.finish")
local Finish = {}
local ceiling = M.plaster+0xe6e2d8

-- Every price level has several looks. The seed of the flat picks one, so neighbours differ.
local looks = {
    reich = {
        {floor=M.planks+0x7a5238,wall={M.plaster+0xe8e0d0,M.plaster+0x8d9a92,M.plaster+0xd9cbb4},trim=0xf2ecdf,tile=M.concrete+0xd9d5cc,splash=M.concrete+0xc8cdc9},
        {floor=M.planks+0x4b3529,wall={M.plaster+0xded8cc,M.plaster+0x5d6a6e,M.plaster+0xc7b299},trim=0xe6dfd0,tile=M.concrete+0x5a5f61,splash=M.concrete+0xd8d2c5},
        {floor=M.concrete+0xcfc7b8,wall={M.plaster+0xf0ebe0,M.plaster+0xb9a78c,M.plaster+0x9aa7a4},trim=0xb99b6b,tile=M.concrete+0xe3ddd0,splash=M.concrete+0x7d8b88},
    },
    gehoben = {
        {floor=M.planks+0x9c6f49,wall={M.plaster+0xe3d9c6,M.plaster+0xa8b5ac,M.plaster+0xd8c3a5},trim=0xeee6d6,tile=M.concrete+0xc9c8c0,splash=M.concrete+0xb7c6c4},
        {floor=M.planks+0x6b4a34,wall={M.plaster+0xddd5c9,M.plaster+0x7e8f9b,M.plaster+0xc9b39a},trim=0xe9e0d2,tile=M.concrete+0x8d9292,splash=M.concrete+0xdad6cc},
        {floor=M.planks+0xb08a62,wall={M.plaster+0xe9e4d8,M.plaster+0xb98f76,M.plaster+0xc4cbbd},trim=0xf3eddf,tile=M.concrete+0xd2c8b6,splash=M.concrete+0x9fb0a4},
    },
    mittel = {
        {floor=M.planks+0x96714c,wall={M.plaster+0xddd3bd,M.plaster+0xb9c3b0,M.plaster+0xcbb79b},trim=0xe5dcc8,tile=M.concrete+0xb9bab2,splash=M.concrete+0xc7d2cc},
        {floor=M.wear+0x7f7a6c,wall={M.plaster+0xd9d4c8,M.plaster+0xa9b6c0,M.plaster+0xd6c5b2},trim=0xe0d8c8,tile=M.concrete+0xa8aaa6,splash=M.concrete+0xd6cfbf},
        {floor=M.planks+0x7d5a3d,wall={M.plaster+0xe0d4b4,M.plaster+0xc79f80,M.plaster+0xb5bfa5},trim=0xe8dfca,tile=M.concrete+0xc4b9a5,splash=M.concrete+0xa9bfbd},
        {floor=M.wear+0x6b7074,wall={M.plaster+0xe2ddd2,M.plaster+0xbcaec0,M.plaster+0xcfd3c4},trim=0xe9e3d6,tile=M.concrete+0x9fa8a8,splash=M.concrete+0xd9d9d0},
    },
    arm = {
        {floor=M.wear+0x7c6e58,wall={M.plaster+0xcfc3a5,M.plaster+0xa7ac92,M.plaster+0xb99f82},trim=0xbfb296,tile=M.concrete+0x9d9a8c,splash=M.concrete+0xb7bdb0},
        {floor=M.planks+0x6f553d,wall={M.plaster+0xc9bfa8,M.plaster+0x93a2a0,M.plaster+0xc2a988},trim=0xb5aa92,tile=M.concrete+0x87897f,splash=M.concrete+0xc4bca4},
        {floor=M.wear+0x676256,wall={M.plaster+0xd3c8b2,M.plaster+0xb59f98,M.plaster+0xaeb39e},trim=0xc6bba2,tile=M.concrete+0x98a09c,splash=M.concrete+0xbdb9a8},
    },
    slum = {
        {floor=M.planks+0x5a4736,wall={M.wear+0xa89c80,M.wear+0x87907c,M.wear+0x9c836a},trim=0x877b65,tile=M.concrete+0x77766b,splash=M.wear+0x98a094},
        {floor=M.concrete+0x6f6b61,wall={M.wear+0xaca28d,M.wear+0x7f8b8d,M.wear+0xa18f74},trim=0x7d7461,tile=M.concrete+0x696a63,splash=M.wear+0xa39c86},
    },
}
-- Halls and stairs wear a dado of oil paint, wood or stone up to the height of the handrail.
local halls = {
    reich={floor=M.concrete+0xcfc6b4,wall=M.plaster+0xe2d8c4,trim=0xb4935f,dado={M.planks+0x6b4a35,M.concrete+0xa9a08f}},
    gehoben={floor=M.concrete+0xb9b2a2,wall=M.plaster+0xd9cfba,trim=0x6b5a45,dado={M.planks+0x85603f,M.plaster+0x5f7470,M.plaster+0x8a6250}},
    mittel={floor=M.concrete+0x9c988b,wall=M.plaster+0xd0c7ae,trim=0x5d6a60,dado={M.plaster+0x6f8577,M.plaster+0x8c5a48,M.plaster+0x55707f,M.plaster+0x9a8455}},
    arm={floor=M.concrete+0x7f7c71,wall=M.plaster+0xb5ad8f,trim=0x54645c,dado={M.wear+0x5c7466,M.wear+0x7a5445,M.wear+0x4f6473}},
    slum={floor=M.concrete+0x66635a,wall=M.wear+0x9c9680,trim=0x5a5c4d,dado={M.wear+0x546054,M.wear+0x665046}},
}
-- Guests of the airport hotel walk on pale stone past petrol panels with a slim bronze rail.
local hotel = {floor=0xcdc4b3,wall=0xe8dfcf,trim=M.lacquer+0x8c6a48,dado={M.plaster+0x1d4f56}}
local Service = {bins=true,cellar=true,laundry=true}
local wet = {bath=true,kitchen=true,laundry=true,spa=true}
local third = {living=1,hall=1,kitchen=1,bed=2,store=3}

-- The apartment houses of The Breakers have a finish of their own.
local function common(b,space)
    if b.site.facade=="layover" and not Service[space.kind] then return hotel end
    if not b.spec.suite or Service[space.kind] then return halls[b.category] end
    return space.kind=="lounge" and Residence.salon or Residence.hall
end

local function estate(b) return b.form and b.form.name=="estate" end

local function residential(b) return b.spec.suite or b.site.facade=="layover" or estate(b) end

function Finish.ceiling(b) return residential(b) and Residence.ceiling or ceiling end

-- Floor, wall, skirting and dado for one side of a wall. Wet rooms get tiles.
function Finish.of(b,space)
    local unit = space.unit
    if not unit then
        local hall = common(b,space)
        local painted = space.kind~="lift" and not Service[space.kind]
        return hall.floor,hall.wall,hall.trim,painted and hall.dado[b.number%#hall.dado+1]
    end
    local list = estate(b) and Residence.estate or residential(b) and Residence.looks or looks[unit.category]
    local look = list[unit.seed%#list+1]
    local tiled = wet[space.kind]
    return tiled and look.tile or look.floor,space.kind=="bath" and look.splash or look.wall[third[space.kind] or 2],look.trim
end

return Finish
