local M = require("games.linden.scenery.materials")
local plum,brass,cream = 0x3b1f33,0xc3a36a,0xf5eadc
local shades = {0xf4efe4,0xe7c3b6,0x33333c,0x7f2f3f,0x8fa79a,0x35506b,0xc98f7c,0xb9a9ce}
local Goods = {}

local function shade(i)
    return shades[i%#shades+1]
end

-- Seen from the front, hanging cloth is a row of narrow edges below its hangers.
function Goods.rail(k,width,y,kind,offset)
    local long = kind=="gowns"
    local h,d = long and 0.86 or 0.27,long and 0.4 or 0.31
    k:rod(-width/2,y,0.3,width/2,y,0.3,0.016,brass,8)
    for s=-1,1,2 do k:rod(s*width/2,y,0,s*width/2,y,0.3,0.014,brass,6) end
    local count = math.floor(width/0.092)
    for i=0,count-1 do
        local x = (i-(count-1)/2)*0.092
        local drop = h-(i*7%3)*0.03
        k:rod(x,y+0.016,0.3,x,y-0.075,0.3,0.006,brass,3)
        k:rod(x,y-0.075,0.3-d*0.46,x,y-0.075,0.3+d*0.46,0.009,brass,3)
        k:bevel(x,y-0.09-drop/2,0.3,0.05,drop,d,shade(math.floor(i/3)+offset),0.018)
    end
end

-- Folded briefs lie in three rows. Each stack holds one colour.
local function folded(k,columns,rows,y,offset)
    for i=1,columns do
        for j=1,rows do
            local x,z = (i-(columns+1)/2)*0.24,(j-(rows+1)/2)*0.25
            local color = shade(i+j*3+offset)
            for n=0,1+(i*j+offset)%3 do
                k:bevel(x,y+0.02+n*0.038,z,0.19-n*0.006,0.034,0.17,color,0.012)
            end
        end
    end
end

function Goods.stand(b,x,z)
    b:solid(x,0.42,z,2.3,0.84,1.1)
end

function Goods.table(k,offset)
    k:bevel(0,0.8,0,2.3,0.07,1.1,cream,0.02)
    k:bevel(0,0.36,0,1.96,0.05,0.86,plum,0.015)
    for s=-1,1,2 do
        for t=-1,1,2 do k:rod(s*1.05,0,t*0.46,s*1.05,0.78,t*0.46,0.022,brass,6) end
    end
    folded(k,8,3,0.835,offset)
    folded(k:at(0,0,0.02),7,2,0.385,offset+4)
end

local function trays(k,offset)
    for row=0,4 do
        k:bevel(0,0.32+row*0.38,0.27,2.3,0.035,0.46,cream,0.01)
        for i=-4,4 do
            local color = shade(math.floor((i+4)/3)+row*2+offset)
            for s=-1,1,2 do k:oval(i*0.24+s*0.052,0.38+row*0.38,0.3,0.05,0.042,0.065,6,color) end
            k:bevel(i*0.24,0.36+row*0.38,0.26,0.2,0.03,0.1,color,0.01)
        end
    end
end

-- One wall bay: a plum frame around rails or shallow trays, with its own light strip.
function Goods.wall(k,kind,offset)
    k:box(0,1.21,0.03,2.38,2.42,0.06,M.plaster+0xe6cfc4)
    for s=-1,1,2 do k:box(s*1.22,1.22,0.28,0.06,2.44,0.52,plum) end
    k:box(0,2.42,0.28,2.5,0.06,0.52,plum)
    k:box(0,0.07,0.28,2.38,0.14,0.5,plum)
    k:box(0,2.37,0.44,2.3,0.03,0.05,0x01fff0dc)
    if kind=="trays" then return trays(k,offset) end
    if kind=="gowns" then
        Goods.rail(k,2.3,2.12,kind,offset)
        return folded(k:at(0,0,0.28),8,1,0.14,offset)
    end
    for i=0,3 do Goods.rail(k,2.3,2.16-i*0.5,kind,offset+i*2) end
end

return Goods
