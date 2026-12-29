local Parts = require("games.linden.character.accessories.salzgold.parts")
local sin, cos, pi = math.sin, math.cos, math.pi
local gold, light, shade = 0xd99a48, 0xffe6a3, 0x8c4c28
local iron, silver, ice, black = 0x445260, 0xa2b4c3, 0xf0faff, 0x11151e

-- Split the shank into two rails that diverge under the lapis table.
local function lapis(mesh, r, h)
    for sign = -1, 1, 2 do
        mesh:loft({
            {-.48, r-2.5, r-2.5}, {-.48, r-.55, r-.55, shade}, {-.31, r, r, light},
            {.31, r, r, gold}, {.48, r-.55, r-.55, light}, {.48, r-2.5, r-2.5, gold},
            {-.48, r-2.5, r-2.5, shade},
        }, 32, function(x, y, z, a)
            return {x, h*(y+sign*(.54+.68*math.max(0, -cos(a))^3)), z}
        end)
    end
    local function point(x, y, out) return {x*h, y*h, r+out} end
    Parts.plate(mesh, point, {
        {-2, 0, 0}, {-2, 2.26, 1.53, shade}, {.4, 2.32, 1.6, gold}, {1, 2.16, 1.44, light},
        {1, 1.78, 1.18, gold}, {1.33, 1.65, 1.06, light}, {1.33, 1.54, .95, shade},
        {2.1, 1.38, .79, 0x4072aa}, {2.1, 0, 0, 0x142966},
    })
    for sign = -1, 1, 2 do
        mesh:tube(point(sign*1.98, 0, .9), point(sign*1.98, 0, 1.3), .16*h, ice, .12*h, 6)
    end
end

-- Model the cheekbones, jaw and brows in relief over the dark sockets.
local function skull(mesh, r, h)
    local s = h/3
    local function point(x, y, out) return {x*s, y*s, r+out*s} end
    mesh:loft({
        {-h, r-2.5, r-2.5}, {-h, r-.8, r-.8, iron}, {-.7*h, r, r, silver},
        {.7*h, r, r, iron}, {h, r-.8, r-.8, silver}, {h, r-2.5, r-2.5, iron}, {-h, r-2.5, r-2.5, black},
    }, 28, function(x, y, z, a) return {x, y*(1+.58*math.max(0, -cos(a))^2), z} end)
    mesh:loft({
        {-6.8, 0, 0}, {-6.1, 3.8, 2.2, iron}, {-4.2, 4.3, 2.8, silver}, {-3, 4.1, 2.8, black},
        {-1.8, 6, 3.1, silver}, {.5, 6.4, 3.4, silver}, {3, 6.2, 3.7, silver},
        {5.4, 5, 3, ice}, {6.8, 2.7, 1.9, silver}, {7.2, 0, 0, silver},
    }, 14, point)
    for sign = -1, 1, 2 do
        mesh:oval(2.82*s*sign, .67*s, r+2.9*s, 2.18*s, 1.94*s, 1.05*s, black, 12)
        mesh:tube(point(.55*sign, 1.66, 3.7), point(5.3*sign, 3.1, 2.1), .94*s, ice, .64*s, 8)
        mesh:tube(point(3.1*sign, -2.4, 2.22), point(5.1*sign, -.9, 2), 1.03*s, ice, 1.16*s, 8)
    end
    mesh:tube(point(0, -2.59, 3.15), point(0, -.2, 3.63), 1.22*s, black, .22*s, 6)
    for i = -2, 2 do
        mesh:box(1.38*i*s, -4.13*s, r+(2.75-.13*i*i)*s, 1.05*s, 2.24*s, 1.54*s, ice, i*.055)
    end
end

-- Expose the bearings between two machined lips. The balls and the cage are fixed geometry.
local function bearing(mesh, r, h)
    mesh:loft({
        {-1.32, r-2.5, r-2.5}, {-1.32, r-.58, r-.58, iron}, {-1.1, r, r, ice},
        {-.91, r, r, silver}, {-.74, r, r, 0xff6a26}, {-.58, r, r, iron},
        {-.53, r-1.6, r-1.6, silver}, {.53, r-1.6, r-1.6, black}, {.58, r, r, iron},
        {.74, r, r, silver}, {.91, r, r, 0xff6a26}, {1.1, r, r, iron},
        {1.32, r-.58, r-.58, ice}, {1.32, r-2.5, r-2.5, iron}, {-1.32, r-2.5, r-2.5, black},
    }, 32, function(x, y, z) return {x, y*h, z} end)
    local count = math.floor(2*pi*(r-.7)/(1.46*h))
    for i = 1, count do
        local a = 2*pi*i/count
        mesh:oval((r-.7)*sin(a), 0, (r-.7)*cos(a), .5*h, .5*h, .5*h, ice, 8)
    end
end

-- Bend the figure of eight around the knuckle. The crossing passes over and under the centre.
local function knot(mesh, r, h)
    local function point(arc, y, out)
        return {(r+out)*sin(arc/r), y, (r+out)*cos(arc/r)}
    end
    local previous
    for i = 0, 32 do
        local t, row = i/32, {}
        local arc = 2.17*h + (2*pi*r-4.34*h)*t
        for j = 0, 8 do
            local a = j*pi/4
            row[j+1] = point(arc, .57*h*sin(a), 1.38*cos(a)-1.12)
        end
        if previous then mesh:strip(previous, row, silver) end
        previous = row
    end
    for sign = -1, 1, 2 do
        mesh:tube(point(sign*1.91*h, 0, -.65), point(sign*2.67*h, 0, -1.12), .76*h, gold, .68*h, 10)
    end
    local path = {}
    for i = 0, 39 do
        local t = i*pi/20
        path[i+1] = {h*2.2*sin(t), h*1.07*sin(2*t), .36+1.5*cos(t)}
    end
    Parts.wire(mesh, point, path, .42*h, ice, true)
end

return {[13] = lapis, [14] = skull, [15] = bearing, [16] = knot}
