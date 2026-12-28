local Custom = require("games.linden.vehicles.custom")
local abs = math.abs
local finish = 0x168593

-- Counterclockwise triangles are disjoint if one edge separates them on the door plane.
local function separated(a, b)
    for i = 1, 3 do
        local p, q = a[i], a[i%3+1]
        local dx, dy = q[1]-p[1], q[2]-p[2]
        local outside = true
        for j = 1, 3 do
            if dx*(b[j][2]-p[2]) - dy*(b[j][1]-p[1]) > 1e-10 then outside = false end
        end
        if outside then return true end
    end
end

local function inspect(spec, level, wrap, service)
    local mesh = {doors = 0, roof = 0, decal = 0}
    local right = {}
    local shape = level == 0 and service == 1 and {}
    local function roof(x, y, z)
        assert(spec.roofY and abs(x) <= math.min(1.16, spec.halfWidth*1.25)/2+1e-8)
        assert(y <= spec.roofY+0.20 and y > spec.roofY-0.03 and abs(z) < spec.halfLength)
    end
    function mesh:box(x,y,z,w,h,d)
        roof(x-w/2,y-h/2,z-d/2)
        roof(x+w/2,y+h/2,z+d/2)
        self.roof = self.roof+12
    end
    local function door(y, z)
        assert(abs(y-spec.stripeY) <= 0.060001 and abs(z-spec.stripeZ) <= spec.stripeLength/2+1e-8)
        return {-z,y}
    end
    function mesh:triangle(x,y,z, bx,by,bz, cx,cy,cz, colour)
        if y > spec.stripeY+0.061 then
            roof(x,y,z)
            roof(bx,by,bz)
            roof(cx,cy,cz)
            self.roof = self.roof+1
            return
        end
        assert(x == bx and x == cx and abs(abs(x)-spec.stripeX-0.0045) <= 0.000501)
        assert(x*((by-y)*(cz-z)-(cy-y)*(bz-z)) > 1e-10, "Inward or empty door triangle")
        self.doors = self.doors+1
        self.painted = self.painted or colour == finish
        local t = {door(y,z), door(by,bz), door(cy,cz), ink = colour, depth = x}
        if x < 0 then return end
        for _, u in ipairs(right) do
            if u.depth == x and u.ink ~= colour then
                assert(separated(t,u) or separated(u,t), "Overlapping colours on " .. Custom.wraps[wrap])
            end
        end
        right[#right+1] = t
        if shape then shape[#shape+1] = table.concat({y,z,by,bz,cy,cz}, ",") end
    end
    function spec.decal(g, detail, colour)
        assert(g == mesh and detail == level and colour == finish)
        g.decal = g.decal+1
    end
    Custom.finish(mesh, spec, level, wrap, service, finish)
    if wrap > 1 and (service == 1 or level == 0) then assert(mesh.painted, Custom.wraps[wrap]) end
    assert(mesh.decal == (wrap == 1 and 0 or 1))
    assert(mesh.doors == #right*2 and (mesh.doors == 0) == (service == 1 and wrap == 1))
    assert((mesh.roof > 0) == (service > 1 and spec.roofY ~= nil))
    local budget = {[0] = 980, 80, 16}
    assert(mesh.roof+mesh.doors <= budget[level], "Excessive decoration")
    if shape then return table.concat(shape, " ") end
end

local function combinations(spec)
    local seen = {}
    for wrap = 1, #Custom.wraps do
        for job = 1, #Custom.services do
            for level = 0, 2 do
                local shape = inspect(spec, level, wrap, job)
                if shape then
                    assert(not seen[shape], Custom.wraps[wrap])
                    seen[shape] = true
                end
            end
        end
    end
end

combinations({stripeX = 0.896, stripeY = 0.485, stripeZ = -0.064, stripeLength = 1.176})
combinations({stripeX = 0.725, stripeY = 0.61, stripeZ = 0.025, stripeLength = 1.264,
              roofY = 1.5, roofZ = 0.41, halfWidth = 0.772, halfLength = 1.765})
combinations({stripeX = 1.12, stripeY = 1.36, stripeZ = 1.08, stripeLength = 4.28,
              roofY = 2.65, roofZ = -2.835, halfWidth = 1.34, halfLength = 3.58})

local spec = {roofY = 1.5, roofZ = 0.41, halfWidth = 0.772}
local light = {count = 0}
function light:box(x,y,z,w,h,d,colour)
    assert(abs(x)+w/2 <= spec.halfWidth*0.625 and y+h/2 < spec.roofY+0.20)
    assert(z == spec.roofZ and x*self.side > 0 and math.floor(colour/0x1000000) == 1)
    self.count = self.count+1
end
for phase = 1, 2 do
    light.side = phase == 1 and -1 or 1
    Custom.beacons(light, spec, phase)
    assert(light.count == 2*phase)
end
Custom.beacons(light, spec, 0)
Custom.beacons(light, {}, 1)
assert(light.count == 4)
