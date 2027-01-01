-- A prefabricated slice of hull on trestles, open at both ends so its frames show.
local M = require("games.linden.scenery.materials")
local rib, weld, trestle = M.iron+0x4a4b47, M.iron+0x2f3331, M.iron+0xb8792c
local shells = {M.iron+0x8a3928, M.iron+0x80867f}
local Section = {w=6.9, d=5.2, h=5.1}
local profile = {{0,0.9},{2.3,0.98},{3.05,1.5},{3.3,2.5},{3.35,5}}
local half = 2.5

local function plate(k,s,a,b,color)
    for face = -1,1,2 do
        local z = half*face*s
        k:tri(s*a[1],a[2],-z,s*b[1],b[2],-z,s*b[1],b[2],z,color)
        k:tri(s*a[1],a[2],-z,s*b[1],b[2],z,s*a[1],a[2],z,color)
    end
end

local function frame(k,z)
    for s = -1,1,2 do
        for i = 2,#profile do
            local a,b = profile[i-1],profile[i]
            k:rod(s*(a[1]-0.1),a[2]+0.1,z,s*(b[1]-0.1),b[2]+0.06,z,0.09,rib,4)
        end
    end
    k:rod(-3.1,2.9,z,3.1,2.9,z,0.08,rib,4)
end

function Section.draw(k,seed)
    for s = -1,1,2 do
        for i = 2,#profile do plate(k,s,profile[i-1],profile[i],shells[seed%2+1]) end
    end
    for s = -1,1,2 do
        k:box(0,0.44,s*1.6,4.4,0.88,0.34,trestle)
        frame(k,s*2.36)
    end
    if k.detail > 1 then return end
    for i = -1,1 do frame(k,i*1.18) end
    k:box(0,2.97,0,1.6,0.05,4.9,M.planks+0x7a6248)
    for s = -1,1,2 do
        for _,z in ipairs({-0.84,0.84}) do
            k:rod(s*3.06,1.5,z,s*3.31,2.5,z,0.03,weld,4)
            k:rod(s*3.31,2.5,z,s*3.36,5,z,0.03,weld,4)
        end
    end
end

return Section
