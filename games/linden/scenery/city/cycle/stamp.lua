local Stamp = {}
Stamp.__index = Stamp
local roles = setmetatable({}, {__index = function(_, role) return role end})

-- Model a part once in its own frame. Its triangles remember the role of their color instead of the color.
function Stamp.new(model)
    local stamp = setmetatable({points = {}, runs = {}, count = 0}, Stamp)
    model(stamp, roles)
    return stamp
end

function Stamp:tri(x, y, z, u, v, w, a, b, d, role)
    local p, n, runs = self.points, self.count, self.runs
    p[n+1], p[n+2], p[n+3], p[n+4], p[n+5], p[n+6], p[n+7], p[n+8], p[n+9] = x, y, z, u, v, w, a, b, d
    if not runs[#runs] or runs[#runs].role ~= role then runs[#runs+1] = {role = role, first = n+1} end
    self.count, runs[#runs].last = n+9, n+9
end

-- Place a copy in the frame of the site and dye it. This costs a fraction of shaping every round section again.
function Stamp:draw(k, look)
    local g, p, c, s = k.g, self.points, k.c, k.s
    local ox, oy, oz = k.x, k.y, k.z
    for _, run in ipairs(self.runs) do
        local color = look[run.role]
        for i = run.first, run.last, 9 do
            local x, z, u, w, a, d = p[i], p[i+2], p[i+3], p[i+5], p[i+6], p[i+8]
            g:triangle(ox+x*c+z*s, oy+p[i+1], oz+z*c-x*s, ox+u*c+w*s, oy+p[i+4], oz+w*c-u*s,
                       ox+a*c+d*s, oy+p[i+7], oz+d*c-a*s, color)
        end
    end
end

return Stamp
