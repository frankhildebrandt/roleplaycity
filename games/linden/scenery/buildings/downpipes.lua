local Frame = require("games.linden.scenery.buildings.coastline.frame")
-- Where the downpipes of a house stand in its own frame, as {x, z, way out of the wall}. The walls draw them and the
-- rain leaves them at the bottom, see scenery/runoff.
local Downpipes = {}

function Downpipes.terrace(w, d)
    return {{-(w/2 - 0.23), d/2 + 0.188, 1}, {w/2 - 0.23, d/2 + 0.188, 1}}
end

-- A neighbour covers the pipes on its side.
function Downpipes.coastline(b, w, d)
    local list = {}
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            if not Frame.joined(b, s) then list[#list + 1] = {s*(w/2 + 0.084), t*(d/2 + 0.024), t} end
        end
    end
    return list
end

local kinds = {
    terrace = function(_, w, d) return Downpipes.terrace(w, d) end,
    captain = Downpipes.coastline, frontage = Downpipes.coastline,
}

-- Visit every pipe with its place from the middle of the tile and the way out of the wall.
function Downpipes.visit(b, visit)
    if not kinds[b.kind] then return end
    for _, pipe in ipairs(kinds[b.kind](b, Frame.size(b))) do
        local x, z, u, v = pipe[1], pipe[2], 0, pipe[3]
        if b.yaw == 90 then
            x, z = Frame.place(x, z)
            u, v = Frame.place(u, v)
        end
        visit(b.x + b.facing * x, b.z + b.facing * z, b.facing * u, b.facing * v)
    end
end

return Downpipes
