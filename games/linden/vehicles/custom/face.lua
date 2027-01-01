local cos, sin, tau = math.cos, math.sin, 2*math.pi
local Face = {}
Face.__index = Face

-- Local +X is the axle and points out of the car. The wheel on the left is the one from the right, turned round.
function Face.new(g, radius, side, x, y, z)
    return setmetatable({g = g, radius = radius, side = side or 1, x = x or 0, y = y or 0, z = z or 0}, Face)
end

function Face.point(x, r, a)
    return {x, r*cos(a), r*sin(a)}
end

-- A point beside the ray at angle "a", so a spoke keeps its width in length and not in degrees.
function Face.beside(x, r, a, offset)
    return {x, r*cos(a) - offset*sin(a), r*sin(a) + offset*cos(a)}
end

-- All shapes are designed in tyre radii.
function Face:triangle(a, b, c, colour)
    local r, s, x, y, z = self.radius, self.radius*self.side, self.x, self.y, self.z
    self.g:triangle(x+s*a[1],y+r*a[2],z+s*a[3], x+s*b[1],y+r*b[2],z+s*b[3], x+s*c[1],y+r*c[2],z+s*c[3], colour)
end

function Face:quad(a, b, c, d, colour)
    self:triangle(a, b, c, colour)
    self:triangle(a, c, d, colour)
end

-- Revolve a section that runs from the inner side over the tread to the axle. Rows give depth, radius and the colour
-- of the strip that ends there. Without an arc it goes all the way round.
function Face:turn(steps, section, from, to)
    from, to = from or 0, to or tau
    local last
    for i = 0, steps do
        local a, row = from + (to-from)*i/steps, {}
        for j, p in ipairs(section) do
            row[j] = Face.point(p[1], p[2], a)
            if last and j > 1 and p[3] then
                if section[j-1][2] > 0 then self:triangle(last[j-1], row[j-1], row[j], p[3]) end
                if p[2] > 0 then self:triangle(last[j-1], row[j], last[j], p[3]) end
            end
        end
        last = row
    end
end

-- Hexagonal heads of wheel nuts with a flat top.
function Face:nuts(count, x, height, r, size, colour)
    for i = 1, count do
        local middle, base, top = Face.point(x, r, (i-0.5)*tau/count), {}, {}
        for j = 1, 7 do
            local b = j*tau/6
            base[j] = {x, middle[2]+size*cos(b), middle[3]+size*sin(b)}
            top[j] = {x+height, middle[2]+0.86*size*cos(b), middle[3]+0.86*size*sin(b)}
        end
        for j = 1, 6 do self:quad(base[j], base[j+1], top[j+1], top[j], colour) end
        self:quad(top[1], top[2], top[3], top[4], colour)
        self:quad(top[1], top[4], top[5], top[6], colour)
    end
end

return Face
