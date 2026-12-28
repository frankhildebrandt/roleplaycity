local Materials = require("games.linden.scenery.materials")
local Surface = require("games.linden.island.streets.surface")
local Plan = require("games.linden.island.streets.plan")
local Iron = {}
local iron, slot = 0x444c48, 0x222e2b
local tree = {{0.53, iron}, {0.48, iron, slot}, {0.35, Materials.soil + 0x705038}}
local cover = {
    {0.43, Materials.concrete + 0xa39a8b}, {0.38, slot}, {0.36, 0x5e625c},
    {0.32, iron, slot}, {0.255, 0x666961}, {0.237, iron}, {0.074, 0x596058},
}

-- Join concentric rings on the local road grade. Radial openings alternate with iron ribs.
local function cast(m, x, z, rings)
    if m.detail == 2 then return end
    local h = Surface.lift(x, z) + 0.008
    local center = m:point(x, z, h)
    local count = m.detail == 0 and 24 or 12
    local previous
    for i = 0, count do
        local a = i * 2 * math.pi / count
        local dx, dz = math.cos(a), math.sin(a)
        local row = { [#rings + 1] = center }
        for j, ring in ipairs(rings) do
            row[j] = m:point(x + dx * ring[1], z + dz * ring[1], h)
        end
        if previous then
            for j, ring in ipairs(rings) do
                local tint = i % 2 == 0 and ring[3] or ring[2]
                m:face(previous[j], previous[j + 1], row[j + 1], row[j], tint)
            end
        end
        previous = row
    end
end

function Iron.grille(m, item)
    cast(m, item.x, item.z, tree)
end

function Iron.cover(m, r, t, offset)
    local x, z = Plan.point(r, t, offset)
    cast(m, x, z, cover)
end

return Iron
