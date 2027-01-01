local M = require("games.linden.scenery.materials")
local Bund = require("games.linden.klint.freight.bund")
local Loading = require("games.linden.klint.freight.loading")
local Refinery = {platform={x=-5.4,z=12.4}}
local iron, tin = M.iron+0x4a4b45, M.iron+0xa19b88
local rust, accent = M.iron+0x813e2e, M.iron+0xba7926
local sin, cos, pi = math.sin, math.cos, math.pi

-- Overlap two diagonal and two straight boxes for each octagonal foundation.
function Refinery.populate(cell, x, z, height)
    Loading.populate(cell,x+Refinery.platform.x,z+Refinery.platform.z)
    for _, dx in ipairs({-10,6}) do
        Bund.populate(cell,x+dx,z,dx < 0 and -1 or 1)
        for i = 0, 3 do
            local a = i*pi/4
            cell.solids[#cell.solids+1] = {
                x=x+dx,z=z,w=5.28,d=12.8,h=dx < 0 and height or height-3,cos=cos(a),sin=sin(a),
            }
        end
    end
    for _, dx in ipairs({-14,0,10}) do
        for side = -1, 1, 2 do
            cell.solids[#cell.solids+1] = {x=x+dx,z=z+side*11,w=0.46,d=0.46,h=4.7}
        end
    end
    for side = -1, 1, 2 do
        cell.solids[#cell.solids+1] = {x=x-2,y=4.7,z=z+side*11,w=28,d=2.84,h=0.89,volume=true}
    end
end

local function ladder(k,h)
    for side = -1, 1, 2 do k:post(side*0.36,0.42,6.16, 0.058,h+0.74,accent) end
    for i = 1, math.floor(h*3) do k:rod(-0.4,i/3,6.16, 0.4,i/3,6.16, 0.034,iron) end
    for y = 2,h,2 do k:loop(0,y,6.16, 0.48,0.58,0.036,accent) end
    for i = -1, 1 do k:post(i*0.34,2,6.74-math.abs(i)*0.18, 0.022,h-2,iron) end
end

local function tank(k, h, color)
    local sides = k.detail < 2 and 28 or 14
    k:post(0,0,0, 6.43,0.48,M.concrete+0x68665d,6.35,sides)
    k:post(0,0.41,0, 5.94,h-0.41,color,5.94,sides)
    k:post(0,h-2.27,0, 6,1.22,rust,6,sides)
    k:post(0,h,0, 6.15,1.26,iron,1.77,sides)
    k:post(0,h+1.23,0, 0.82,1.02,iron,0.79)
    if k.detail > 1 then return end
    for y = 1.3,h,2.4 do k:post(0,y,0, 5.99,0.11,iron,5.99,sides) end
    k:loop(0,h+1,0, 5.85,5.85,0.06,accent,false,24)
    for i = 1, 24 do
        local a = i*pi/12
        k:post(5.85*sin(a),h,5.85*cos(a), 0.042,1,iron)
    end
    k:cord(0.216,iron,{-3,1,4.6, -3,1,5.75, -3,4.52,5.75, -3,5.13,6.36, -3,5.13,10.03})
    if k.detail == 0 then ladder(k,h) end
end

-- Two raised pipe racks link the tank pairs. Insulated mains carry exposed flange rings.
function Refinery.draw(k,h)
    tank(k:at(-10,0,0),h, tin)
    tank(k:at(6,0,0),h-3, M.iron+0x74776c)
    Loading.draw(k:at(Refinery.platform.x,0,Refinery.platform.z))
    Bund.draw(k:at(-10,0,0),-1)
    Bund.draw(k:at(6,0,0),1)
    for s = -1, 1, 2 do
        local rack = k:at(0,0,s*11)
        for _, x in ipairs({-14,0,10}) do
            rack:box(x,2.35,0, 0.46,4.7,0.46,iron)
            rack:box(x,4.65,0, 0.44,0.38,3.2,iron)
            if k.detail < 2 then
                rack:box(x,0.93,0, 0.48,1.79,0.48,accent)
                rack:box(x,1.29,0, 0.49,0.36,0.49,iron)
            end
        end
        for j = -1, 1 do
            local color = j == 0 and rust or tin
            rack:rod(-16,5.18,j, 12,5.18,j, 0.36,color,8)
            if k.detail < 2 then
                for x = -15, 11, 6 do rack:rod(x,5.18,j, x+0.17,5.18,j, 0.41,iron,8) end
            end
        end
    end
end

return Refinery
