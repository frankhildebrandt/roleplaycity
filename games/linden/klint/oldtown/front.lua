local Details = require("games.linden.klint.oldtown.details")
local Wall = require("games.linden.scenery.buildings.wall")
local M = require("games.linden.scenery.materials")
local Shops = require("games.linden.klint.oldtown.shops")
local Paint = require("games.linden.scenery.traces.paint")
local stone, iron = M.exterior(M.concrete)+0x857a69, M.iron+0x303739
local rust = M.iron+0x784c38
local brick, plaster = M.exterior(M.brick), M.exterior(M.plaster)
local cladding = {
    quay = {M.salt+0x834c38, M.salt+0x6a483d, M.exterior(M.planks)+0x675d53},
    loft = {brick+0x603c35, brick+0x95583a, brick+0x7b4b42, plaster+0x827567},
    tenement = {brick+0x66392e, brick+0x8e5839, plaster+0x817c70},
    luxury = {brick+0x745143, plaster+0xaca08d, plaster+0xb8a38b},
    estate = {brick+0x65443c, plaster+0x847e73, stone},
}

local function ground(k,b)
    local z = b.d/2
    if b.shop then return Shops.draw(k,b) end
    local freight = b.style == "loft" or b.style == "quay"
    local w = freight and 3.86 or 1.63
    k:box(0,1.58,z,w+0.38,3.16,0.27,freight and iron or stone)
    k:panel(0,1.46,z+0.146,w,2.92,freight and rust or iron)
    k:panel(0,2.14,z+0.17,w-0.22,0.73,M.glass+0x39464d)
    k:box(0,3.22,z+0.25,w+0.76,0.19,0.96,iron)
    k:box(0,1.52,z+0.2,0.07,3.04,0.096,iron)
    for s = -1, 1, 2 do
        local x = s*(b.w+w)/4
        local span = (b.w-w)/2-1.11
        k:panel(x,1.87,z+0.032,span,2.23,iron)
        k:panel(x,1.87,z+0.067,span-0.2,2.01,M.glass+0x3e4c56)
        k:box(x,0.71,z,span+0.21,0.15,0.32,stone)
        k:panel(x,1.87,z+0.09,0.085,2.23,iron)
        k:box(s*(b.w/2-0.54),b.h/2,z,0.12,b.h,0.12,iron)
        if k.detail == 0 then
            k:box(0.13*s,1.18,z+0.23,0.047,0.34,0.085,0xc0ad81)
            k:panel(x,2.32,z+0.092,span,0.073,iron)
        end
    end
end

local function elevation(k,b,color,span,z,side)
    local wall = Wall.new(k,span,z,color,side)
    local n = math.max(2,math.floor(span/(k.detail < 2 and 2.8 or 4.7)))
    local step = span/n
    local width = step*(b.style=="loft" and 0.73 or 0.55)
    local first = not side and z > 0 and k.detail < 2 and 2 or 1
    for i = first,b.floors do
        local y = i == 1 and 1.97 or 5.52+(i-2)*3.1
        wall:row(y,1.89,n,step,width,function(_,col)
            return ((b.seed+i*11+col*5)%9 < 2 and M.lit or M.glass)+0x384950
        end)
        local front = not side and z>0
        if k.detail == 0 or (k.detail == 1 and front) then
            local s = z>0 and 1 or -1
            for j = 1,n do
                local x = (j-(n+1)/2)*step
                if side then
                    k:panel(z+s*0.049,y,x,0.068,1.89,iron,true)
                    k:panel(z+s*0.06,y+0.33,x,width,0.063,iron,true)
                else
                    k:panel(x,y,z+s*0.049,0.068,1.89,iron)
                    k:panel(x,y+0.33,z+s*0.06,width,0.063,iron)
                    k:box(x,y-1.02,z+s*0.078,width+0.37,0.14,0.32,stone)
                    k:panel(x,y+1.05,z+s*0.09,width+0.31,0.16,stone)
                end
            end
        end
    end
    wall:fill(b.h)
end

return function(k,b)
    if b.shed then return Details.shed(k,b) end
    local palette = cladding[b.style]
    local color = palette[b.seed%#palette+1]
    for s = -1,1,2 do
        elevation(k,b,color,b.w,s*b.d/2,false)
        elevation(k,b,color,b.d,s*b.w/2,true)
    end
    Details.roof(k,b,color)
    if b.wharf then Details.berth(k,b) end
    if k.detail > 1 then return end
    if b.style == "luxury" or b.style == "estate" then Details.balcony(k,b) end
    if b.style == "quay" and b.seed%3 ~= 0 and not b.shop then Details.hoist(k,b) end
    k:box(0,3.86,0,b.w+0.17,0.14,b.d+0.17,stone)
    k:box(0,0.15,0,b.w+0.13,0.58,b.d+0.13,stone)
    Paint.sheet(k,0,0.018,b.d/2+0.64,b.w+0.42,1.8,M.flags+0x726f68)
    ground(k,b)
end
