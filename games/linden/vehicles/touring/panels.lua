local Panels = {}
Panels.__index = Panels

function Panels.new(g, spec, level, paint, accent)
    return setmetatable({
        g = g, spec = spec, near = level == 0,
        paint = paint or spec.paint, accent = accent or spec.accent,
    }, Panels)
end

function Panels:waist(z)
    local s = self.spec
    return s.sill+(s.waist-s.sill)*(z-s.cowl)/(s.screen-s.cowl)
end

-- Share the contour between the shoulder skin and each stamped door joint.
function Panels:shoulder(x, z, y, height, offset)
    local edge = {x,y,z-0.019*offset}
    local top = {x-0.08,height,z-0.074*offset}
    if not self.near then return {edge,top} end
    if self.spec.estate then
        return {edge, {x+0.009,y+0.018,z-0.023*offset}, {x-0.018,height-0.034,z-0.044*offset}, top}
    end
    return {edge, {x+0.002,y+0.012,z-0.022*offset}, {x-0.004,height-0.042,z-0.034*offset},
        {x-0.015,height-0.021,z-0.045*offset}, {x-0.039,height-0.007,z-0.059*offset}, top}
end

-- Draw the right panel and reverse the winding of its reflection across the centreline.
function Panels:triangle(a, b, c, color)
    self.g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    self.g:triangle(-a[1],a[2],a[3], -c[1],c[2],c[3], -b[1],b[2],b[3], color)
end

function Panels:quad(a, b, c, d, color)
    self:triangle(a, b, c, color)
    self:triangle(a, c, d, color)
end

-- Profiles run up the flank and inwards over the roof, stations from nose to tail.
function Panels:join(a, b, color)
    for i = 1, #a - 1 do
        self:quad(a[i], a[i+1], b[i+1], b[i], color)
    end
end

-- Vertical cuts run from the centre out, with an optional setback around a bumper corner.
function Panels:band(z, color, cuts, border)
    local front = z < 0
    local function face(a, b, c, d, tint)
        if front then self:quad(a,b,c,d,tint) else self:quad(d,c,b,a,tint) end
    end
    local function back(a)
        return {a[1],a[2],a[3]+(front and 0.074 or -0.074)}
    end
    local low, high
    for _, cut in ipairs(cuts) do
        local d = z+(front and 1 or -1)*(cut[4] or 0)
        local a, b = {cut[1],cut[2],d}, {cut[1],cut[3],d}
        if low then
            face(low,high,b,a,color)
            if border then
                face(high,back(high),back(b),b,border)
                if self.near then face(low,a,back(a),back(low),border) end
            end
        elseif border and cut[1] > 0 then
            face(b,a,back(a),back(b),border)
        end
        low, high = a, b
    end
    if border then face(low,high,back(high),back(low),border) end
end

-- Continue the last flat cut around a quarter ellipse into the wing.
function Panels:wrap(z, color, cuts, border)
    local finish = table.remove(cuts)
    local start = cuts[#cuts]
    local count = self.near and (self.spec.estate and 3 or 6) or 2
    for i = 1, count do
        local a = i*math.pi/(2*count)
        local t = 1-math.cos(a)
        cuts[#cuts+1] = {
            start[1]+(finish[1]-start[1])*math.sin(a),
            start[2]+(finish[2]-start[2])*t, start[3]+(finish[3]-start[3])*t, finish[4]*t,
        }
    end
    self:band(z,color,cuts,border)
end

return Panels
