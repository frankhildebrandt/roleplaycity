local Materials = require("games.linden.scenery.materials")
local patina = require("games.linden.scenery.buildings.patina")
local walls = require("games.linden.scenery.buildings.render")
local grid = require("games.linden.scenery.buildings.block.grid")
local floor = math.floor

local clay, slate = Materials.roof + 0x9f5441, Materials.roof + 0x425665
local clinker = Materials.palette(Materials.brick, {0xa85c46, 0x8f5a49, 0xb07a58})
local tiles = Materials.palette(Materials.brick, {0x47716e, 0xb98a45, 0xd3c6a4, 0x54708a})
local doors = {0x7a3b2c, 0x2f5148, 0x3b4f63, 0x8a6a45}
local panes = Materials.palette(Materials.glass, {0x587787, 0x446174, 0x668894, 0x496471})

-- Plastered houses stand on clinker in two cases out of three. Brick reaches the ground without a change.
local function ground(wall, pick)
    if wall % 0x1000000 == walls[3] % 0x1000000 or pick == 0 then return wall end
    return clinker[pick + (wall % 2)]
end

-- Everything that tells one block from its neighbour follows from its seed, for all levels of detail.
return function(b)
    local seed = b.seed
    local flat = seed % 3 == 0
    local eave = b.h - (flat and 1.6 or 3.2)
    local floors = floor((eave - 3.8) / 3 + 0.5)
    local wall, roof = patina(b, walls[seed % #walls + 1], seed % 4 == 1 and clay or slate)
    return {
        w = b.w * grid.width, d = b.d * grid.depth, eave = eave, flat = flat, alongX = seed % 3 == 2,
        floors = floors, step = (eave - 3.8) / floors, column = b.w * grid.width * grid.column,
        wall = wall, roof = roof, base = ground(wall, floor(seed / 7) % 3),
        tile = tiles[floor(seed / 5) % #tiles + 1], door = doors[floor(seed / 3) % #doors + 1],
        glow = Materials.lit + 0x6d7f80, motif = floor(seed / 11) % 3 + 1, posts = seed % 4 < 2, hedged = seed % 8 < 4,
        pane = function(level, x) return panes[(level + seed + x) % #panes + 1] end,
    }
end
