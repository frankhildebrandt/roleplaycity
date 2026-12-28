local Materials = require("games.linden.scenery.materials")
local Species = require("games.linden.scenery.nature.species")
local Wood = require("games.linden.scenery.nature.wood")
local Foliage = require("games.linden.scenery.nature.foliage")
local Model = require("games.linden.scenery.nature.model")
local fir = require("games.linden.scenery.nature.fir")
local Trees = {}
local sin, cos = math.sin, math.cos
local palette = Materials.palette(Materials.leaves, {
    lime  = {0x344c35, 0x496b41, 0x628648, 0x7d9d50, 0xa1b861},
    oak   = {0x334b34, 0x47673b, 0x5c8046, 0x749a51, 0x91ad5d},
    birch = {0x405535, 0x5c7941, 0x799a50, 0x98b35e, 0xb9c974},
    beech = {0x334938, 0x425f36, 0x527a3e, 0x72974a, 0x8fac58},
    alder = {0x294239, 0x3e5b3e, 0x547c4e, 0x68945a, 0x8aaf68},
})
palette.pine = Materials.palette(Materials.needles, {0x2f463d, 0x3e604c, 0x527656, 0x668a61, 0x8ca673})

-- Grow a fork from the bent axis, keeping the tips buried in their own crown.
local function fork(g, form, seed, t, bx, by, bz, angle, bark)
    local ax, az = Wood.axis(form, seed, t)
    local r = form.width * 0.26
    local mx = ax + (bx - ax) * 0.46
    local mz = az + (bz - az) * 0.46
    local my = t + (by - t) * 0.46
    Wood.branch(g, ax,t,az, bx,by,bz, r, bark)
    Wood.branch(g, mx,my,mz, bx+sin(angle)*r*4,by-0.037,bz-cos(angle)*r*4, r*0.56, bark)
end

-- Flattened needle pads above a long bare stem.
local function pine(g, form, seed, detail)
    local colors = palette[form.name]
    local bark = Wood.trunk(g, form, seed, detail)
    local radius = form.radius * (0.95 + 0.05 * sin(seed * 19))
    local base = form.base + 0.017 * sin(seed)
    local dx, dz = Wood.axis(form, seed, 0.76)
    if detail == 2 then
        local half = (1 - base) * 0.5
        Foliage.tuft(g, dx, 1 - half, dz, radius*1.03, half, seed, colors, 3, 5, true)
        return
    end
    for i = 1, form.limbs do
        local t = (i - 1) / form.limbs
        local a = seed + i * 2.4
        local spread = radius * (0.49 + 0.052 * sin(a * 7))
        local by = base + form.lift + t * 0.185 + 0.023 * sin(a)
        local u, v = Wood.axis(form, seed, by)
        local bx, bz = u + cos(a) * spread, v + sin(a) * spread
        local w, h = radius * (0.51 - t * 0.04), form.lift * (1 - t * 0.27)
        local tone = t < 0.33 and 2 or 3
        if detail == 0 then
            fork(g, form, seed, math.max(0.28, base - 0.05 + t * 0.24), bx, by, bz, a, bark)
            Foliage.cluster(g, bx, by, bz, w, h, a, colors, tone)
        else
            Foliage.tuft(g, bx, by, bz, w*1.025, h, a, colors, tone, 3, true)
        end
    end
    local h = (1 - base) * 0.405
    if detail == 0 then
        Foliage.cluster(g, dx, 1-h, dz, radius*0.76, h, seed, colors, 4)
    else
        Foliage.tuft(g, dx, 1-h, dz, radius*0.80, h, seed, colors, 4, 5, true)
    end
end

-- Each spray grows from its twig tip. The middle level keeps the main fork and merges the leaves.
local function bough(g, form, seed, t, a, x, y, z, w, h, colors, bark, detail)
    local root = math.max(0.27, form.base - 0.087) + t * 0.31
    local bx, bz = Wood.axis(form, seed, root)
    local r = form.width * (0.32 - 0.12*t)
    local hanging = form.name == "birch"
    if detail == 1 then
        Wood.branch(g, bx,root,bz, x,y,z, r, bark)
        Foliage.spray(g, x,y,z, w*1.13,h*1.37, a, colors, 3, 10, hanging)
        return
    end

    local u, v = cos(a)*w, sin(a)*w
    local side = sin(a*5) < 0 and -1 or 1
    local mx, mz = bx + (x-bx)*0.49 - v*side*0.14, bz + (z-bz)*0.49 + u*side*0.14
    local my = root + (y-root) * (0.42 + 0.08*cos(a*8))
    local sx, sy, sz = x-v*side*0.86-u*0.19, y-h*0.52, z+u*side*0.86-v*0.19
    local tx, ty, tz = x+v*side*0.48-u*0.65, y+h*0.57, z-u*side*0.48-v*0.65
    Wood.limb(g, form, seed, bx,root,bz, mx,my,mz, r)
    Wood.branch(g, mx,my,mz, x,y,z, r*0.68, bark)
    Wood.branch(g, mx,my,mz, sx,sy,sz, r*0.48, bark)
    Wood.branch(g, mx,my,mz, tx,ty,tz, r*0.42, bark)
    Foliage.spray(g, x,y,z, w,h, a, colors, 3, 24, hanging)
    Foliage.spray(g, sx,sy,sz, w*0.81,h*0.68, a+2, colors, 3, 16, hanging)
    Foliage.spray(g, tx,ty,tz, w*0.92,h*0.87, a+4, colors, 4, 16, hanging)
end

-- Keep the same outline, leader and main branch positions as the tile changes detail.
local function crown(g, form, seed, detail)
    local colors = palette[form.name]
    local bark = Wood.trunk(g, form, seed, detail)
    local radius = form.radius * (0.95 + 0.083 * sin(seed * 19.7))
    local base = form.base + 0.021 * sin(seed * 5.2)
    local dx, dz = Wood.axis(form, seed, 0.83)
    if detail == 2 then
        local half = (1 - base) * 0.5
        Foliage.spray(g, dx,1-half,dz, radius,half, seed, colors, 3, 20)
        return
    end

    local taper = 0.13 + 0.098 * sin(seed * 4)
    for i = 1, form.limbs do
        local t = (i - 1) / (form.limbs - 1)
        local a = seed + i*2.4 + 0.29*sin(seed*13 + i*5)
        local spread = radius * (0.49 + 0.065*sin(a*11) - taper*t*t)
        local y = base + (1-base) * (0.253 + 0.409*t) + 0.026*sin(a*13)
        local x, z = Wood.axis(form, seed, y)
        local w = radius * (0.43 + 0.031*cos(a*7))
        local h = form.lift * (0.59 - 0.135*t)
        bough(g, form, seed, t, a, x+cos(a)*spread,y,z+sin(a)*spread, w,h, colors, bark, detail)
    end

    local h = (1 - base) * 0.22
    if detail == 0 then
        Foliage.spray(g, dx,1-h,dz, radius*0.55,h, seed, colors, 4, 20)
        for i = 1, 2 do
            local a = seed + i * 2.86
            local w = radius * 0.31
            Foliage.spray(g, dx+w*cos(a),1-h*1.31,dz+w*sin(a), w*1.16,h*0.89, a, colors, 4, 14)
        end
    else
        Foliage.spray(g, dx,1-h,dz, radius*0.63,h, seed, colors, 4, 12)
    end
end

-- Keys retain species and detail. Height and heading vary independently for every tree.
function Trees.broadleaf(g, x, y, z, tree, detail)
    local seed = tree.variant
    local form = Species.forms.broadleaf[seed]
    Model.draw(g, x,y,z, tree.h, form.flex, 1 + seed + detail*64, tree.yaw or 0, crown, form, seed, detail)
end

function Trees.fir(g, x, y, z, tree, detail)
    local seed = tree.variant
    local form = Species.forms.fir[seed]
    local build = form.name == "pine" and pine or fir
    Model.draw(g, x,y,z, tree.h, form.flex, 33 + seed + detail*64, tree.yaw or 0, build, form, seed, detail)
end

return Trees
