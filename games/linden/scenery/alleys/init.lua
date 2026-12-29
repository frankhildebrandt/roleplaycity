local Alleys = require("games.linden.island.alleys")
local courses = require("games.linden.scenery.alleys.courses")
local step = require("games.linden.island.terrain").step
local floor, min, max = math.floor, math.min, math.max
local lift = 0.006

local function level(g, x, z, u, v, y, color)
    g:triangle(x,y,z, x,y,v, u,y,v, color)
    g:triangle(x,y,z, u,y,v, u,y,z, color)
end

-- Clip to the actual NE/SW diagonal of a terrain cell. The two remaining corners may
-- fall on either side of the cut. Reuse the same four samples as the ground below.
local function cell(g, x, z, u, v, a, b, nw, ne, sw, se, color)
    if nw == ne and nw == sw and nw == se then return level(g, x, z, u, v, nw+lift, color) end
    local function height(px, pz)
        local s, t = (px-a)/step, (pz-b)/step
        if s + t <= 1 then return nw + (ne-nw)*s + (sw-nw)*t + lift end
        return se + (sw-se)*(1-s) + (ne-se)*(1-t) + lift
    end
    local h, i, j, k = height(x,z), height(x,v), height(u,v), height(u,z)
    local cut = a + b + step
    if x+z >= cut-1e-7 or u+v <= cut+1e-7 or nw+se == ne+sw then
        g:triangle(x,h,z, x,i,v, u,j,v, color)
        g:triangle(x,h,z, u,j,v, u,k,z, color)
        return
    end
    local l, r = max(x, cut-v), min(u, cut-z)
    local left, right = height(l, cut-l), height(r, cut-r)
    g:triangle(x,h,z, l,left,cut-l, r,right,cut-r, color)
    g:triangle(u,j,v, r,right,cut-r, l,left,cut-l, color)
    if x+v < cut-0.0001 then
        g:triangle(x,h,z, x,i,v, l,left,cut-l, color)
    elseif x+v > cut+0.0001 then
        g:triangle(u,j,v, l,left,cut-l, x,i,v, color)
    end
    if u+z < cut-0.0001 then
        g:triangle(x,h,z, r,right,cut-r, u,k,z, color)
    elseif u+z > cut+0.0001 then
        g:triangle(u,j,v, u,k,z, r,right,cut-r, color)
    end
end

local function drape(g, tile, p, samples, n)
    for b = floor(p.z1/step)*step, p.z2-0.0001, step do
        for a = floor(p.x1/step)*step, p.x2-0.0001, step do
            local i = 1 + 6*((a-tile.x) + n*(b-tile.z))/step
            cell(g, max(a,p.x1), max(b,p.z1), min(a+step,p.x2), min(b+step,p.z2), a, b,
                 samples[i], samples[i+6], samples[i+6*n], samples[i+6*n+6], p.color)
        end
    end
end

-- Bake once into the near patch. Flat city blocks only need two triangles per course.
return function(g, tile, samples, n)
    local strips = Alleys.tiles:at(tile.x+24, tile.z+24)
    if not strips then return end
    local flat = true
    for i = 7, #samples, 6 do
        if samples[i] ~= samples[1] then flat = false break end
    end
    for _, p in ipairs(courses(strips, tile)) do
        if flat then level(g, p.x1, p.z1, p.x2, p.z2, samples[1]+lift, p.color)
        else drape(g, tile, p, samples, n) end
    end
end
