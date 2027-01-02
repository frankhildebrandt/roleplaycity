local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.oldtown.masonry")
local Rooms = require("games.linden.klint.window_rooms")
local Paint = require("games.linden.scenery.traces.paint")
local Yard = require("games.linden.scenery.traces.models.yard")
local Kit = require("games.linden.scenery.buildings.kit")
local Oldtown = require("games.linden.klint.rooftops.oldtown")
local Slopes = require("games.linden.scenery.rooftops.slopes")
local stone, iron = M.exterior(M.concrete)+0x857a69, M.iron+0x303739
local timber, slate = M.exterior(M.planks)+0x655245, M.roof+0x40464b
local Details = {}

-- Louvre the two exposed ends of the roof, including roofs turned through ninety degrees.
local function gable(k,b,p,side)
    local half = (side and b.d or b.w)/2+0.14
    local z = (side and b.w or b.d)/2+0.17
    local run = math.sqrt(half^2+2.7^2)
    local angle = math.deg(math.atan2(2.7,half))
    for i=0,1 do
        local face = k:at(0,b.h,0,i*180+(side and 90 or 0))
        for s=-1,1,2 do
            Paint.face(face,s*half/2,1.31,z,run,0.22,p.trim,-s*angle)
        end
        Paint.face(face,0,1.21,z,1.84,1.27,p.trim)
        Paint.face(face,0,1.21,z+0.018,1.52,1.01,iron)
        if k.detail==0 then
            for j=-2,2 do Paint.face(face,0,1.21+j*0.18,z+0.046,1.51,0.072,0x64645b) end
        end
    end
end

-- Timber tanks stand on four steel posts well behind the cornice.
local function tank(k,w,h,d)
    local x,z = -w*0.21,d*0.14
    k:post(x,h+1.49,z,1.52,3.18,timber,1.52,12)
    k:post(x,h+4.67,z,1.68,0.84,slate,0.05,12)
    k:box(x,h+1.39,z,3.16,0.21,3.16,iron)
    for i=-1,1,2 do
        for j=-1,1,2 do k:box(x+i,h+0.71,z+j,0.14,1.4,0.14,iron) end
    end
    if k.detail>1 then return end
    for i=0,3 do k:post(x,h+1.78+i*0.88,z,1.56,0.083,iron,1.56,12) end
end

function Details.bay(k,b,p)
    local z = b.d/2
    local x,w = Masonry.bay(b)
    for i=2,b.floors do
        local y = 5.5+(i-2)*3.1
        k:box(x,y,z+0.37,w,3.1,0.81,p.pier)
        k:box(x,y-1.42,z+0.45,w+0.28,0.21,1,p.trim)
        for j=-1,1 do
            local u = x+w*j*0.3
            Paint.face(k,u,y,z+0.79,w*0.27,2.18,iron)
            k:panel(u,y,z+0.808,w*0.27-0.13,2.02,Rooms.tint(Rooms.plan(b),b.seed+i*3+j))
            Paint.face(k,u,y+0.28,z+0.83,w*0.27,0.087,p.frame)
        end
    end
    k:box(x,b.h,z+0.45,w+0.36,0.37,1.14,slate)
end

function Details.roof(k,b,color,p)
    local w,h,d = b.w,b.h,b.d
    if p.roof=="hip" then
        Kit.spire(k,w+0.28,d+0.28,h,h+3.36,M.roof+0x465854)
        k:box(0,h-0.09,0,w+0.42,0.22,d+0.42,stone)
    elseif p.roof=="steps" then
        Paint.sheet(k,0,h,0,w,d,slate)
        if k.detail<3 then
            k:box(0,h+0.21,0,w+0.52,0.47,d+0.52,p.trim)
            k:box(0,h+0.88,d/2-0.18,w*0.65,0.89,0.62,color)
            k:box(0,h+1.36,d/2-0.2,w*0.68,0.18,0.91,p.trim)
            k:box(0,h+1.28,d/2-0.16,w*0.31,1.16,0.72,color)
        end
        Oldtown.stepped(k,b,color,p)
    elseif p.roof=="gable" or p.roof=="ridge" then
        local side = p.roof=="ridge"
        Kit.gable(k,0,0,w+0.27,d+0.28,h,h+2.7,color,slate,side)
        if k.detail<2 then gable(k,b,p,side) end
        Slopes.draw(k,w+0.27,d+0.28,h,h+2.7,side,b.seed)
    else
        k:box(0,h,0,w+0.28,0.36,d+0.28,slate)
        if p.fixture=="tank" then tank(k,w,h,d) end
        Oldtown.flat(k,b,color,p)
    end
    k:box(w/4,h+0.96,-d/4,0.89,3.22,1.13,color)
    if k.detail > 2 then return end
    k:box(0,h-0.15,0,w+0.69,0.32,d+0.69,p.trim)
    if k.detail > 1 then return end
    k:box(w/4,h+2.63,-d/4,1.07,0.19,1.32,iron)
end

-- Alternating stair flights face the open yard. Folded rails keep the ground passage clear. From afar the posts are left
-- out.
function Details.escape(k,b,z)
    local depth = 0.94
    local face = k:at(0,0,z+depth)
    for i=2,b.floors do
        local y = 4.24+(i-2)*3.1
        local s = i%2==0 and 1 or -1
        face:box(0,y,-depth/2,4.52,0.12,depth,iron)
        Paint.face(face,0,y+1,0,4.5,0.091,iron)
        for j=-4,k.detail<2 and 4 or -5 do Paint.face(face,j*0.55,y+0.49,0,0.067,1,iron) end
        if i<b.floors then
            Paint.face(face,0,y+1.55,-0.21,4.49,0.18,iron,44*s)
            Paint.face(face,0,y+2.48,-0.21,4.49,0.071,iron,44*s)
            if k.detail==0 then
                for j=-6,6 do Paint.face(face,s*j*0.24,y+1.55+j*0.233,-0.13,0.31,0.081,iron) end
            end
        end
    end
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
            elseif k.detail==0 then
                for j = -6,6 do k:box(j*w/12,y+0.52,z+0.96,0.04,0.96,0.04,iron) end
            else
                for j=-3,3 do Paint.face(k,j*w/6,y+0.52,z+0.96,0.069,0.96,iron) end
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
    if k.detail==0 then k:loop(0,h-2.04,z+2.17,0.099,0.16,0.023,iron,true) end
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
