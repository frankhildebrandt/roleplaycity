local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local iron, zinc = M.iron+0x3b4142,M.iron+0x878b85
local yellow = M.iron+0xb58635

-- The angled lower corner of a ULD follows the fuselage. Its curtain faces the loading aisle.
local function unit(k,color)
    k:box(-0.2,0.84,0,1.52,1.56,1.52,zinc)
    k:box(0.76,1.11,0,0.4,1.02,1.52,zinc)
    k:box(0,1.65,0,1.96,0.075,1.56,iron)
    k:box(-0.2,0.83,0.768,1.39,1.46,0.033,color)
    k:tri(0.56,0.06,-0.76,0.96,0.6,0.76,0.56,0.06,0.76,zinc)
    k:tri(0.56,0.06,-0.76,0.96,0.6,-0.76,0.96,0.6,0.76,zinc)
    for s=-1,1,2 do
        k:tri(0.56,0.06,0.76*s,0.76+0.2*s,0.6,0.76*s,0.76-0.2*s,0.6,0.76*s,zinc)
        k:rod(0.56,0.06,0.76*s,0.96,0.6,0.76*s,0.034,iron)
        k:box(-0.2+s*0.52,0.84,0.79,0.046,1.47,0.04,iron)
    end
    if k.detail>0 then return end
    Paint.face(k,0.74,1.19,0.767,0.29,0.2,0xcac7b7)
    Paint.face(k,0.74,1.22,0.77,0.22,0.042,iron)
    k:box(-0.2,0.16,0.79,1.46,0.075,0.056,yellow)
end

local function rack(k,i)
    if k.detail==3 then return end
    k:box(0,0.39,0,6.12,0.18,1.77,iron)
    for j=-1,1 do
        for s=-1,1,2 do k:box(2.42*j,0.2,0.71*s,0.17,0.39,0.17,yellow) end
        local u=k:at(2.02*j,0.51,0)
        if j==1 and i%2==0 then
            if k.detail==0 then
                Cargo.holzpalette(u)
                Cargo.frachtplombe(u:at(0,0.15,0,-4))
                Cargo.faltplane(u:at(0,0.72,0,2))
            else
                u:box(0,0.45,0,1.06,0.82,0.67,M.planks+0x836245)
            end
        elseif k.detail < 2 then
            unit(u,(i+j)%3==0 and 0x844732 or 0x40525c)
        else
            u:box(0,0.84,0,1.92,1.64,1.52,zinc)
        end
    end
    if k.detail == 0 then
        for j=-13,13 do k:rod(j*0.22,0.48,-0.79,j*0.22,0.48,0.79,0.07,zinc,6) end
    end
end

return function(site,x,z,angle,i)
    site.part(rack,x,z,angle,i)
    site.solid(x,z,6.12,1.77,2.18,0,angle)
end
