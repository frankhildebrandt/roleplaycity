-- Finds the part of the picture that a mirror covers.
local View = {}
local max, min, sqrt = math.max, math.min, math.sqrt

-- The camera as three directions with the extent of the picture at one metre.
function View.lens(camera, fov, aspect)
    local eye, at = camera.eye, camera.target
    local fx, fy, fz = at.x - eye.x, at.y - eye.y, at.z - eye.z
    local length = sqrt(fx*fx + fy*fy + fz*fz)
    fx, fy, fz = fx / length, fy / length, fz / length
    local level = sqrt(fx*fx + fz*fz)
    local rx, rz = -fz / level, fx / level
    local high = math.tan(math.rad(fov) / 2)
    local right, up = {rx, 0, rz}, {-rz * fy, level, rx * fy}
    if camera.roll and camera.roll ~= 0 then
        local c, s = math.cos(camera.roll), math.sin(camera.roll)
        for i = 1, 3 do
            right[i], up[i] = c*right[i] - s*up[i], c*up[i] + s*right[i]
        end
    end
    return {eye = eye, right = right, up = up, ahead = {fx, fy, fz},
            wide = high * aspect, high = high}
end

-- A direction of the camera as a function of the place on the wall.
local function along(panel, lens, direction)
    local eye, a, b, c = lens.eye, unpack(direction)
    return {a * panel.ux + c * panel.uz, b,
            a * (panel.nx * panel.plane - eye.x) - b * eye.y + c * (panel.nz * panel.plane - eye.z)}
end

local function at(line, u, v) return line[1] * u + line[2] * v + line[3] end

-- Cut away what lies beyond one side of the picture.
local function clip(polygon, axis, ahead, limit)
    local result, last = {}, polygon[#polygon]
    local before = last and at(axis, last[1], last[2]) + limit * at(ahead, last[1], last[2])
    for _, point in ipairs(polygon) do
        local now = at(axis, point[1], point[2]) + limit * at(ahead, point[1], point[2])
        if (now < 0) ~= (before < 0) then
            local t = before / (before - now)
            result[#result + 1] = {last[1] + t * (point[1] - last[1]), last[2] + t * (point[2] - last[2])}
        end
        if now >= 0 then result[#result + 1] = point end
        last, before = point, now
    end
    return result
end

local function negated(line) return {-line[1], -line[2], -line[3]} end

-- The visible corners on the wall and their bounds in the picture, or nothing.
function View.opening(panel, lens)
    local right, up, ahead = along(panel, lens, lens.right), along(panel, lens, lens.up), along(panel, lens, lens.ahead)
    local corners = {{panel.left, panel.bottom}, {panel.right, panel.bottom},
                     {panel.right, panel.top}, {panel.left, panel.top}}
    corners = clip(corners, right, ahead, lens.wide)
    corners = clip(corners, negated(right), ahead, lens.wide)
    corners = clip(corners, up, ahead, lens.high)
    corners = clip(corners, negated(up), ahead, lens.high)
    if #corners < 3 then return end
    local result = {corners = corners, left = 1, right = -1, bottom = 1, top = -1}
    for _, corner in ipairs(corners) do
        local depth = at(ahead, corner[1], corner[2])
        local x = at(right, corner[1], corner[2]) / (depth * lens.wide)
        local y = at(up, corner[1], corner[2]) / (depth * lens.high)
        result.left, result.right = min(result.left, x), max(result.right, x)
        result.bottom, result.top = min(result.bottom, y), max(result.top, y)
    end
    return result
end

return View
