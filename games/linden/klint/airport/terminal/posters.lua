local brands = require("games.linden.klint.houses.shops").list
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local iron, brass = M.iron+0x263336, 0xbc9761
local arts = {brands.loft[2],brands.loft[3],brands.loft[1]}
local harbor = {brands.quay[1],brands.tenement[3],brands.luxury[2]}

local function rack(k)
    if k.detail>1 then return end
    k:box(0,0.085,0,1.03,0.11,0.6,iron)
    k:box(0,0.9,-0.09,0.95,1.54,0.072,iron)
    for row=0,3 do
        local y=0.46+row*0.3
        local ads=row%2==0 and arts or harbor
        k:box(0,y-0.15,0.02,1.01,0.03,0.2,brass)
        for i=-2,2 do
            local x,b=i*0.18,ads[(i+row)%3+1]
            k:box(x,y,0.013,0.155,0.267,0.11,0xe3dbc3)
            Paint.face(k,x,y,0.07,0.155,0.267,b.color)
            Paint.face(k,x,y+0.043,0.073,0.085,0.085,b.ink,45)
            Paint.face(k,x,y-0.036,0.073,0.115,0.014,b.ink)
        end
        k:box(0,y-0.078,0.117,1.01,0.026,0.026,brass)
    end
end

return function(site)
    site.part(rack,91.65,31.72,0)
    site.solid(91.65,31.72,1.03,0.6,1.67)
end
