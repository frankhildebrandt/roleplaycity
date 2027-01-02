local M = require("games.linden.scenery.materials")
local coat = require("games.linden.klint.furniture.coat")
local Cloakroom = {}
local steel,zinc = M.iron+0x3a3a46,M.iron+0x8a8f96
local cage = {left=3.92,right=6.94,z=-4.44,h=2.3}
local rail = {y=1.78,radius=0.017,left=4.2,right=6.05,z=-4.12}
local cloth = {0x23252c,0x3b4a3c,0x52313a,0x1b1d22,0x5b5140}
local tape = 0xb8b2a0

function Cloakroom.solids(solid)
    solid((cage.left+cage.right)/2,cage.z,cage.right-cage.left,0.07,cage.h)
    solid((rail.left+rail.right)/2,rail.z,rail.right-rail.left,0.42,1.8)
end

-- Welded mesh in an angle-iron frame keeps the coats apart from the dance floor.
local function mesh(k)
    local w,x = cage.right-cage.left,(cage.left+cage.right)/2
    for s=-1,1,2 do
        k:box(x+s*(w/2-0.02),cage.h/2,cage.z,0.04,cage.h,0.04,steel)
        k:box(x,s<0 and 0.07 or cage.h,cage.z,w,0.04,0.04,steel)
    end
    k:box(x,cage.h/2,cage.z,0.04,cage.h,0.04,steel)
    if k.detail>0 then return end
    local across,up = math.floor(w/0.1),math.floor(cage.h/0.1)
    for i=1,across do k:rod(cage.left+i*w/across,0.08,cage.z,cage.left+i*w/across,cage.h,cage.z,0.0028,zinc,3) end
    for i=1,up do k:rod(cage.left,0.05+i*0.1,cage.z+0.005,cage.right,0.05+i*0.1,cage.z+0.005,0.0028,zinc,3) end
end

-- Winter coats in loose groups, each with a paper number on the hanger.
function Cloakroom.draw(k)
    mesh(k)
    k:rod(rail.left,rail.y,rail.z,rail.right,rail.y,rail.z,rail.radius,zinc,8)
    for s=-1,1,2 do
        local x = s<0 and rail.left or rail.right
        k:post(x,0.02,rail.z,0.02,rail.y,steel,nil,8)
        k:box(x,0.03,rail.z,0.05,0.04,0.42,steel)
    end
    if k.detail>0 then
        k:box((rail.left+rail.right)/2,1.15,rail.z,1.5,1.05,0.36,M.wool+cloth[1])
        return
    end
    for i,x in ipairs({4.38,4.56,4.7,5.14,5.3,5.76}) do
        coat(k:at(x,0,rail.z,86+i*13%11),cloth[i%#cloth+1],i*5+2,rail)
        k:box(x+0.012,1.66,rail.z+0.23,0.002,0.05,0.07,tape)
    end
end

return Cloakroom
