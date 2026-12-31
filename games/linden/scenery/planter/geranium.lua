local Axis = require("games.linden.scenery.planter.axis")
local Bloom = require("games.linden.scenery.planter.bloom")
local Turned = require("games.linden.scenery.planter.turned")
local Wood = require("games.linden.scenery.nature.wood")
local Geranium = {}
local cos, sin, pi = math.cos, math.sin, math.pi
local stem, calyx = 0x5f7f3d, 0x6f9148
local depth = 0.78

-- Petals run from a light edge to a deeper inner tone. Their backs are duller.
Geranium.varieties = {
    {0xdc4b42, 0xc43c3d, 0xb83c3e},
    {0xee9a7c, 0xe08268, 0xd47d68},
    {0xfbece0, 0xf0cfc6, 0xe6d3c6},
    {0xdb789f, 0xc65c86, 0xbb5f87},
}

-- Two narrow petals stand above three broad ones, which end in a blunt, slightly rolled edge.
local function petal(g, at, angle, wide, colors)
    local w = wide and 0.68 or 0.56
    local bx, by, bz = at(0.08, angle, -0.10)
    local lx, ly, lz = at(0.66, angle-w, -0.02)
    local rx, ry, rz = at(0.66, angle+w, 0.06)
    g:triangle(bx,by,bz, lx,ly,lz, rx,ry,rz, colors[2])
    if not wide then
        local tx, ty, tz = at(1.04, angle, 0.03)
        g:triangle(lx,ly,lz, tx,ty,tz, rx,ry,rz, colors[1])
        return
    end
    local mx, my, mz = at(1.0, angle-0.36, 0.0)
    local nx, ny, nz = at(1.0, angle+0.36, 0.05)
    g:triangle(lx,ly,lz, mx,my,mz, nx,ny,nz, colors[1])
    g:triangle(lx,ly,lz, nx,ny,nz, rx,ry,rz, colors[1])
end

-- A floret spreads from the middle of its head, so its back always ends at the shared stem. Neighbours can hide it.
local function floret(g, x, y, z, a, rise, r, colors, hidden)
    local out = depth * r * math.sqrt(1 - rise*rise)
    local at = Axis.frame(x + out*cos(a), y + depth*r*rise, z + out*sin(a), a, rise, r)
    for i = -1, 1 do petal(g, at, pi/2 + 1.25*i, true, colors) end
    for i = -1, 1, 2 do petal(g, at, -pi/2 + 0.50*i, false, colors) end
    if not hidden then Axis.fan(g, at, 5, pi/2, -depth, 0.84, 0, colors[3], true) end
end

-- Closed buds nod outwards on the same head.
local function bud(g, x, y, z, a, r, colors)
    local at = Axis.frame(x + 0.75*r*cos(a), y + 0.25*r, z + 0.75*r*sin(a), a, 0.35, r)
    Axis.fan(g, at, 3, 0, 0.72, 0.24, 0, colors[1])
    Axis.fan(g, at, 3, 0, -0.75, 0.24, 0, calyx, true)
end

-- One umbel above a stem that starts below the earth at the given foot. A floret on top leads the ones around it.
-- Young heads open only one of those and carry two buds on the other side.
function Geranium.head(g, foot, x, y, z, a, r, young, colors)
    Wood.branch(g, foot.x,foot.y,foot.z, x,y,z, r*0.17, stem)
    local start = Turned.start(g)
    Axis.fan(g, Axis.frame(x,y,z, a,0.96, r), 3, 0, -0.55, 0.30, 0.12, calyx, true)
    floret(g, x,y,z, a, 0.95, r, colors, not young)
    for i = 0, young and 0 or 2 do
        floret(g, x,y,z, a + i*2*pi/3 + 0.2*sin(a*5 + i), 0.52 + 0.10*sin(a*3 + i*2), r, colors)
    end
    for i = 1, young and 2 or 0 do bud(g, x,y,z, a + pi + 0.9*i - 1.35, r, colors) end
    Turned.finish(g, start, 70)
end

-- Flat blossoms keep the size and the colour of a head in the distance.
function Geranium.far(g, x, y, z, a, r, count, colors)
    for i = 1, count do
        local b = a + (i-1)*2*pi/3
        Bloom.far(g, x + 0.6*r*cos(b),y + 0.7*r,z + 0.6*r*sin(b), b, 0.75, r*1.15, colors)
    end
end

return Geranium
