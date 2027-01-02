local Outline = require("games.linden.vehicles.coachwork.outline")
local Ends = require("games.linden.vehicles.coachwork.ends")
local black, glass = 0x3d12171b, 0x3dc3d2d8
-- Mirrors hang from arms at the upper corners of the windscreen.
local function shell(body, x, y, z, turn)
    local rows, count = {}, body:steps(3, 1)
    local c, s = math.cos(turn), math.sin(turn)
    local function loop(margin, depth, field)
        local result = {}
        for i, p in ipairs(Outline.round(Ends.box(unpack(field)), margin, math.max(0.004, 0.05-margin), count, {1,1,1,1})) do
            result[i] = {x + c*p[1] + s*depth, y + p[2], z - s*p[1] + c*depth}
        end
        return result
    end
    local whole = {-0.088,-0.2,0.088,0.2}
    for k, step in ipairs(body.near and {{0.05,-0.07}, {0.016,-0.055}, {0,-0.01}, {0,0.035}, {0.012,0.04}} or {{0.03,-0.06}, {0,0.035}}) do
        for i, p in ipairs(loop(step[1], step[2], whole)) do
            rows[i] = rows[i] or {}
            rows[i][k] = p
        end
    end
    body:grid(rows, black, true)
    local back, front = {}, {}
    for i, row in ipairs(rows) do back[i], front[i] = row[1], row[#row] end
    body:fill(back, black)
    body:fill(front, black, true)
    for _, field in ipairs(body.near and {{-0.074,-0.06,0.074,0.186}, {-0.074,-0.186,0.074,-0.074}} or {}) do
        body:fill(loop(0, 0.0415, field), glass, true)
    end
end

return function(body)
    local x, y, z = 1.262, 1.98, -4.1
    local path = {{1.0,2.53,-3.98}, {1.13,2.5,-4.1}, {1.25,2.38,-4.13}, {1.262,2.14,-4.11}}
    for side = -1, 1, 2 do
        for i = 2, #path do
            local a, b = path[i-1], path[i]
            body.g:tube(side*a[1],a[2],a[3], side*b[1],b[2],b[3], 0.034,i == #path and 0.026 or 0.032,body:steps(9, 4),black)
        end
    end
    shell(body, x, y, z, -0.22)
end
