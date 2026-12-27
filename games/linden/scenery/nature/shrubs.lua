local Materials = require("games.linden.scenery.materials")
local Model = require("games.linden.scenery.nature.model")
local Foliage = require("games.linden.scenery.nature.foliage")
local Wood = require("games.linden.scenery.nature.wood")
local Shrubs = {}
local sin, cos = math.sin, math.cos
local colors = Materials.palette(Materials.leaves, {
    hazel = {0x374b2c, 0x4b6735, 0x668543, 0x8ca64f, 0xa2b561},
    thorn = {0x435934, 0x597a3e, 0x7d964b, 0x9cb45d, 0xb1c46d},
    berry = {0x334732, 0x42653d, 0x567e4b, 0x74a361, 0x91b475},
    buckthorn = {0x465747, 0x5d7758, 0x7b926b, 0x96a977, 0xb4bd8c},
})
colors.juniper = Materials.palette(Materials.needles, {0x263e39, 0x3e5a48, 0x537555, 0x729064, 0x8ba579})
local hazel = {id = 0, colors = colors.hazel, width = 0.78, height = 1.58}
local thorn = {id = 1, colors = colors.thorn, width = 0.91, height = 1.34, bloom = 0xefe1be}
local berry = {id = 2, colors = colors.berry, width = 1.09, height = 0.63, bloom = 0x716195}
local buckthorn = {id = 3, colors = colors.buckthorn, width = 1.04, height = 1.10, bloom = 0xe59439}
local juniper = {id = 4, colors = colors.juniper, width = 0.52, height = 1.25}

-- Offset the small flower heads towards the outside of the sunlit shoots.
local function blossom(g, x, y, z, seed, color)
    local r = 0.039
    for i = 1, 4 do
        local a = seed + i * math.pi / 2
        local u, v = cos(a) * r, sin(a) * r
        g:triangle(x,y,z, x+u-v,y+0.012,z+v+u, x+u+v,y+0.012,z+v-u, color)
    end
end

-- Keep the same dominant shoot at every distance, even in a long field hedge.
local function build(g, form, seed, detail)
    local w, palette = form.width, form.colors
    local x, z = 0.12*w*cos(seed), 0.12*w*sin(seed)
    if detail > 0 then
        Foliage.tuft(g, x,0.48,z, w*0.92,0.52, seed,palette,3, 4, detail == 1)
        return
    end
    Foliage.cluster(g, x,0.56,z, w*0.80,0.44, seed,palette,3)
    for i = 1, 3 do
        local a = seed + i * 2.4
        local u, v = w * cos(a), w * sin(a)
        local y = 0.32 + 0.10 * sin(a * 5.3)
        local bx, bz = 0.57*u, 0.57*v
        local h = 0.26 + 0.06 * cos(a * 2)
        Wood.branch(g, 0,-0.09,0, bx,y,bz, 0.038, Materials.bark + 0x594a35)
        Foliage.tuft(g, bx,y,bz, w*0.45,h, a,palette,i%2+2, 4,true)
        if form.bloom and seed % 3 ~= 0 then
            blossom(g, bx, y+h, bz, a, form.bloom)
        end
    end
end

local function species(biome, seed)
    if biome == "field" then return seed < 0.63 and thorn or hazel end
    if biome == "forest" then return seed < 0.51 and berry or hazel end
    if biome == "rock" then return juniper end
    if biome == "sand" then return buckthorn end
    return seed < 0.58 and thorn or hazel
end

function Shrubs.place(g, cell, x, z, biome, seed, detail, height)
    local form = species(biome, seed)
    local h = form.height * (0.63 + 0.46 * sin(seed*82)^2)
    if biome == "field" then h = h + 0.37 end
    if not cell.nature.clear(x, z, h * (form.width*1.04 + 0.06)) then return end
    local variant = 4*form.id + math.floor(seed*37) % 4
    local key = 193 + variant + detail*20
    Model.draw(g, x-cell.x,height(x,z),z-cell.z, h,2, key,seed*43, build,form,variant,detail)
end

return Shrubs
