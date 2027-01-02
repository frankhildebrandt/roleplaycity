-- Draws the right half of a car and its reflection. Places are {x, y, z}.
local Sheet = {}
Sheet.__index = Sheet

function Sheet.new(g)
    return setmetatable({g = g}, Sheet)
end

local function same(a, b)
    return (a[1]-b[1])^2 + (a[2]-b[2])^2 + (a[3]-b[3])^2 < 1e-12
end

-- Three places on one line, or two at one place, show no surface.
local function thin(a, b, c)
    if same(a, b) or same(b, c) or same(c, a) then return true end
    local ux, uy, uz = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local vx, vy, vz = c[1]-a[1], c[2]-a[2], c[3]-a[3]
    return (uy*vz-uz*vy)^2 + (uz*vx-ux*vz)^2 + (ux*vy-uy*vx)^2 < 2e-16
end

-- One colour, or one for each corner where the colours run into each other.
local function blend(a, b, c)
    return a == b and b == c and a or {a, b, c}
end

-- A place may have a "tint" of its own. "only" limits a part to the right side.
function Sheet:triangle(a, b, c, color, only)
    if thin(a, b, c) then return end
    local u, v, w = a.tint or color, b.tint or color, c.tint or color
    self.g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], blend(u, v, w))
    if only then return end
    self.g:triangle(-a[1],a[2],a[3], -c[1],c[2],c[3], -b[1],b[2],b[3], blend(u, w, v))
end

function Sheet:quad(a, b, c, d, color, only)
    self:triangle(a, b, c, color, only)
    self:triangle(a, c, d, color, only)
end

-- The same with the diagonal that lies further out, so a field on a bulge gets a ridge and no fold.
function Sheet:bulge(a, b, c, d, color, only)
    local ux, uy, uz = c[1]-a[1], c[2]-a[2], c[3]-a[3]
    local vx, vy, vz = d[1]-b[1], d[2]-b[2], d[3]-b[3]
    local x, y, z = a[1]+c[1]-b[1]-d[1], a[2]+c[2]-b[2]-d[2], a[3]+c[3]-b[3]-d[3]
    if x*(uy*vz-uz*vy) + y*(uz*vx-ux*vz) + z*(ux*vy-uy*vx) < 0 then a, b, c, d = b, c, d, a end
    self:quad(a, b, c, d, color, only)
end

-- Skin over rows of places. Rows follow each other from the nose to the tail or along a loop, the places within a row
-- lead upwards or inwards. A function may choose the colour of each field, nothing leaves it open. "back" shows the
-- skin from the other side, "convex" rows belong to a bulge.
function Sheet:grid(rows, color, back, only)
    local quad = rows.convex and self.bulge or self.quad
    for i = 1, #rows-1 do
        local a, b = rows[i], rows[i+1]
        for k = 1, #a-1 do
            local tint = type(color) == "function" and color(i, k) or type(color) ~= "function" and color
            if tint and back then quad(self, a[k], b[k], b[k+1], a[k+1], tint, only)
            elseif tint then quad(self, a[k], a[k+1], b[k+1], b[k], tint, only) end
        end
    end
end

local function corners(loop)
    local result = {}
    for i = 1, #loop-1 do
        if not same(loop[i], loop[i+1]) then result[#result+1] = loop[i] end
    end
    return result
end

-- Close the inner end of a grid with a fan around its middle. Four corners need no middle.
function Sheet:fill(loop, color, back, only)
    local plain = corners(loop)
    if #plain == 4 then
        local a, b, c, d = unpack(plain)
        if not back then b, d = d, b end
        return self:quad(a, b, c, d, color, only)
    end
    local x, y, z = 0, 0, 0
    for _, p in ipairs(loop) do x, y, z = x+p[1], y+p[2], z+p[3] end
    local middle = {x/#loop, y/#loop, z/#loop}
    for i = 1, #loop-1 do
        if back then self:triangle(loop[i], loop[i+1], middle, color, only)
        else self:triangle(loop[i+1], loop[i], middle, color, only) end
    end
end

return Sheet
