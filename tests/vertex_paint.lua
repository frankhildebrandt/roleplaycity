local Kit = require("games.linden.scenery.traces.kit")
local Wrappers = require("games.linden.scenery.traces.models.wrappers")
local C = require("games.linden.scenery.traces.palette")
local Probe = require("tests.traces_probe")

local g = Geometry.new()
local function triangle(paint)
    g:triangle(0,0,0, 0,0,1, 1,0,0, paint)
end

triangle(0x123456)
local paint = g:vertexColors(0x26112233, 0x26445566, 0x26778899)
triangle(paint)
triangle(paint)
assert(g:triangles() == 3 and g:vertexCount() == 9)

-- Reject incomplete palettes, mixed materials and invalid packed colours before writing any vertices.
for _, bad in ipairs({
    {1,2}, {1,2,3,4}, {0x26000001,2,3}, {1,0x26000002,3}, {1,2,0x26000003},
    {-1,2,3}, {1,2.5,3}, {1,2,0x100000000}, {1,2,0/0}, {1,2,"3"},
}) do
    assert(not pcall(g.vertexColors, g, unpack(bad)))
end
assert(not pcall(triangle, g))
assert(g:triangles() == 3 and g:vertexCount() == 9)

-- Send the whole fan through the native binding and compare its footprint with a single-colour mesh.
local function stain(draw, centre, rim, faces)
    local site = {x = 5, y = 2, z = 9, yaw = 0.43}
    local probe, before = Probe.new(), g:triangles()
    local fan
    function probe:vertexColors(a, b, c)
        assert(not fan and a == centre and b == rim and c == rim)
        fan = g:vertexColors(a, b, c)
        return fan
    end
    function probe:triangle(x,y,z, u,v,w, a,b,c, color)
        if color == fan then
            g:triangle(x,y,z, u,v,w, a,b,c, color)
            color = centre
        end
        Probe.triangle(self, x,y,z, u,v,w, a,b,c, color)
    end
    draw(Kit.new(probe, {x = 0, z = 0}, site))
    assert(g:triangles() - before == faces)
    assert(probe:same(Probe.model(draw, site)))
end

stain(Wrappers.pommeskorb, C.red, C.cream, 6)
stain(Wrappers.pizzaschachtel, 0xb6976c, C.paper, 8)
