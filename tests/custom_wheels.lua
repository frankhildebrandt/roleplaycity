package.path = "./?.lua;./?/init.lua;" .. package.path
local Custom = require("games.linden.vehicles.custom")
local models = require("games.linden.vehicles.catalog")
local abs, max, sqrt = math.abs, math.max, math.sqrt
local paletteEntry = 0x365d99
local budget = {[0] = 4000, 90, 36}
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

-- Record a mesh with its extent and the colours of its faces.
local function record()
    local mesh = {faces = {}, width = 0, radius = 0, colours = {}}
    function mesh:triangle(x, y, z, bx, by, bz, cx, cy, cz, colour)
        local dx, dy, dz = bx-x, by-y, bz-z
        local u, v, w = cx-x, cy-y, cz-z
        assert((dy*w-dz*v)^2+(dz*u-dx*w)^2+(dx*v-dy*u)^2 > 1e-18, "Empty wheel triangle")
        local face = {x, y, z, bx, by, bz, cx, cy, cz}
        for i = 1, 9, 3 do
            self.width = max(self.width, abs(face[i]))
            self.radius = max(self.radius, sqrt(face[i+1]^2+face[i+2]^2))
        end
        self.faces[#self.faces+1] = face
        self.colours[colour % 0x1000000] = true
    end
    return mesh
end

-- A wheel keeps to the room of its radius, wears the chosen colour and has an outline of its own.
local function inspect(rim, radius, level, name)
    local mesh = record()
    Custom.wheel(mesh, rim, radius, level, paletteEntry)
    assert(mesh.width <= 0.33*radius + 1e-8 and abs(mesh.radius-radius) < 1e-8, name)
    assert(#mesh.faces > 0 and #mesh.faces <= budget[level], name .. " " .. #mesh.faces)
    maxima[level] = max(maxima[level], #mesh.faces)
    if level > 0 then return #mesh.faces end
    local shape = {}
    for i, face in ipairs(mesh.faces) do shape[i] = ("%.5f %.5f %.5f"):format(face[1], face[2], face[3]) end
    local key = table.concat(shape)
    assert(mesh.colours[paletteEntry] and not geometry[key], name)
    geometry[key] = true
    return #mesh.faces
end

-- The still caliper stays behind the arms and inside the rim, whatever the wheel does.
local function brakes(rim, radius, name)
    if rim.solid then return end
    local caliper, inner = record(), math.huge
    Custom.caliper(caliper, radius, rim.bore, rim.caliper)
    assert(caliper.radius < (rim.bore-0.03)*radius and #caliper.faces < 150, name)
    local arms = setmetatable({turn = function() end, nuts = function() end, tip = rim.bore+0.004,
                               paint = 0, bright = 0}, {__index = require("games.linden.vehicles.custom.face")})
    function arms:triangle(...)
        for i = 1, 3 do
            local p = select(i, ...)
            if sqrt(p[2]^2+p[3]^2) > 0.3 then inner = math.min(inner, p[1]) end
        end
    end
    for i = 1, rim.count do rim.draw(arms, 2*math.pi*i/rim.count, i, rim.count) end
    assert(caliper.width < inner*radius, ("%s touches its caliper: %.3f %.3f"):format(name, caliper.width/radius, inner))
end

local function wheel(rim, radius, name)
    local near, middle, far = inspect(rim,radius,0,name), inspect(rim,radius,1,name), inspect(rim,radius,2,name)
    assert(middle*5 < near and far < middle, name)
    brakes(rim, radius, name)
end

for i = 2, #Custom.rims do wheel(Custom.rim(1, i), 0.325, Custom.rims[i]) end
for kind, spec in ipairs(models) do
    if not spec.cycle then wheel(Custom.rim(kind, 1), spec.radius, spec.name) end
end

-- A wheel on the left is the one from the right, turned round. Both stand at the place they are given.
local right, left = record(), record()
Custom.wheel(right, Custom.rim(2, 1), 0.32, 1, nil, 1, 0.7, 0.3, 1.2)
Custom.wheel(left, Custom.rim(2, 1), 0.32, 1, nil, -1, -0.7, 0.3, 1.2)
for i, a in ipairs(right.faces) do
    local b = left.faces[i]
    for j = 1, 9, 3 do assert(abs(a[j]+b[j]) + abs(a[j+1]-b[j+1]) + abs(a[j+2]+b[j+2]-2.4) < 1e-9) end
end
print(("Wheel triangles per LOD at most %d / %d / %d"):format(maxima[0], maxima[1], maxima[2]))
require("tests.custom_wheels_markings")
