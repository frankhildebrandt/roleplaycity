-- Slim blades in the accent colour that stand out from the side, like the one below the channel of a sports car. Each
-- runs through places {Z, height, width} and ends before the joint of a door, so both halves move with their panel.
-- From afar its face is enough.
local function strip(body, path, out)
    local hull, rows = body.hull, {}
    for i, p in ipairs(path) do
        local a, b = path[math.max(1, i-1)], path[math.min(#path, i+1)]
        local z, y = b[1]-a[1], b[2]-a[2]
        local half = p[3] / 2 / math.sqrt(z*z + y*y)
        local function at(side, depth) return hull:at("wall", p[1] - side*half*y, p[2] + side*half*z, depth) end
        rows[i] = body.near and {at(-1, 0.006), at(-1, -out), at(1, -out), at(1, 0.006)} or {at(-1, -out), at(1, -out)}
    end
    body:grid(rows, body.accent)
    if body.near then body:quad(rows[1][4], rows[1][3], rows[1][2], rows[1][1], body.accent) end
end

return function(body)
    for _, path in ipairs(body.shape.blades) do strip(body, path, path.out or 0.014) end
end
