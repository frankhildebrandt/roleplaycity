local Materials = require("games.linden.scenery.materials")
local Foliage = require("games.linden.scenery.nature.foliage")
local Shoots = require("games.linden.scenery.gardens.shoots")
local Trees = require("games.linden.scenery.nature.trees")
local Iron = require("games.linden.scenery.streets.iron")
local C = require("games.linden.scenery.traces.palette")
local Planting = {}
local tones = Materials.palette(Materials.leaves, {
    {0x283d2d, 0x375432, 0x53733a, 0x749445, 0x96a956},
    {0x244137, 0x345744, 0x487049, 0x659356, 0x8db368},
    {0x3e502a, 0x567138, 0x72933b, 0x97ad53, 0xb9c773},
})
local bloom = {0xda5864, 0xe7a5a2, 0xe9dbbc, 0xc3465a, 0xcc796e, 0xad84bd}
local sin, cos = math.sin, math.cos

-- A small cup of petals around a golden eye. Neighbouring heads face different directions.
local function flower(g, x, y, z, seed, color)
    local r = 0.058 + 0.009*(seed%3)
    local u, v = cos(seed)*r, sin(seed)*r
    g:triangle(x-u,y+r,z-v, x+u,y+r,z+v, x,y-r,z, color)
    g:triangle(x+v,y-r,z-u, x-v,y-r,z+u, x,y+r,z, color)
    g:triangle(x-v,y,z+u, x+u,y+0.03,z+v, x+v,y,z-u, color)
    g:triangle(x-u,y+0.03,z-v, x-v,y,z+u, x+v,y,z-u, color)
    g:triangle(x-u*0.39,y+0.04,z-v*0.39, x+u*0.39,y+0.04,z+v*0.39,
        x+v*0.32,y+0.05,z-u*0.32, C.yellow)
end

-- Interleave flowering shrubs with shorter ground cover instead of repeating a solid green slab.
function Planting.border(k, site, height)
    local low = site.kind == "bed"
    local palette = tones[site.seed%#tones+1]
    local n = math.ceil(site.width/(k.detail == 2 and 0.81 or 0.57))
    for i = 1, n do
        local seed = site.seed + i*7
        local u = (site.width-0.8)*((i-0.5)/n-0.5) * n/math.max(1,n-1)
        local x, z = k.x+u*k.c, k.z-u*k.s
        local y = height(site:point(u, 0))
        local h = site.h*(0.96 + 0.16*sin(seed*2.9))
        local w = low and 0.405 or 0.46
        if k.detail == 0 and not low then
            Shoots.rose(k.g, x,y,z, h,tones,site.seed%#tones,seed)
        else
            Foliage.tuft(k.g, x,y+h*0.47,z, w,h*0.54,seed,palette,3,k.detail == 2 and 4 or 6,k.detail ~= 2)
            if k.detail < 2 then
                Foliage.spray(k.g, x,y+h*0.57,z, w*1.09,h*0.53,seed,palette,3,k.detail == 0 and 21 or 7)
            end
        end
        if k.detail < 2 then
            local color = bloom[(site.seed+math.floor(i/4))%#bloom+1]
            for j = 1, k.detail == 0 and 6 or 1 do
                local a = seed+j*2.4
                local dx, dz = w*0.72*cos(a), w*0.72*sin(a)
                flower(k.g, x+dx,y+h*(0.79+0.14*cos(3*a)),z+dz,seed+j,color)
            end
        end
    end
end

-- Clinker edging and an earth bed sit just above the paving. On steeper sites each course steps down.
function Planting.bed(k, site, height)
    local count = math.ceil(site.width/1.35)
    local w = site.width/count
    for i = 1, count do
        local u = (i-(count+1)/2)*w
        local y = height(site:point(u,0))-k.y
        k:box(u,y-0.012,0, w,0.31,0.86,Materials.salt+0x905044)
        if k.detail == 0 then k:box(u,y+0.147,0, w-0.019,0.04,0.72,C.earth) end
    end
    Planting.border(k, site, height)
end

-- The iron gratings and the planted wells use the same terrain triangles as the adjacent street.
function Planting.tree(k, site, height, mesh)
    Trees.broadleaf(k.g, k.x,k.y,k.z, site, k.detail)
    if k.detail == 2 then return end
    if site.seed%4 == 0 then return Iron.grille(mesh, site) end
    local rim = site.seed%3 == 0 and Materials.salt+0x945543 or C.stone
    local last, inner
    local count = k.detail == 0 and 16 or 8
    local center = mesh:point(site.x, site.z, 0.019)
    for i = 0, count do
        local a = i*math.pi*2/count
        local dx, dz = cos(a), sin(a)
        local edge = mesh:point(site.x+dx*0.73, site.z+dz*0.73, 0.025)
        local soil = mesh:point(site.x+dx*0.59, site.z+dz*0.59, 0.025)
        if last then
            mesh:face(last, inner, soil, edge, i%3 == 0 and rim-0x050405 or rim)
            mesh:face(inner, center, center, soil, C.earth)
        end
        if k.detail == 0 and i%2 == 1 then
            local x, z = site.x+dx*0.43, site.z+dz*0.43
            Foliage.spray(k.g, k.x+dx*0.43,height(x,z)+0.085,k.z+dz*0.43,
                0.2,0.13,i+site.seed,tones[2],3,9)
        end
        last, inner = edge, soil
    end
end

return Planting
