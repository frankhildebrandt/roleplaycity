local Island = require("games.linden.island")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Cape = require("games.linden.places.cape.world")
local Species = require("games.linden.scenery.nature.species")
local sin, min = math.sin, math.min
local evergreen = {0x355d47, 0x3f6443, 0x386051, 0x44684c}
local deciduous = {0x5d793f, 0x6e8f4a, 0x547b4b, 0x75914a}
local Canopy = {}

local function tree(g, x, y, z, name, h, variant, close)
    local form = Species[name]
    if not form then return end
    local conifer = form.kind == "fir"
    local pointed = conifer and name ~= "pine"
    local w = h * form.radius
    local tone = (conifer and evergreen or deciduous)[variant % 4 + 1]
    local base = y + h * form.base
    local r = h * form.width * 0.48
    g:tube(x,y-0.65,z, x,base+0.24*h,z, r,r*0.58,3, 0x584b3c)
    if pointed then
        local dx = 0.22 * w * sin(variant)
        g:tube(x,base,z, x+dx,y+0.76*h,z, w,0,5,tone-0x0d0e08)
        g:tube(x-dx,y+h*0.43,z, x+dx,y+h*0.93,z, w*0.83,0,5,tone)
        if close then g:tube(x+dx,y+h*0.68,z, x,y+h,z, w*0.55,0,4,tone+0x101007) end
    else
        local dx, dz = w * 0.5 * sin(variant), w * 0.5 * sin(variant + 1.57)
        local center = base + (y+h-base)*0.45
        g:tube(x,base,z, x,center,z, w*0.52,w,5,tone-0x101309)
        g:tube(x,center,z, x+dx*0.5,y+h,z+dz*0.5, w,w*0.29,5,tone)
        if close then g:tube(x-dx,center-0.8,z-dz, x-dx,y+h*0.91,z-dz, w*0.71,w*0.32,4,tone+0x0c0f06) end
    end
end

-- Keep the very same trunks and clearings that the adjacent playable cells generate.
function Canopy.edge(g, p, objects, height)
    local terrain = {sample = Terrain.sample, height = height}
    for x = p.x + 24, p.x + p.size, 48 do
        for z = p.z + 24, p.z + p.size, 48 do
            local tile = {i = x/48, j = z/48, x = x, z = z, solids = {}}
            Island.vegetation(tile, terrain, objects)
            for _, item in ipairs(tile.nature) do
                if item.species then
                    tree(g, item.x, item.y, item.z, item.species, item.h, item.variant, p.full)
                elseif item.kind == "boulder" and item.w > 1.4 then
                    g:tube(item.x,item.y-0.35,item.z, item.x,item.y+0.52*item.h,item.z,
                           item.w*0.51,item.d*0.29,5,0x737168)
                end
            end
        end
    end
end

-- Thin each species in place. A coarse patch represents copses instead of individual stems.
function Canopy.stand(g, x, z, biome, step, height, full)
    if biome ~= "grass" and biome ~= "forest" and biome ~= "rock" and biome ~= "field" then return end
    local seed = x*13.715 + z*51.139
    local jitter = sin(seed) * 3771.73 % 1
    local mix = sin(seed + 12.21) * 2713.47 % 1
    local roll = sin(seed - 8.44) * 342.81 % 1
    local u, v = x + jitter*step, z + mix*step
    local y = height(u,v)
    local name = Species.pick(biome, y, u, v, roll, sin(27.5*seed)*322.4%1)
    local form = name and Species[name]
    if not form or Lanes.nearest(u,v) < 4 or not Cape.clear(u,v,4) then return end
    local h = (form.height + sin(seed * 3.13)*490.4%1 * form.range) * (biome == "rock" and 0.74 or 1)
    local variant = math.floor(mix*331)
    if not full and step >= 12 then
        local tone = (form.kind == "fir" and evergreen or deciduous)[variant%4+1]
        local w = h * form.radius * (step == 12 and 1.18 or 1.95)
        local dx = w * (jitter - 0.5)
        if name == "spruce" or name == "fir" then
            g:tube(u, y-0.65, v, u+dx, y+h, v, w, 0, 4, tone)
        else
            local base = y + h * 0.58
            g:tube(u, y-0.65, v, u+dx, base, v, 0, w, 4, tone-0x101309)
            g:tube(u+dx, base, v, u, y+h, v, w, 0, 4, tone)
        end
    elseif step <= 12 then
        tree(g, u,y,v, name,h,variant, false)
    else
        local tone = (form.kind == "fir" and evergreen or deciduous)[variant%4+1]
        local w = min(8.5, h * (biome == "forest" and 0.53 or 0.32))
        local dx = w * (jitter - 0.5)
        if name == "spruce" or name == "fir" then
            g:tube(u, y-0.75, v, u+dx, y+h, v, w*0.81,0,4,tone)
            g:tube(u+0.65*w, y-0.75, v+dx, u+w, y+h*0.76, v+dx, w*0.67,0,3,tone-0x0b0707)
        else
            g:tube(u, y, v, u+dx, y+h*0.62, v, w*0.28,w,4,tone-0x0a0c06)
            g:tube(u+dx, y+h*0.62, v, u, y+h, v, w,0,4,tone)
        end
    end
end

return Canopy
