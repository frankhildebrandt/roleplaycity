local Straps = require("games.linden.character.accessories.mask_straps")
local Panel = {}
Panel.__index = Panel

-- Insert a cubic midpoint without displacing any measured point of the face.
local function refine(line)
    local result = {line[1]}
    for i = 2, #line do
        local a, b = line[i-1], line[i]
        local l, r = line[i-2] or a, line[i+1] or b
        local mid = {}
        for k = 1, 3 do mid[k] = (9*(a[k]+b[k]) - l[k] - r[k])/16 end
        result[2*i-2], result[2*i-1] = mid, b
    end
    return result
end

local function refineGrid(rows)
    for i, row in ipairs(rows) do rows[i] = refine(row) end
    local grid = {}
    for j = 1, #rows[1] do
        local column = {}
        for i, row in ipairs(rows) do column[i] = row[j] end
        for i, point in ipairs(refine(column)) do
            grid[i] = grid[i] or {}
            grid[i][j] = point
        end
    end
    return grid
end

function Panel.new(mesh, rows, shape, far)
    if not far then rows = refineGrid(rows) end
    return setmetatable({mesh = mesh, rows = rows, shape = shape, far = far}, Panel)
end

-- u runs from the left cheek (-1) to the right (+1), v from the bridge (0) to the chin (1).
-- Sample the same diagonal used by Mesh:strip so fittings follow even a folded panel.
function Panel:at(u, v, lift)
    local rows = self.rows
    local x, y = (u+1)*0.5*(#rows[1]-1), v*(#rows-1)
    local i, j = math.min(math.floor(y)+1, #rows-1), math.min(math.floor(x)+1, #rows[1]-1)
    local a, b, c = rows[i][j], rows[i][j+1], rows[i+1][j]
    x, y = x-j+1, y-i+1
    if x+y > 1 then
        a, b, c = rows[i+1][j+1], c, b
        x, y = 1-x, 1-y
    end
    local p = {}
    for k = 1, 3 do p[k] = a[k] + (b[k]-a[k])*x + (c[k]-a[k])*y end
    if lift then
        p[1], p[3] = p[1] + lift*u*0.85, p[3] - lift*(1-0.42*u*u)
    end
    return p
end

-- The two edges can run diagonally or bend around an inset.
function Panel:band(left, right, color, edges, lift)
    local steps = math.ceil((right-left)*(self.far and 6 or 12))
    local spans, depth = {}, 1
    for i = 0, steps do
        local u = left + (right-left)*i/steps
        local a, b = edges(u)
        depth = math.max(depth, math.ceil((b-a)*(#self.rows-1)))
        spans[i+1] = {u, a, b-a}
    end
    local last
    for i = 0, depth do
        local row = {}
        for j, s in ipairs(spans) do row[j] = self:at(s[1], s[2]+s[3]*i/depth, lift or 1.2) end
        if last then self.mesh:strip(row, last, color) end
        last = row
    end
end

function Panel:pin(u, v, radius, height, color, tip)
    self.mesh:tube(self:at(u, v, -0.5), self:at(u, v, height), radius, color, tip, 10)
end

-- Two shallow, tapering streaks on a rubbed edge. Never carry them into the distance mesh.
function Panel:scuff(u, v, length, color)
    if self.far then return end
    self.mesh:tube(self:at(u, v, 1.1), self:at(u+length, v-0.045, 1.1), 0.9, color, 0.25, 4)
    self.mesh:tube(self:at(u, v+0.026, 1.1), self:at(u+length*0.61, v, 1.1), 0.48, color, 0.15, 4)
end

-- Retain the bridge anchor and turn the top edge back towards the skin on every cut.
function Panel:sew(cloth, binding, tailor)
    local rows = self.rows
    local inside
    for i, row in ipairs(rows) do
        local v = (i-1)/(#rows-1)
        local lining = {}
        for j, p in ipairs(row) do
            local u = 2*(j-1)/(#row-1)-1
            local y, z = p[2], p[3]
            p[1], p[2], p[3] = tailor(p[1], p[2], p[3], u, v)
            local bridge = math.max(0, 1-3*math.abs(u))*(1-v)^4
            p[2] = p[2] + (y-p[2])*bridge*0.8 - 3*bridge
            p[3] = p[3] + (z-p[3])*bridge*0.8
            local hem = math.max(0, 1-7*v)*(1-u*u)
            lining[j] = {p[1]-(1.8+8*hem)*u, p[2]+v*1.1-3*hem, p[3]+2+hem*18}
        end
        if inside then
            self.mesh:strip(row, rows[i-1], cloth)
            if not self.far then self.mesh:strip(inside, lining, binding) end
        end
        if i == 1 then self.mesh:strip(row, lining, binding) end
        if i == #rows then self.mesh:strip(lining, row, binding) end
        inside = lining
    end
    if self.far then return end
    self:band(-1, 1, binding, function() return 0, 0.036 end)
    self:band(-1, 1, binding, function() return 0.966, 1 end)
    for _, j in ipairs({1, #rows[1]}) do
        local side = {}
        for i, row in ipairs(rows) do side[i] = row[j] end
        Straps.bind(self.mesh, side, 1.7, binding)
    end
end

function Panel:loops(color)
    if self.far then return end
    local shape = self.shape
    local w = 76+8*shape.round+(shape.female and -2 or 0)
    local z = shape.female and -51 or -59
    local ear = shape.ear
    for sign = -1, 1, 2 do
        local function at(x, y, d) return {sign*(x+w), y, z+d} end
        Straps.bind(self.mesh, {
            self:at(sign, 0), at(0, -13, -14), at(0, 2, -6), at(-1, 5+3*ear, 2),
            at(-3, 5+3*ear, 10), at(-4, 1, 17), at(-6, -9, 20+3*ear),
            at(-7, -34, 20+3*ear), at(-7, -44, 16+3*ear),
            at(-6, -52-4*ear, 6), at(-5, -55-5*ear, -3), self:at(sign, 1),
        }, 1.5, color)
    end
end

function Panel:wrap(cloth, edge, gaiter)
    Straps.cowl(self, cloth, edge, gaiter)
end

return Panel
