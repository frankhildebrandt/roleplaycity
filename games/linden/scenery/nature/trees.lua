local Materials = require("games.linden.scenery.materials")
local Species = require("games.linden.scenery.nature.species")
local Wood = require("games.linden.scenery.nature.wood")
local Foliage = require("games.linden.scenery.nature.foliage")
local Model = require("games.linden.scenery.nature.model")
local fir = require("games.linden.scenery.nature.fir")
local Trees = {}
local sin, cos = math.sin, math.cos
local palette = Materials.palette(Materials.leaves, {
    lime  = {0x395232, 0x55753c, 0x6e9146, 0x8eac56, 0xa6bd66},
    oak   = {0x334b34, 0x47673b, 0x5c8046, 0x749a51, 0x91ad5d},
    birch = {0x4c623b, 0x627e43, 0x89a052, 0xa4b95d, 0xbdcb76},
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

-- Pines share the forked structure but carry flattened needle pads above a long bare stem.
local function crown(g, form, seed, detail)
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
            Foliage.cluster(g, bx, by, bz, w, h, a, colors, tone, form.name == "birch")
        else
            Foliage.tuft(g, bx, by, bz, w*1.025, h, a, colors, tone, 3, true)
        end
    end
    local h = (1 - base) * 0.405
    if detail == 0 then
        Foliage.cluster(g, dx, 1-h, dz, radius*0.76, h, seed, colors, 4, form.name == "birch")
    else
        Foliage.tuft(g, dx, 1-h, dz, radius*0.80, h, seed, colors, 4, 5, true)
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
    local build = form.name == "pine" and crown or fir
    Model.draw(g, x,y,z, tree.h, form.flex, 33 + seed + detail*64, tree.yaw or 0, build, form, seed, detail)
end

return Trees
