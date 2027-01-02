local Materials = require("games.linden.scenery.materials")
local Wood = {}
local sin, cos, sqrt = math.sin, math.cos, math.sqrt
local bark = Materials.palette(Materials.bark, {
    spruce = {0x46382f, 0x624a3a, 0x785947, 0x886b53},
    fir    = {0x443c32, 0x675647, 0x7d6956, 0x8e7962},
    pine   = {0x4e3b30, 0x6a4834, 0x885940, 0xa97755},
    oak    = {0x453731, 0x59483c, 0x6a5847, 0x826b52},
    lime   = {0x4a4234, 0x655945, 0x766550, 0x8c785e},
    birch  = {0x51483e, 0xaba591, 0xc3bda7, 0xe0d9c6},
    beech  = {0x514c43, 0x6a665b, 0x817d6e, 0x928e7d},
    alder  = {0x3d3a32, 0x564f42, 0x6e6250, 0x88765e},
    zelkova = {0x46423c, 0x625c53, 0x777066, 0x8b8377},
    plane   = {0x6c646c, 0x8a808a, 0x968c96, 0xa49aa4},
    locust  = {0x3c3732, 0x544c44, 0x675d52, 0x7b6f61},
    ginkgo  = {0x454039, 0x5f574d, 0x73695c, 0x877b6b},
})

local function sections(tip)
    return {{0.046, 0.26, 0.49, tip}, {0.26, tip}}
end
local levels = {broadleaf = sections(0.84), fir = sections(0.74)}

-- Keep the walking part of the stem centred on its collision footprint.
function Wood.axis(form, seed, t)
    local rise = math.max(0, t - 0.26)
    if form.kind == "broadleaf" then
        return rise * (0.036 + 0.017 * cos(seed * 3)), rise * 0.024 * sin(seed * 5)
    end
    local lean = form.name == "pine" and 0.042 or 0.017
    return lean * rise, lean * rise * 0.46 * sin(seed + 6 * t)
end

-- A triangular branch tapers inside the next spray. Its open end is buried in the stem.
function Wood.branch(g, x, y, z, tx, ty, tz, r, color)
    local dx, dz = tx - x, tz - z
    local k = r / sqrt(dx*dx + dz*dz)
    local u, v, low = -dz * k, dx * k, y - 0.58 * r
    g:triangle(x+u,low,z+v, tx,ty,tz, x,y+r,z, color)
    g:triangle(x,y+r,z, tx,ty,tz, x-u,low,z-v, color)
    g:triangle(x-u,low,z-v, tx,ty,tz, x+u,low,z+v, color)
end

-- Carry each flute from the root collar to the fork, with dark horizontal birch scars.
local function section(g, seed, colors, n, x, y, z, u, v, w, lower, upper)
    local ax, az, bx, bz
    for i = 0, n do
        local k = i % n
        local a = seed + k * (2 * math.pi / n)
        local ridge = sin(seed + k * 17)
        local dx, dz = cos(a), sin(a)
        local lo = lower * (1 + ridge * (y < 0 and 0.24 or 0.08))
        local hi = upper * (1 + ridge * 0.08)
        local cx, cz, ex, ez = x + dx * lo, z + dz * lo, u + dx * hi, w + dz * hi
        if ax then
            local tone = ridge < -0.5 and 2 or 2 + (seed + k * 7) % 3
            g:triangle(ax,y,az, bx,v,bz, ex,v,ez, colors[tone])
            g:triangle(ax,y,az, ex,v,ez, cx,y,cz, colors[tone])
            if colors == bark.birch and n > 4 and y > 0 and k % 2 == 0 then
                local t = 0.49 + 0.32 * ridge
                local mx, mz = ax + t * (bx - ax) + dx * 0.0005, az + t * (bz - az) + dz * 0.0005
                local my = y + t * (v - y)
                g:triangle(mx,my,mz, mx,my+0.006,mz, mx+(cx-ax)*0.84,my,mz+(cz-az)*0.84, colors[1])
            end
        end
        ax, az, bx, bz = cx, cz, ex, ez
    end
end

-- The elbow carries several tapering twigs, so keep some thickness at its far end.
function Wood.limb(g, form, seed, x, y, z, u, v, w, radius)
    section(g, seed, bark[form.name], 3, x,y,z, u,v,w, radius, radius*0.61)
end

function Wood.trunk(g, form, seed, detail)
    local r, colors = form.width / 2, bark[form.name]
    local n = detail == 0 and 8 or 4
    local x, y, z, radius = 0, -form.width, 0, detail == 0 and r * 1.76 or r * 1.08
    for _, t in ipairs(levels[form.kind][detail + 1]) do
        local u, w = Wood.axis(form, seed, t)
        local top = r * (1 - 0.91 * t)
        section(g, seed, colors, n, x,y,z, u,t,w, radius, top)
        x, y, z, radius = u, t, w, top
    end
    if detail == 0 then
        if form.kind == "fir" and form.name ~= "pine" then
            local u, w = Wood.axis(form, seed, 0.97)
            section(g, seed, colors, n, x,y,z, u,0.97,w, radius, r*0.05)
        end
        for i = 1, 5 do
            local a = seed + i * 1.257
            local length = r * (3.15 + 0.51 * sin(a * 31))
            Wood.branch(g, 0,r*2.52,0, length*cos(a),-length*0.74,length*sin(a), r*0.72, colors[2])
        end
    end
    return colors[2]
end

return Wood
