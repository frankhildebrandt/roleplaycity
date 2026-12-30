local Draw = require("games.linden.character.motifs.draw")

-- Trimmings along the open front. The first coordinate counts from the edge outwards.
local Edges = {}

function Edges.studs()
    local list = {}
    for i = 0, 7 do list[i + 1] = Draw.dot(17, -112 + 32 * i, 6, "cloth", 16) end
    return list
end

function Edges.braid()
    local points = {}
    for i = 0, 20 do points[i + 1] = {i % 2 == 0 and 11 or 24, -116 + 11.6 * i} end
    return {Draw.stripe(points, 5, "cloth", 10)}
end

function Edges.ribbon()
    return {
        Draw.stripe({{18, -118}, {18, 118}}, 15, "cloth", 7), Draw.stripe({{12.5, -118}, {12.5, 118}}, 1.6, "seam", 10),
        Draw.stripe({{23.5, -118}, {23.5, 118}}, 1.6, "seam", 10),
    }
end

return Edges
