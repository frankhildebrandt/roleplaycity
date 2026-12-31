if not ... then package.path = "./?/init.lua;" .. package.path end

local Probe = require("tests.traces_probe")
local Kit = require("games.linden.scenery.traces.kit")
local catalog = require("games.linden.scenery.traces.catalog")
local origin = {x=0,y=0,z=0,yaw=0}

-- A paint gradient must keep one material and the same footprint on older clients.
local function model(name)
    local draw = catalog["spur_"..name].draw
    local mesh = Probe.new()
    mesh.flag = false
    function mesh:vertexColors(a,b,c)
        local tag = math.floor(a/0x1000000)
        assert(tag == math.floor(b/0x1000000) and tag == math.floor(c/0x1000000),name)
        self.shaded = self.shaded or a ~= b or b ~= c
        return a
    end
    draw(Kit.new(mesh,origin,origin))
    assert(mesh:signature() == Probe.model(draw):signature(),name)
    return mesh
end

-- Sample the triangular skin from the front (XY) or above (XZ), ignoring the rope through it.
local function surface(mesh, x, y, above)
    local j, depth = above and 4 or 3, above and 3 or 4
    local hit
    for _, p in ipairs(mesh.parts) do
        if p[1] == "triangle" then
            local u,v,a,b = p[5]-p[2],p[j+3]-p[j],p[8]-p[2],p[j+6]-p[j]
            local area = u*b-v*a
            if math.abs(area) > 1e-10 then
                local s = ((x-p[2])*b-(y-p[j])*a)/area
                local t = ((y-p[j])*u-(x-p[2])*v)/area
                if s >= -1e-8 and t >= -1e-8 and s+t <= 1+1e-8 then
                    local d = p[depth]*(1-s-t)+p[depth+3]*s+p[depth+6]*t
                    hit = math.max(hit or d,d)
                end
            end
        end
    end
    return hit
end

local function eye(mesh, x, y, radius, above)
    assert(not surface(mesh,x,y,above), "Blocked eye")
    for i = 1, 8 do
        local a = i*math.pi/4
        assert(surface(mesh,x+radius*math.cos(a),y+radius*math.sin(a),above), "Broken rim")
    end
end

local anchor = model("anker")
eye(anchor,0,-0.347,0.063,true)
local buoy, fender = model("spierboje"), model("fender")
eye(buoy,0.068,0.364,0.032)
eye(fender,-0.302,0.114,0.033)
eye(fender,0.272,0.114,0.033)
for side = -1, 1, 2 do
    local grounded = false
    for _, p in ipairs(anchor.parts) do
        local b = p.bounds
        if math.min(side*b.left,side*b.right) > 0.17 and b.bottom == 0 and b.top > 0.012 then grounded = true end
    end
    assert(grounded and surface(anchor,side*0.253,0.09,true) > 0.045, "Flat or floating fluke")
end

local bag = model("segelsack")
local opening = surface(bag,0.023,0,true)
assert(opening and opening < bag.top-0.05, "Flat sailbag lid")
local rust = model("rostnaht")
assert(rust.right-rust.left < 0.14, "Wide rust bloom")
for _, p in ipairs(rust.parts) do
    assert((p[5]-p[2])*(p[9]-p[3]) > (p[6]-p[3])*(p[8]-p[2]), "Inward rust face")
    if p.bounds.bottom < 0.5 then assert(p.bounds.right-p.bounds.left < 0.04, "Wide rust tail") end
end
assert(buoy.shaded and fender.shaded and bag.shaded and rust.shaded, "Missing colour variation")
