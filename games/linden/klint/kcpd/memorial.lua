local Site = require("games.linden.klint.kcpd.site")
local M = require("games.linden.scenery.materials")
local grass,stone = M.grass+0x69814a,M.concrete+0xb3aa94
local basalt,brass = M.concrete+0x414647,M.lacquer+0xb09059
local lamp = 0x18ffe0ab

local function pedestal(b)
    b:post(0,0.036,62,7.44,0.031,stone,nil,64)
    b:post(0,0.068,62,6.52,0.01,basalt,nil,64)
    b:post(0,0.079,62,6.28,0.01,stone,nil,64)
    b:post(0,0.09,62,4.55,0.18,basalt,nil,48)
    b:post(0,0.27,62,3.98,0.19,stone,nil,48)
    b:post(0,0.46,62,3.21,0.17,basalt,nil,48)
    b:wall(0,1.22,62,1.99,1.23,1.99,basalt)
    b:solid(0,0.29,62,3.67,0.58,3.67)
    b:box(0,1.84,62,2.1,0.059,2.1,brass)
    b:box(0,1.95,62,2.19,0.17,2.19,basalt)
    b:prop("kcpd_watch",0,62,0,2.035)
    for s=-1,1,2 do
        local yaw = s<0 and 180 or 0
        b:box(0,1.22,62+s,1.66,0.74,0.034,brass)
        b:box(0,1.22,62+s*1.024,1.59,0.67,0.018,0x1d3435)
        b:sign("THE WATCH",0,1.3,62+s*1.045,0.148,yaw,0xffdda1)
        b:sign("K C P D",0,1.069,62+s*1.045,0.086,yaw,0xe6bf7d)
        for t=-1,1,2 do
            local x,z = s*1.77,62+t*1.81
            b:post(x,0.08,z,0.31,0.085,basalt,nil,16)
            b:post(x,0.165,z,0.23,0.025,lamp,nil,16)
            b:lamp(x,0.54,z,5.75,0xffe6c1,1.23)
        end
    end
end

local function bed(b,x,z,side)
    for i=-1,1 do
        local roses = i==0 and "inselgut_rosen_rosa" or "inselgut_rosen_rot"
        b:prop(roses,x+i*2.41,z,side*90-90,0.029)
    end
end

local function bollard(b,x,z)
    b:post(x,0.03,z,0.23,0.73,basalt,nil,16)
    b:post(x,0.76,z,0.212,0.108,lamp,nil,16)
    b:post(x,0.868,z,0.232,0.052,brass,nil,16)
    b:solid(x,0.47,z,0.24,0.92,0.24)
    b:lamp(x,0.94,z,4.85,0xffdeae,0.89)
end

-- Keep the transverse paths flush across the roof of the parking deck.
local Memorial = {}
local lime = require("games.linden.scenery.nature.species").lime
local trees = {}
function Memorial.build(b)
    trees = {}
    for s=-1,1,2 do
        for _,x in ipairs({-7.7,7.7,21.6,35.6,49.6}) do
            local z = 62+s*6.13
            local seed = math.floor(x*7+z*13)
            trees[#trees+1] = {x=x,z=z,h=7+seed%4,yaw=seed%37,variant=lime.first+seed%lime.count}
            b:solid(x,1.76,z,0.41,3.54,0.41)
            b:post(x,0.026,z,1.76,0.044,M.soil+0x514536,nil,20)
            b:prop("bank",x,62+s*1.98,s>0 and 180 or 0,0.03)
            b:prop("wald_blumen",x-1.18,z+s*0.68,9,0.03)
            b:prop("wald_blumen",x+1.22,z-s*0.72,193,0.03)
            bollard(b,x+2.68,62+s*1.91)
        end
        for _,x in ipairs({-13.1,14.6,28.6,42.6}) do
            bed(b,x,62+s*3.1,s)
            for i=x<0 and -1 or -2,2 do b:prop("eigenheim_heidehecke",x+i*2.46,62+s*9.68,0,0.05) end
        end
        for _,x in ipairs({-4.58,4.58}) do
            for i=0,3 do b:prop("wald_blumen",x,62+s*(4.42+i*1.54),90,0.02) end
            bollard(b,x,62+s*3.05)
        end
    end
    pedestal(b)
end

-- The paths lie on top of the grass. Each half belongs to its own 48 m tile. The opposite tile can be culled behind
-- the camera.
function Memorial.draw(g,cell,detail)
    if detail>2 or cell.z~=12048 then return end
    local lot = Site.garden
    local left = math.max(cell.x-24,Site.x+lot.left)
    local right = math.min(cell.x+24,Site.x+lot.right)
    local x,z = (left+right)/2-cell.x,Site.z+(lot.front+lot.back)/2-cell.z
    local width,depth = right-left,lot.back-lot.front
    g:box(x,0.005,z,width,0.048,depth,grass)
    g:box(x,0.0345,z,width,0.011,2.78,stone)
    if left<=Site.x and Site.x<right then
        g:box(Site.x-cell.x,0.03775,z,2.96,0.0175,depth,stone)
    end
    local model = require("games.linden.scenery.nature.trees")
    for _,tree in ipairs(trees) do
        local x,z = Site.x+tree.x-cell.x,Site.z+tree.z-cell.z
        if math.abs(x)<24 and math.abs(z)<24 then model.broadleaf(g,x,0.04,z,tree,detail) end
    end
end

return Memorial
