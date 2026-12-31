local Turned = require("games.linden.scenery.planter.turned")
local Bloom = {}
local cos, sin, pi = math.cos, math.sin, math.pi
local calyx = 0x5c8a48

-- Petunias grow in all four colours: two petal tones, the back of the trumpet, the throat and the eye.
Bloom.varieties = {
    {0xd9545a, 0xe56b66, 0xb9484f, 0x7e2234, 0xe3bd62},
    {0x8b78c9, 0x9c8bd7, 0x8171b5, 0x472c78, 0xe4cf7c},
    {0xefb94c, 0xf4ca69, 0xd5a245, 0xa9661f, 0xd6c65c},
    {0xf1e3d1, 0xf9f1e4, 0xdbcfb6, 0xb9ab62, 0xe5bc48},
}

-- A flower looks along a unit axis. Return the point at a radius, an angle and a height in its own frame.
local function frame(x, y, z, a, rise, r)
    local c, s = cos(a), sin(a)
    local out = math.sqrt(1 - rise*rise)
    return function(radius, angle, lift)
        local u, v, n = r*radius*cos(angle), r*radius*sin(angle), r*lift
        return x - s*u + c*rise*v + c*out*n, y - out*v + rise*n, z + c*u + s*rise*v + s*out*n
    end
end

-- Climb out of the throat, broaden and roll the round lip back. One edge lies above its neighbour, the other below.
local function petal(g, at, angle, length, color)
    local bx, by, bz = at(0.13, angle, -0.30)
    local lx, ly, lz = at(0.50, angle-0.74, -0.04)
    local rx, ry, rz = at(0.50, angle+0.74, 0.05)
    local mx, my, mz = at(0.87*length, angle-0.55, 0.07)
    local nx, ny, nz = at(0.85*length, angle+0.55, 0.16)
    local tx, ty, tz = at(1.08*length, angle, 0.04)
    g:triangle(bx,by,bz, lx,ly,lz, rx,ry,rz, color)
    g:triangle(lx,ly,lz, mx,my,mz, nx,ny,nz, color)
    g:triangle(lx,ly,lz, nx,ny,nz, rx,ry,rz, color)
    g:triangle(mx,my,mz, tx,ty,tz, nx,ny,nz, color)
end

-- Fan a ring of points around the axis. The outside of a trumpet faces the stem instead of the viewer.
local function fan(g, at, sides, turn, lift, radius, height, color, outside)
    local x, y, z = at(0, 0, lift)
    local ax, ay, az = at(radius, turn, height)
    for i = 1, sides do
        local bx, by, bz = at(radius, turn + (i % sides) * 2*pi/sides, height)
        if outside then
            g:triangle(x,y,z, bx,by,bz, ax,ay,az, color)
        else
            g:triangle(x,y,z, ax,ay,az, bx,by,bz, color)
        end
        ax, ay, az = bx, by, bz
    end
end

-- Draw an open bloom and return the place inside its trumpet where the stem ends.
function Bloom.open(g, x, y, z, a, rise, r, colors)
    local at, start = frame(x, y, z, a, rise, r), Turned.start(g)
    for i = 1, 5 do
        petal(g, at, a + i*2*pi/5, 1 + 0.06*sin(a*9 + i*4), colors[1 + i%2])
    end
    fan(g, at, 5, a + pi/5, -0.55, 0.46, -0.07, colors[4])
    fan(g, at, 5, a, -0.10, 0.17, -0.26, colors[5])
    fan(g, at, 7, a, -0.62, 0.95, 0.05, colors[3], true)
    Turned.finish(g, start, 75)
    return at(0, 0, -0.40)
end

-- Rolled petals still taper to a tip above the green calyx, which hides the end of the stem.
function Bloom.bud(g, x, y, z, a, rise, r, colors)
    local at, start = frame(x, y, z, a, rise, r), Turned.start(g)
    fan(g, at, 5, a, 0.80, 0.27, 0, colors[1])
    fan(g, at, 5, a, -0.55, 0.27, 0, calyx, true)
    Turned.finish(g, start, 75)
    return at(0, 0, -0.35)
end

-- Three triangles keep the round outline and the colour in the distance.
function Bloom.far(g, x, y, z, a, rise, r, colors)
    local at = frame(x, y, z, a, rise, r)
    local ax, ay, az = at(1, a, 0)
    for i = 1, 3 do
        local bx, by, bz = at(1, a + i*2*pi/5, 0)
        local cx, cy, cz = at(1, a + (i+1)*2*pi/5, 0)
        g:triangle(ax,ay,az, bx,by,bz, cx,cy,cz, colors[1])
    end
end

return Bloom
