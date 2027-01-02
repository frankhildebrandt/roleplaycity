local Materials = require("games.linden.scenery.materials")
local Species = require("games.linden.scenery.nature.species")
local Wood = require("games.linden.scenery.nature.wood")
local Foliage = require("games.linden.scenery.nature.foliage")
local Model = require("games.linden.scenery.nature.model")
local fir = require("games.linden.scenery.nature.fir")
local Trees = {}
local sin, cos, floor = math.sin, math.cos, math.floor
local palette = Materials.palette(Materials.leaves, {
    lime    = {0x43543d, 0x5a724c, 0x748b57, 0x899e60, 0xa7b571},
    oak     = {0x42523c, 0x586e46, 0x6c8553, 0x819a5f, 0x98aa6a},
    birch   = {0x505e3f, 0x6e8250, 0x8aa062, 0xa4b570, 0xbec784},
    beech   = {0x42513e, 0x516540, 0x627e4a, 0x7f9759, 0x96a967},
    alder   = {0x37483d, 0x4e6146, 0x658159, 0x759464, 0x93ab73},
    zelkova = {0x405036, 0x596f42, 0x6f8650, 0x879c5b, 0xa2af6c},
    plane   = {0x47573c, 0x63794a, 0x7c9359, 0x94a763, 0xaebb76},
    locust  = {0x5e6b3d, 0x7d8e4b, 0x9dac5b, 0xb4c069, 0xcace7d},
    ginkgo  = {0x4c5f44, 0x698256, 0x839d65, 0x9cb371, 0xb7c583},
})
palette.pine = Materials.palette(Materials.needles, {0x3c4d40, 0x4f674e, 0x657f59, 0x7a9062, 0x9caa74})

-- Grow a fork from the bent axis, keeping the tips buried in their own crown.
local function fork(g, form, seed, t, bx, by, bz, angle, bark, detail)
    local ax, az = Wood.axis(form, seed, t)
    local r = form.width * 0.26
    local mx = ax + (bx - ax) * 0.46
    local mz = az + (bz - az) * 0.46
    local my = t + (by - t) * 0.46
    Wood.branch(g, ax,t,az, bx,by,bz, r, bark)
    if detail > 0 then return end
    Wood.branch(g, mx,my,mz, bx+sin(angle)*r*4,by-0.037,bz-cos(angle)*r*4, r*0.56, bark)
end

-- Flattened needle pads above a long bare stem.
local function pine(g, form, seed, detail)
    local colors = palette[form.name]
    local bark = Wood.trunk(g, form, seed, detail)
    local radius = form.radius * (0.95 + 0.05 * sin(seed * 19))
    local base = form.base + 0.017 * sin(seed)
    local dx, dz = Wood.axis(form, seed, 0.76)
    for i = 1, form.limbs do
        local t = (i - 1) / form.limbs
        local a = seed + i * 2.4
        local spread = radius * (0.49 + 0.052 * sin(a * 7))
        local by = base + form.lift + t * 0.185 + 0.023 * sin(a)
        local u, v = Wood.axis(form, seed, by)
        local bx, bz = u + cos(a) * spread, v + sin(a) * spread
        local w, h = radius * (0.51 - t * 0.04), form.lift * (1 - t * 0.27)
        local tone = (t < 0.33 and 2 or 3) + detail
        fork(g, form, seed, math.max(0.28, base - 0.05 + t * 0.24), bx, by, bz, a, bark, detail)
        Foliage.twigs(g, bx, by, bz, w, h*0.80, a, colors, tone, 26, detail)
    end
    local h = (1 - base) * 0.36
    Foliage.twigs(g, dx, 1-h, dz, radius*0.74, h, seed, colors, 4, 30, detail)
end

-- Three sprays grow from the twigs of a bough. The middle level draws them at the same places from fewer, broader leaves
-- and keeps only the main branch.
local function bough(g, form, seed, t, a, x, y, z, w, h, colors, bark, detail)
    local root = math.max(0.27, form.base - 0.087) + t * 0.31 * (1 - 0.8*form.vase)
    local bx, bz = Wood.axis(form, seed, root)
    local r = form.width * (0.32 - 0.12*t)
    local hanging = form.name == "birch" or form.name == "locust"
    local u, v = cos(a)*w, sin(a)*w
    local side = sin(a*5) < 0 and -1 or 1
    local sx, sy, sz = x-v*side*0.86-u*0.19, y-h*0.50, z+u*side*0.86-v*0.19
    local tx, ty, tz = x+v*side*0.48-u*0.65, y+h*0.81, z-u*side*0.48-v*0.65
    if detail == 1 then
        Wood.branch(g, bx,root,bz, x,y,z, r, bark)
    else
        local mx, mz = bx + (x-bx)*0.49 - v*side*0.14, bz + (z-bz)*0.49 + u*side*0.14
        local my = root + (y-root) * (0.42 + 0.08*cos(a*8))
        Wood.limb(g, form, seed, bx,root,bz, mx,my,mz, r)
        Wood.branch(g, mx,my,mz, x,y,z, r*0.68, bark)
        Wood.branch(g, mx,my,mz, sx,sy,sz, r*0.48, bark)
        Wood.branch(g, mx,my,mz, tx,ty,tz, r*0.42, bark)
    end
    local many, few = 2*floor(11*form.leaves), 2*floor(8*form.leaves)
    Foliage.twigs(g, x,y,z, w*1.06,h*0.72, a, colors, 3, many, detail, hanging)
    Foliage.twigs(g, sx,sy,sz, w*0.86,h*0.56, a+2, colors, 2, few, detail, hanging)
    Foliage.twigs(g, tx,ty,tz, w*0.97,h*0.70, a+4, colors, 4, few, detail, hanging)
end

-- Keep the same outline, leader and main branch positions as the tile changes detail.
local function crown(g, form, seed, detail)
    local colors = palette[form.name]
    local bark = Wood.trunk(g, form, seed, detail)
    local radius = form.radius * (0.95 + 0.083 * sin(seed * 19.7))
    local base = form.base + 0.021 * sin(seed * 5.2)
    local dx, dz = Wood.axis(form, seed, 0.83)
    local taper = 0.13 + 0.098 * sin(seed * 4)
    for i = 1, form.limbs do
        local t = (i - 1) / (form.limbs - 1)
        local a = seed + i*2.4 + 0.29*sin(seed*13 + i*5)
        local bushy = 0.49 + 0.065*sin(a*11) - taper*t*t
        local spread = radius * (bushy + form.vase * (0.26*t - 0.17))
        local y = base + (1-base) * (0.20 + 0.465*t) + 0.034*sin(a*13)
        local x, z = Wood.axis(form, seed, y)
        local w = radius * (0.43 + 0.05*cos(a*7))
        local h = form.lift * (0.59 - 0.135*t)
        bough(g, form, seed, t, a, x+cos(a)*spread,y,z+sin(a)*spread, w,h, colors, bark, detail)
    end

    local h = (1 - base) * 0.20
    Foliage.twigs(g, dx,1-h,dz, radius*0.58,h, seed, colors, 4, 2*floor(8*form.leaves), detail)
    for i = 1, 2 do
        local a = seed + i * 2.86
        local w = radius * (0.33 + 0.12*form.vase)
        Foliage.twigs(g, dx+w*cos(a),1-h*1.31,dz+w*sin(a), radius*0.42,h*0.89, a, colors, 4, 2*floor(5*form.leaves), detail)
    end
end

-- Keys retain species and detail. The trees of Klint use the free ones between the last fir and the first shrub.
local function broadleafKey(variant, detail)
    return variant < 30 and 1 + variant + detail*64 or 131 + variant + detail*16
end

local function firKey(variant, detail)
    return 33 + variant + detail*64
end

-- Height and heading vary independently for every tree. From afar its picture stands there.
local function draw(g, x, y, z, tree, detail, form, key, build)
    local seed, yaw, h = tree.variant, tree.yaw or 0, tree.tall or tree.h
    if detail == 2 then
        return g:card(x, y, z, h, yaw, Species.picture(form, seed), form.radius, form.base + (1 - form.base) * form.belly)
    end
    Model.draw(g, x,y,z, h, form.flex, key(seed, detail), yaw, build, form, seed, detail)
end

function Trees.broadleaf(g, x, y, z, tree, detail)
    draw(g, x, y, z, tree, detail, Species.forms.broadleaf[tree.variant], broadleafKey, crown)
end

function Trees.fir(g, x, y, z, tree, detail)
    local form = Species.forms.fir[tree.variant]
    draw(g, x, y, z, tree, detail, form, firKey, form.name == "pine" and pine or fir)
end

return Trees
