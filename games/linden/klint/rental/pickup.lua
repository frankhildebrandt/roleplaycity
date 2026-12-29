local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local gold,iron = M.chalk+0xdca34e, M.iron+0x323d42

local function bay(k)
    if k.detail>2 then return end
    for side=-1,1,2 do
        Paint.sheet(k,side*1.59,0.033,0,0.08,6.1,gold)
        k:box(side*0.67,0.103,2.77,0.55,0.165,0.24,iron)
        k:box(side*0.67,0.128,2.64,0.33,0.063,0.03,gold)
    end
    Paint.sheet(k,0,0.033,3,3.14,0.1,gold)
    k:post(0,0.02,3.22,0.045,1.58,iron,nil,10)
    k:bevel(0,1.58,3.22,0.99,0.39,0.092,iron,0.031)
    k:box(0,1.45,3.17,0.96,0.023,0.018,gold)
end

return function(site)
    for i,p in ipairs(require("games.linden.klint.rental.locations").pickup) do
        site.part(bay,p.x,p.z,0)
        site.solid(p.x,p.z+3.22,0.14,0.14,1.77)
        site.sign("BAY  0"..i,p.x,1.61,p.z+3.16,180,0.144,0xffdda3)
    end
end
