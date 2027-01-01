local rubber = 0x171d20
-- Where the lip starts on the rounded edge of the roof, as a share of the way up.
local Visor = {root = 0.72}

-- A small lip that carries the roof on over the tailgate and shades its window: how far it reaches and how far it
-- drops. It fades out around the corners.
function Visor.build(body)
    local reach, drop = unpack(body.shape.visor)
    local hull, rows = body.hull, {}
    local list = body.near and {3.45,3.6,3.8,4,4.2,4.5,4.8,5} or {3.5,4,5}
    for i, v in ipairs(list) do
        local _, nx, nz = hull:head(v)
        local share = math.min(1, math.max(0, (v-3.4)/0.6))
        local root, under = hull:brow(v, Visor.root), hull:house(v, 0.965)
        local function out(p, way, y) return {p[1] + nx*way, y, p[3] + nz*way} end
        local edge, way = hull:head(v), reach*share
        rows[i] = {out(root, 0, root[2]+0.001), out(edge, way, edge[2]+0.02-drop*share),
                   out(edge, way-0.003, edge[2]+0.004-drop*share), body.near and out(under, 0.001, under[2]) or nil}
    end
    body:grid(rows, function(_, k) return k == 1 and body.top or rubber end)
end

return Visor
