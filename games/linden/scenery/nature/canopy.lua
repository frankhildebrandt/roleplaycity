local Island = require("games.linden.island")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Cape = require("games.linden.places.cape.world")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local sin, floor = math.sin, math.floor
local Canopy = {}

-- Keep the very same trees and clearings that the adjacent playable cells generate.
function Canopy.edge(g, p, objects, height)
    local terrain = {sample = Terrain.sample, height = height}
    for x = p.x + 24, p.x + p.size, 48 do
        for z = p.z + 24, p.z + p.size, 48 do
            local tile = {i = x/48, j = z/48, x = x, z = z, solids = {}}
            Island.vegetation(tile, terrain, objects)
            for _, item in ipairs(objects.planted and objects:planted(tile) or {}) do tile.nature[#tile.nature + 1] = item end
            for _, item in ipairs(tile.nature) do
                if item.species then
                    Trees[item.kind](g, item.x, item.y, item.z, item, 2)
                elseif item.kind == "boulder" and item.w > 1.4 then
                    g:tube(item.x,item.y-0.35,item.z, item.x,item.y+0.52*item.h,item.z,
                           item.w*0.51,item.d*0.29,5,0x737168)
                end
            end
        end
    end
end

-- Thin each species in place. One tree stands for all of those around it.
function Canopy.stand(g, x, z, biome, step, height)
    if biome ~= "grass" and biome ~= "forest" and biome ~= "rock" and biome ~= "field" then return end
    local seed = x*13.715 + z*51.139
    local jitter = sin(seed) * 3771.73 % 1
    local mix = sin(seed + 12.21) * 2713.47 % 1
    local roll = sin(seed - 8.44) * 342.81 % 1
    local u, v = x + jitter*step, z + mix*step
    local y = height(u,v)
    local form = Species[Species.pick(biome, y, u, v, roll, sin(27.5*seed)*322.4%1)]
    if not form or Lanes.nearest(u,v) < 4 or not Cape.clear(u,v,4) then return end
    local h = (form.height + sin(seed * 3.13)*490.4%1 * form.range) * (biome == "rock" and 0.74 or 1)
    local variant = form.first + floor(mix*331) % form.count
    Trees[form.kind](g, u, y, v, {variant = variant, h = h, yaw = 6.28*jitter}, 2)
end

return Canopy
