local Ends = require("games.linden.vehicles.coachwork.ends")
local Outline = require("games.linden.vehicles.coachwork.outline")
local black, glass = 0x1a2023, 0x93a9ae

-- A tall housing that closes towards the front, with one pane above another.
local function housing(body, m)
    local x, y, z = unpack(m)
    local rows, face, back = {}, {}, {}
    local steps = body.near and {{0.11,0.55}, {0.1,0.78}, {0.07,0.95}, {0.03,1}, {0,1}, {0.003,0.9}} or {{0.09,0.9}, {0,1}}
    for k, step in ipairs(steps) do
        local w, h = m.width/2*step[2], m.height/2*(0.3 + 0.7*step[2])
        for i, p in ipairs(Outline.round(Ends.box(x-w, y-h, x+w, y+h), 0, body:steps(0.45*w, 0), body:steps(3, 1), {1,1,1,1})) do
            rows[i] = rows[i] or {}
            rows[i][k] = {p[1], p[2], z-step[1]}
            if k == 1 then face[i] = rows[i][1] elseif k == #steps then back[i] = rows[i][k] end
        end
    end
    local shell = m.painted and body.paint or black
    body:grid(rows, shell, true)
    body:fill(face, shell)
    body:fill(back, black, true)
    if not body.near then return end
    local low, high = y - 0.44*m.height, y + 0.44*m.height
    local split = low + 0.3*(high-low)
    for _, pane in ipairs({{low, split-0.008}, {split+0.008, high}}) do
        local a, b = {}, x-0.41*m.width
        for i, p in ipairs(Outline.round(Ends.box(b, pane[1], x+0.41*m.width, pane[2]), 0, 0.02, 2, {1,1,1,1})) do a[i] = {p[1], p[2], z+0.002} end
        body:fill(a, glass, true)
    end
end

-- Arms lead from the pillar of the windscreen to the housing.
return function(body)
    local m, hull = body.shape.mirror, body.hull
    housing(body, m)
    local sides = body:steps(8, 4)
    for _, rise in ipairs(m.arms) do
        local y = m[2] + rise
        local foot = hull:wall(hull:shoulder(-1, y) - 0.02, y)
        local root = {foot[1]-0.02, y, hull:shoulder(-1, y) - 0.005}
        for side = -1, 1, 2 do
            body.g:tube(side*root[1],root[2],root[3], side*(m[1]-0.3*m.width),y,m[3]-0.05, 0.02,0.016,sides,black)
        end
    end
end
