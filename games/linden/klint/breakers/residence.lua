local villa = require("games.linden.klint.breakers.villa")
local apartments = require("games.linden.klint.breakers.apartments")
local M = require("games.linden.scenery.materials")
local Planting = require("games.linden.klint.planting")
local Paving = require("games.linden.klint.breakers.paving")
local traces = require("games.linden.klint.breakers.traces")
local Rooftops = require("games.linden.klint.rooftops.breakers")

local function garden(k,b)
    local p = b.palette
    Paving.draw(k,b.path,p.metal)
    if k.detail>0 then return end
    for _,bed in ipairs(b.beds) do
        local x,z,w = bed.x,bed.z,bed.w
        k:box(x,bed.base/2,z,w-0.12,-bed.base,0.73,p.stone)
        k:bevel(x,0.22,z,w,0.48,0.85,p.stone,0.04)
        k:box(x,0.46,z,w-0.18,0.025,0.68,M.soil+0x453b32)
        Planting.border(k:at(x,0.472,z),w,bed.seed,b.home=="villa")
        k:box(bed.lamp,(bed.foot+0.08)/2,z,0.28,0.08-bed.foot,0.28,p.stone)
        k:box(bed.lamp,0.545,z,0.16,0.93,0.16,p.metal)
        k:box(bed.lamp,0.93,z,0.17,0.08,0.17,0x18ffcd85)
    end
end

return function(k,b)
    if b.interior and k.detail<2 then b.interior.draw(k)
    elseif b.home=="villa" then villa(k,b) else apartments(k,b) end
    Rooftops.draw(k,b)
    if k.detail<2 then garden(k,b) end
    if k.detail==0 then traces(k,b) end
end
