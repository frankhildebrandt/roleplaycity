package.path = "./?.lua;./?/init.lua;" .. package.path
local Custom = require("games.linden.vehicles.custom")
local abs, sqrt = math.abs, math.sqrt
local paletteEntry = 0x365d99
local budget = {[0] = 1600, 100, 48}
local maxima = {[0] = 0, 0, 0}
local geometry = {}

local function catalogue(names, first, minimum)
    assert(#names >= minimum and names[1] == first)
    local seen = {}
    for _, name in ipairs(names) do
        assert(#name > 0 and not seen[name], name)
        seen[name] = true
    end
end

catalogue(Custom.rims, "Serienrad", 20)
catalogue(Custom.wraps, "Ohne", 16)
assert(table.concat(Custom.services, "/") == "Privat/Polizei/Taxi/Gewerbe")

-- Match mirrored triangles by position, colour and opposite winding, independent of submission order.
local function inspect(radius, level, index)
    local mesh = {count = 0, width = 0, radius = 0}
    local balance, shape = {}, {}
    local function point(x, y, z)
        mesh.width = math.max(mesh.width, abs(x))
        mesh.radius = math.max(mesh.radius, sqrt(y*y+z*z))
        return ("%.8f %.8f %.8f "):format(abs(x), y, z)
    end
    function mesh:triangle(x, y, z, bx, by, bz, cx, cy, cz, colour)
        local a, b, c = point(x,y,z), point(bx,by,bz), point(cx,cy,cz)
        local dx, dy, dz = bx-x, by-y, bz-z
        local u, v, w = cx-x, cy-y, cz-z
        assert((dy*w-dz*v)^2+(dz*u-dx*w)^2+(dx*v-dy*u)^2 > 1e-18, "Empty wheel triangle")
        local sign = x+bx+cx > 0 and 1 or -1
        if sign < 0 then b, c = c, b end
        local key = a .. b .. c
        if sign > 0 and level == 0 then shape[#shape+1] = key end
        key = key .. colour
        balance[key] = (balance[key] or 0) + sign
        self.count = self.count+1
        self.painted = self.painted or colour == paletteEntry
    end
    function mesh:tube(x, y, z, bx, by, bz, r, tip, n)
        assert(level > 0 and x == -bx and y == 0 and z == 0 and by == 0 and bz == 0)
        assert(r == tip and n%4 == 0)
        point(x, r, 0)
        self.count = self.count+4*n
    end
    Custom.wheel(mesh, radius, level, index, paletteEntry)
    for _, difference in pairs(balance) do assert(difference == 0, "Asymmetric rim") end
    assert(abs(mesh.width-0.33*radius) < 1e-8 and abs(mesh.radius-radius) < 1e-8)
    assert(mesh.count > 0 and mesh.count <= budget[level], Custom.rims[index])
    maxima[level] = math.max(maxima[level], mesh.count)
    if level == 0 then
        local key = table.concat(shape)
        assert(mesh.painted and not geometry[key], Custom.rims[index])
        geometry[key] = true
    end
    return mesh.count
end

for i = 1, #Custom.rims do
    local near, middle, far = inspect(0.325,0,i), inspect(0.435,1,i), inspect(0.32,2,i)
    assert(middle*5 < near and far < middle)
end
print(("Wheel triangles per LOD at most %d / %d / %d"):format(maxima[0], maxima[1], maxima[2]))
require("tests.custom_wheels_markings")
