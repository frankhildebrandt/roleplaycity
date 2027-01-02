local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local Outline = require("games.linden.vehicles.coachwork.outline")
local patch = require("games.linden.vehicles.coachwork.patch")
-- Windows bonded to the wall behind a black edge. Fields and holes name their left, lower, right and upper edge as the
-- way around the plan and the height.
local Window = {gloss = 0x3d0d1216, rubber = 0x14191c, lining = 0x8d9796}

-- The depth of the glass and that of the lining behind it.
local pane, inside = 0.006, 0.05

local function box(f)
    return {{f[1],f[2]}, {f[3],f[2]}, {f[3],f[4]}, {f[1],f[4]}}
end

function Window.grid(body, field, columns, lines, depth, color, back)
    body:grid(patch(box(field), columns, lines, function(u, y) return body.hull:at("wall", u, y, depth) end), color, back)
end

-- "pieces" counts the parts of each edge, "blend" the steps between the field and its hole. A window with a "sign" lies
-- at the nose (-1) or the tail (1). It counts X instead of the way, and its other half continues it from the middle.
function Window.build(body, field, hole, look)
    local pieces, steps, sign = look.pieces or body.near and {2,4,2,4} or {1,1,1,1}, body:steps(4, 1), look.sign
    local function loop(f, margin, radius, depth)
        local margins = {margin, margin, margin, sign and 0 or margin}
        return body.sink(Outline.round(box(f), margins, body:steps(radius, 0), steps, pieces, sign), depth)
    end
    local function rim(margin, depth) return loop(hole, margin, math.max(0.001, look.round - margin), depth) end
    local function ring(list, color)
        if sign then Ends.ring(body, sign, list, color) else body:ring("wall", list, color) end
    end
    local outer = loop(field, 0, 0, 0)
    local loops = body.blend(outer, rim(0, 0), look.blend or 1)
    table.insert(loops, 1, outer)
    loops[#loops+1] = rim(0, 0)
    for i, l in ipairs(loops) do loops[i] = body.sink(l, 0) end
    ring(loops, look.color or Window.gloss)
    local edge = rim(0, 0)
    if body.near then
        edge = rim(0.011, pane)
        ring({rim(0, 0), rim(0.004, 0.002), edge}, Window.rubber)
    end
    ring({body.sink(edge, pane), body.sink(outer, inside)}, look.lining or Window.lining)
    local columns, lines = unpack(look.glass or {1, 2})
    columns, lines = body:steps(columns, math.ceil(columns/3)), body:steps(lines, 1)
    if not sign then return Window.grid(body, hole, columns, lines, pane, Glass.clear) end
    local function place(x, y) return body.hull:at("wall", body.hull:across(sign, x), y, pane) end
    body:grid(patch(box(hole), columns, lines, place), Glass.clear, sign > 0)
end

return Window
