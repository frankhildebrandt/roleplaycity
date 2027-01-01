local Materials = require("games.linden.scenery.materials")
local cream, sun, sea = 0xefe2c4, 0xe3b04b, 0x3f6f80
local Motifs = {}

-- A cutter under sail above two waves.
Motifs[1] = function(face)
    face(-0.46, -0.3, 0.46, -0.3, 0.3, -0.48, cream)
    face(-0.46, -0.3, 0.3, -0.48, -0.3, -0.48, cream)
    face(-0.04, -0.22, -0.04, 0.55, -0.44, -0.22, cream)
    face(0.04, -0.22, 0.42, -0.22, 0.04, 0.42, sun)
    face(-0.6, -0.55, 0, -0.55, -0.3, -0.64, sea)
    face(0, -0.55, 0.6, -0.55, 0.3, -0.64, sea)
end

-- The sun with eight rays.
Motifs[2] = function(face)
    for i = 0, 7 do
        local a = i * math.pi / 4
        local c, s, t, u = math.cos(a), math.sin(a), math.cos(a + math.pi / 4), math.sin(a + math.pi / 4)
        face(0, 0, 0.27 * c, 0.27 * s, 0.27 * t, 0.27 * u, sun)
        face(0.34 * c + 0.07 * s, 0.34 * s - 0.07 * c, 0.58 * c, 0.58 * s, 0.34 * c - 0.07 * s, 0.34 * s + 0.07 * c, cream)
    end
end

-- A lime tree, after the name of the island.
Motifs[3] = function(face)
    face(-0.05, -0.56, 0.05, -0.56, 0.05, 0.1, cream)
    face(-0.05, -0.56, 0.05, 0.1, -0.05, 0.1, cream)
    for i, leaf in ipairs({{0, 0.4}, {-0.3, 0.18}, {0.3, 0.18}, {-0.2, -0.16}, {0.2, -0.16}}) do
        local x, y = leaf[1], leaf[2]
        face(x - 0.15, y + 0.04, x, y - 0.18, x, y + 0.16, i % 2 == 0 and sun or cream)
        face(x, y - 0.18, x + 0.15, y + 0.04, x, y + 0.16, i % 2 == 0 and sun or cream)
    end
end

-- Glazed tiles above the door, as housing companies liked them after the war.
return function(k, p, place)
    local z = p.d / 2 + 0.03
    k:box(0, place.y, z, place.size, place.size, 0.08, p.tile)
    if k.detail > 0 then return end
    Motifs[p.motif](function(x, y, u, v, a, b, color)
        k:tri(x, place.y + y, z + 0.055, u, place.y + v, z + 0.055, a, place.y + b, z + 0.055, color)
    end)
end
