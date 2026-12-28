local cos, sin, tau = math.cos, math.sin, 2*math.pi
local Face = {}
Face.__index = Face

function Face.new(g, radius)
    return setmetatable({g = g, radius = radius}, Face)
end

function Face.point(x, r, a)
    return {x, r*cos(a), r*sin(a)}
end

-- Design in tyre radii. Reflect the winding too, so both faces catch the light.
function Face:triangle(a, b, c, colour)
    local r, g = self.radius, self.g
    g:triangle(r*a[1],r*a[2],r*a[3], r*b[1],r*b[2],r*b[3], r*c[1],r*c[2],r*c[3], colour)
    g:triangle(-r*a[1],r*a[2],r*a[3], -r*c[1],r*c[2],r*c[3], -r*b[1],r*b[2],r*b[3], colour)
end

function Face:quad(a, b, c, d, colour)
    self:triangle(a, b, c, colour)
    self:triangle(a, c, d, colour)
end

-- Revolve a section from the tread towards the axle. Rows give depth, radius and finish.
function Face:turn(steps, section)
    local last
    for i = 0, steps do
        local a = i%steps*tau/steps
        local y, z, row = cos(a), sin(a), {}
        for j, p in ipairs(section) do
            row[j] = {p[1], p[2]*y, p[2]*z}
            if last and j > 1 then
                self:triangle(last[j-1], row[j-1], row[j], p[3])
                if p[2] > 0 then self:triangle(last[j-1], row[j], last[j], p[3]) end
            end
        end
        last = row
    end
end

-- Flat hex heads sit on a constant-depth seat.
function Face:bolts(count, x, r, size, colour)
    for i = 1, count do
        local a = (i-0.5)*tau/count
        local y, z, corners = r*cos(a), r*sin(a), {}
        for j = 1, 6 do
            local b = a + j*tau/6
            corners[j] = {x, y+size*cos(b), z+size*sin(b)}
        end
        self:quad(corners[1], corners[2], corners[3], corners[4], colour)
        self:quad(corners[1], corners[4], corners[5], corners[6], colour)
    end
end

-- A spoke section gives radius, angular half-width, sweep and optional dish depth.
local function edge(a, section)
    local r, w = section[1], section[2]
    local angle, x = a + (section[3] or 0), section[4] or 0.26
    local left, right = angle-w, angle+w
    return {
        left = Face.point(x, r, left), right = Face.point(x, r, right),
        backLeft = Face.point(x-0.055, r, left), backRight = Face.point(x-0.055, r, right),
        crest = Face.point(x+0.014, r, angle),
    }
end

function Face:spoke(a, root, tip, colour, cut)
    local hub, lip = edge(a, root), edge(a, tip)
    self:quad(hub.backLeft, lip.backLeft, lip.left, hub.left, 0x424e56)
    self:quad(hub.right, lip.right, lip.backRight, hub.backRight, 0x36434a)
    if cut then
        self:quad(hub.left, lip.left, lip.crest, hub.crest, colour)
        self:quad(hub.crest, lip.crest, lip.right, hub.right, cut)
    else
        self:quad(hub.left, lip.left, lip.right, hub.right, colour)
    end
end

return Face
