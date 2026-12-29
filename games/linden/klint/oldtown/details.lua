local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Yard = require("games.linden.scenery.traces.models.yard")
local Kit = require("games.linden.scenery.buildings.kit")
local stone, iron = M.exterior(M.concrete)+0x857a69, M.iron+0x303739
local timber, slate = M.exterior(M.planks)+0x655245, M.roof+0x40464b
local Details = {}

function Details.roof(k,b,color)
    local w,h,d = b.w,b.h,b.d
    if b.style == "luxury" then
        Kit.spire(k,w+0.28,d+0.28,h,h+3.36,M.roof+0x465854)
        k:box(0,h-0.09,0,w+0.42,0.22,d+0.42,stone)
    elseif b.style=="quay" or b.seed%4==0 then
        Kit.gable(k,0,0,w+0.27,d+0.28,h,h+2.7,color,slate,b.seed%3==0)
    else
        k:box(0,h,0,w+0.28,0.36,d+0.28,slate)
        if b.seed%3 == 1 then k:box(-w/5,h+0.87,0,w/3,1.74,d*0.52,color) end
    end
    k:box(w/4,h+0.96,-d/4,0.89,3.22,1.13,color)
    if k.detail > 1 then return end
    k:box(0,h-0.32,0,w+0.31,0.19,d+0.31,stone)
    k:box(w/4,h+2.63,-d/4,1.07,0.19,1.32,iron)
end

-- Platforms over the front door leave the full pavement clear below them.
function Details.balcony(k,b)
    local z = b.d/2
    for i = 1, b.floors-1 do
        if b.style == "estate" or (i+b.seed)%2 == 0 then
            local y, w = 4.51+(i-1)*3.1,b.w*0.48
            k:box(0,y,z+0.48,w+0.22,0.14,1.16,stone)
            k:box(0,y+1,z+0.96,w,0.075,0.065,iron)
            for s = -1, 1, 2 do
                k:box(s*w/2,y+0.51,z+0.48,0.085,0.97,0.96,iron)
            end
            if b.style == "estate" then
                k:box(0,y+0.49,z+0.9,w,0.81,0.12,M.iron+0x5d645e)
            else
                for j = -6,6 do k:box(j*w/12,y+0.52,z+0.96,0.04,0.96,0.04,iron) end
            end
        end
    end
end

-- Cargo moved through paired upper doors by a chain suspended under the gable.
function Details.hoist(k,b)
    local z, h = b.d/2,b.h
    k:box(0,h-0.06,z+1.12,0.23,0.22,2.77,timber)
    k:rod(0,h-1.42,z,0,h-0.12,z+1.91,0.085,iron)
    k:rod(0,h-0.12,z+2.17,0,h-1.95,z+2.17,0.029,iron)
    k:loop(0,h-2.04,z+2.17,0.099,0.16,0.023,iron,true)
    for i = 2,b.floors do
        local y = 5.46+(i-2)*3.1
        k:box(0,y,z+0.19,2.23,2.62,0.21,timber)
        Paint.face(k,0,y,z+0.304,0.067,2.62,iron)
        for t = -1, 1, 2 do
            Paint.face(k,0,y+t,z+0.306,2.24,0.104,iron)
            Paint.face(k,t*0.54,y,z+0.316,0.095,2.22,iron,t*23)
        end
    end
end

function Details.berth(k,b)
    k:box(0,-2.14,0,b.w+0.73,5.24,b.d+0.73,stone)
    if not b.berth then return end
    local z = -b.d/2
    k:box(0,-0.23,z-0.63,b.w+0.7,0.44,1.4,stone)
    for s = -1, 1, 2 do
        k:post(s*(b.w/2-0.46),-4.9,z-1.16,0.21,5.62,timber)
        k:post(s*(b.w/2-0.46),0.54,z-1.16,0.225,0.107,iron)
    end
    if k.detail > 1 then return end
    k:box(0,1.7,z-0.14,3.85,3.4,0.32,timber)
    k:box(0,3.45,z-0.41,4.52,0.17,1.25,iron)
    for i = 1, 4 do k:panel(0,i*0.73,z-0.32,3.85,0.08,iron) end
end

function Details.shed(k,b)
    k:box(0,1.46,0,b.w,2.92,b.d,b.seed%2 == 0 and M.iron+0x784c38 or timber)
    Kit.gable(k,0,0,b.w+0.28,b.d+0.31,2.91,3.46,iron,slate,true)
    if k.detail > 1 then return end
    k:box(0,1.29,b.d/2,3.33,2.58,0.15,iron)
    for i = 1, 9 do k:panel(0,i*0.26,b.d/2+0.096,3.28,0.037,iron+0x303030) end
    k:box(0,2.69,b.d/2,3.58,0.15,0.51,iron)
    if k.detail == 0 then
        Yard.hoftonne(k:at(-2.28,0,b.d/2+0.43,13))
        Yard.kartonbund(k:at(2.1,0,b.d/2+0.36,-11))
        if b.seed%2 == 0 then Yard.hofbesen(k:at(1.86,0,b.d/2+0.15,0)) end
    end
end

return Details
