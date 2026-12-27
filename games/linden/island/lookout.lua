local buildings = require("games.linden.island.buildings")
local Lookout = {lane = 1.46, half = 1.8}
local steps, endZ, overhang = 16, 3, 0.003
local sites = {}
for _, site in ipairs(buildings) do
    if site.kind == "lookout" then sites[#sites + 1] = site end
end

function Lookout.locate(x, z)
    for _, site in ipairs(sites) do
        local dx, dz = x - site.x, z - site.z
        if math.abs(dx) < site.w / 2 and math.abs(dz) < site.d / 2 then
            return site, dx * site.facing, dz * site.facing
        end
    end
end

-- Each return staircase spans two flights and ends on the entrance side.
function Lookout.pitch(site)
    return site.h * 0.73 / 2
end

-- Leave headroom under the diagonal braces on all four approaches.
local function frame(site, deck, box)
    local x, z = site.w * 0.4, site.d * 0.4
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            box("foot", s*x, -0.3, t*z, 0.86, 2.4, 0.86)
            box("leg", s*x, (deck-0.2)/2, t*z, 0.43, deck-0.2, 0.43)
        end
        for i = 0, 1 do
            local bottom, top = math.max(2.5, i*deck/2), (i+1)*deck/2 - 0.2
            local y, climb = (bottom + top)/2, (1 - 2*i) * (top - bottom)
            box("brace", 0, y, s*z, 2*x, 0.32, 0.32, climb)
            box("brace", s*x, y, 0, 0.32, 0.32, 2*z, -climb)
        end
    end
end

-- Leave a small overhang so a vertical ray cannot slip between treads at large world coordinates.
function Lookout.parts(site, box, distant)
    local lane, half = Lookout.lane, Lookout.half
    local rise, run = Lookout.pitch(site) / 2, 2 * half
    local deck, roof = rise * 4, site.h * 0.92
    local w, d = site.w * 0.485, site.d * 0.485
    local x, z = site.w * 0.445, site.d * 0.445
    local function rail(u, y, v, width, depth, climb)
        box("rail", u, y + 0.53, v, width, 1.06, depth, climb)
    end
    local function slab(kind, u, y, v, width, depth)
        box(kind, u, y - 0.13, v, width, 0.26, depth)
    end

    frame(site, deck, box)
    for s = -1, 1, 2 do
        for i = -1, 1 do box("post", i*x, (deck+roof)/2, s*z, 0.2, roof-deck, 0.2) end
        box("post", s*x, (deck+roof)/2, 0, 0.2, roof-deck, 0.2)
        rail(s*x, deck, 0, 0.1, 2*z)
        rail(0, deck, s*z, 2*x, 0.1)
        slab("floor", 0, deck, s*(d+half)/2, 2*w, d-half)
    end
    box("roof", 0, roof, 0, site.w, 0.21, site.d)
    slab("floor", w/2, deck, 0, w, run)
    slab("floor", -(w+lane)/2, deck, 0, w-lane, run)
    rail(-lane/2, deck, half, lane, 0.1)
    for _, u in ipairs({-lane, 0}) do rail(u, deck, 0, 0.1, run) end

    for i = 0, 3 do
        local s, y = i % 2 == 0 and 1 or -1, i * rise
        if distant then
            box("ramp", s*lane/2, y + rise/2 - 0.13, 0, lane, 0.2, run, s*rise)
        else
            for j = 1, steps do
                local t = (j - 0.5) / steps
                slab("tread", s*lane/2, y + t*rise, s*run*(t-0.5), lane, run/steps + 2*overhang)
            end
        end
        rail(0, y + rise/2, 0, 0.1, run, s*rise)
        rail(s*lane, y + rise/2, 0, 0.1, run, s*rise)
        if i < 3 then
            local v = s * (half + endZ) / 2
            slab("floor", 0, y + rise, v, 2*lane, endZ-half)
            box("beam", 0, y + rise - 0.39, s*endZ, site.w * 0.8, 0.26, 0.32)
            rail(0, y + rise, s*endZ, 2*lane, 0.1)
            for side = -1, 1, 2 do rail(side*lane, y + rise, v, 0.1, endZ-half) end
        end
    end
end

-- A player's leading edge reaches the next tread before its centre reaches that height.
local function solids(site)
    local result = {}
    Lookout.parts(site, function(kind, x, y, z, w, h, d, climb)
        local step = (kind == "tread" or kind == "floor") and 0.42
        local count = climb and math.ceil(math.max(w, d)) or 1
        local dx, dz = w > d and w or 0, d > w and d or 0
        local height = h + math.abs(climb or 0) / count
        for i = 1, count do
            local t = (i - 0.5) / count - 0.5
            result[#result + 1] = {
                x = site.x + site.facing*(x + t*dx), z = site.z + site.facing*(z + t*dz),
                y = site.y + y + t*(climb or 0) - height/2,
                w = dx > 0 and w/count or w, h = height, d = dz > 0 and d/count or d,
                volume = true, step = step,
            }
        end
    end)
    return result
end

local function touches(cell, box)
    return math.abs(cell.x - box.x) <= 24 + box.w/2 and math.abs(cell.z - box.z) <= 24 + box.d/2
end

-- The deck straddles a cell boundary. Both storey grids must see the same rails.
function Lookout.populate(cell)
    for _, site in ipairs(sites) do
        if touches(cell, site) then
            site.volumes = site.volumes or solids(site)
            for _, box in ipairs(site.volumes) do
                if touches(cell, box) then cell.solids[#cell.solids + 1] = box end
            end
        end
    end
end

return Lookout
