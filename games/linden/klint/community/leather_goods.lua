local M = require("games.linden.scenery.materials")
local black,copper,tin = 0x1b1a20,0xc9764a,0xcfd6dd
local silver = M.lacquer+0x9aa1a9
local cloths = {
    M.wear+0x29262b, M.lacquer+0x17161b, M.lacquer+0x6b1626, M.lacquer+0x25222a, M.wear+0x5c3524, M.lacquer+0x2b3040,
}
-- Height, half width and half depth from the hem over the waist to the top edge.
local cut = {{0,0.158,0.104},{0.13,0.12,0.083},{0.25,0.15,0.108},{0.36,0.166,0.12}}
local torso = {
    {-0.06,0.15,0.098},{0.13,0.11,0.074},{0.25,0.14,0.098},{0.36,0.155,0.11},{0.46,0.165,0.1},
    {0.53,0.162,0.074},{0.57,0.09,0.058},{0.6,0.05,0.05},{0.68,0.045,0.045},
}
local Goods = {}

function Goods.cloth(i)
    return cloths[i%#cloths+1]
end

-- Upper and lower edge of a rose thorn, from its broad foot to the hooked tip.
local thorn = {{-0.4,0.27,-0.25},{-0.29,0.16,-0.11},{-0.1,0.105,-0.04},{0.14,0.075,-0.02},{0.34,0.005,-0.055},{0.5,-0.14,-0.145}}

-- A round buckle whose prong is a rose thorn.
function Goods.signet(k,x,y,z,size)
    k:loop(x,y,z,0.36*size,0.36*size,0.045*size,tin,true,24)
    local front = z+0.075*size
    for i=2,#thorn do
        local a,b = thorn[i-1],thorn[i]
        local u,v = x+a[1]*size,x+b[1]*size
        local top,low,rise,fall = y+a[2]*size,y+a[3]*size,y+b[2]*size,y+b[3]*size
        k:tri(u,low,front,v,fall,front,v,rise,front,copper)
        k:tri(u,low,front,v,rise,front,u,top,front,copper)
        k:tri(u,top,front,v,rise,front,v,rise,z,copper)
        k:tri(u,top,front,v,rise,z,u,top,z,copper)
        k:tri(u,low,z,v,fall,z,v,fall,front,copper)
        k:tri(u,low,z,v,fall,front,u,low,front,copper)
    end
    local foot = thorn[1]
    k:box(x+foot[1]*size,y+(foot[2]+foot[3])*size/2,z+0.0375*size,0.02*size,(foot[2]-foot[3])*size,0.075*size,copper)
end

-- The same signet as two bent light tubes in front of a wall.
function Goods.neon(k,x,y,z,size)
    k:loop(x,y,z,0.36*size,0.36*size,0.02,0x01dfe9f5,true,32)
    local upper,lower = {},{}
    for _,p in ipairs(thorn) do
        for _,v in ipairs({x+p[1]*size,y+p[2]*size,z+0.04}) do upper[#upper+1] = v end
        for _,v in ipairs({x+p[1]*size,y+p[3]*size,z+0.04}) do lower[#lower+1] = v end
    end
    k:cord(0.02,0x01ff8a4c,upper)
    k:cord(0.02,0x01ff8a4c,lower)
    k:rod(upper[1],upper[2],z+0.04,lower[1],lower[2],z+0.04,0.02,0x01ff8a4c,4)
end

local function facet(k,low,high,a,b,color)
    local function point(ring,angle)
        return ring[2]*math.cos(angle),ring[1],ring[3]*math.sin(angle)
    end
    local x,y,z = point(low,b)
    local u,v,w = point(high,a)
    local p,q,r = point(low,a)
    k:tri(x,y,z,p,q,r,u,v,w,color)
    p,q,r = point(high,b)
    k:tri(x,y,z,u,v,w,p,q,r,color)
end

local function turned(k,rings,color)
    local start = k.g.smooth and k.g:triangles()
    for j=1,#rings-1 do
        for n=1,12 do facet(k,rings[j],rings[j+1],(n-1)*math.pi/6,n*math.pi/6,color) end
    end
    if start then k.g:smooth(50,start) end
end

-- An empty corset with a closed lining, a busk with four clasps and a bound top edge.
function Goods.corset(k,i)
    turned(k,cut,Goods.cloth(i))
    k:oval(0,0.352,0,0.15,0.012,0.104,12,black)
    k:oval(0,0.008,0,0.142,0.012,0.09,12,black)
    if k.detail>0 then return end
    k:loop(0,0.36,0,0.166,0.12,0.007,i%2==0 and copper or tin,false,12)
    for n=0,3 do
        local y = 0.07+n*0.075
        k:box(0,y,0.088+math.abs(n-0.8)*0.011,0.042,0.016,0.016,tin)
    end
end

-- A silver tailor's bust wears a corset with two shoulder straps. Its origin is the foot of the stand.
function Goods.bust(k,height,i)
    k:post(0,0,0,0.13,0.016,tin,0.13,20)
    k:post(0,0,0,0.013,height,tin,0.013,8)
    local form = k:at(0,height,0)
    turned(form,torso,silver)
    k:oval(0,height-0.06,0,0.148,0.012,0.096,12,silver)
    k:oval(0,height+0.68,0,0.05,0.016,0.05,12,copper)
    Goods.corset(form,i)
    for s=-1,1,2 do
        form:cord(0.011,Goods.cloth(i),{
            s*0.075,0.355,0.118, s*0.082,0.46,0.1, s*0.088,0.535,0.07, s*0.088,0.582,0,
            s*0.088,0.535,-0.07, s*0.082,0.46,-0.1, s*0.075,0.355,-0.118,
        })
    end
end

-- Corsets hang face out from two copper rails.
function Goods.rack(k,width,offset)
    for s=-1,1,2 do
        k:rod(s*width/2,0,0.06,s*width/2,2.06,0.06,0.018,copper,8)
        for _,y in ipairs({1.1,2.06}) do k:rod(s*width/2,y,0.06,s*width/2,y,0.34,0.016,copper,8) end
    end
    local count = math.floor(width/0.42)
    for row,y in ipairs({1.1,2.06}) do
        k:rod(-width/2,y,0.34,width/2,y,0.34,0.016,copper,8)
        for i=1,count do
            local x = (i-(count+1)/2)*0.42
            k:rod(x,y,0.34,x,y-0.11,0.34,0.005,tin,4)
            k:rod(x-0.14,y-0.11,0.34,x+0.14,y-0.11,0.34,0.009,tin,4)
            for s=-1,1,2 do k:rod(x+s*0.12,y-0.11,0.34,x+s*0.12,y-0.2,0.34,0.005,black,4) end
            Goods.corset(k:at(x,y-0.56,0.34),i+row*2+offset)
        end
    end
end

local function ribbon(k,x,y,u,v,z,color)
    local dx,dy = u-x,v-y
    local scale = 0.014/math.sqrt(dx*dx+dy*dy)
    local a,b = -dy*scale,dx*scale
    k:tri(x-a,y-b,z,u-a,v-b,z,u+a,v+b,z,color)
    k:tri(x-a,y-b,z,u+a,v+b,z,x+a,y+b,z,color)
end

-- Two shoulder straps and two flank straps meet in one ring above a waist belt.
local function harness(k,x,y,color,metal)
    for s=-1,1,2 do
        ribbon(k,x+s*0.13,y,x+s*0.02,y-0.24,0.075,color)
        ribbon(k,x+s*0.02,y-0.28,x+s*0.17,y-0.5,0.075,color)
        k:rod(x+s*0.13,y,0.05,x+s*0.13,y,0.11,0.009,copper,6)
    end
    k:box(x,y-0.51,0.074,0.4,0.034,0.012,color)
    k:loop(x,y-0.26,0.082,0.036,0.036,0.007,metal,true,12)
    k:loop(x,y-0.51,0.084,0.027,0.023,0.005,metal,true,8)
end

function Goods.strap(k,x,y,z,length,i)
    k:box(x,y-length/2,z,0.032,length,0.012,Goods.cloth(i))
    k:loop(x,y-length-0.018,z,0.026,0.026,0.005,i%3==0 and copper or tin,true,8)
end

-- Harnesses hang above a row of single straps on a dark board.
function Goods.straps(k,width)
    k:box(0,1.55,0.03,width,2.1,0.06,M.wear+0x2e2a34)
    for s=-1,1,2 do k:box(s*width/2,1.55,0.045,0.05,2.14,0.09,black) end
    for i=-2,2 do harness(k,i*0.5,2.48,Goods.cloth(i+3),i%2==0 and copper or tin) end
    k:rod(-width/2+0.1,1.75,0.11,width/2-0.1,1.75,0.11,0.012,copper,8)
    for s=-1,1,2 do k:rod(s*(width/2-0.12),1.75,0.05,s*(width/2-0.12),1.75,0.11,0.012,copper,6) end
    local count = math.floor((width-0.4)/0.1)
    for i=0,count do Goods.strap(k,(i-count/2)*0.1,1.75,0.11,0.72+(i*5%4)*0.09,i) end
end

-- A single glove stands on its turned hand form.
function Goods.glove(k,color)
    k:post(0,0,0,0.055,0.018,copper,0.055,12)
    k:post(0,0.018,0,0.046,0.23,color,0.031,10)
    k:oval(0,0.285,0,0.042,0.055,0.02,8,color)
    for i=-1,2 do
        local u = (i-0.5)*0.021
        k:tube(u,0.32,0,u*1.35,0.408-math.abs(i-0.5)*0.012,0,0.0105,0.007,6,color)
    end
    k:tube(-0.034,0.265,0,-0.078,0.335,0.005,0.013,0.008,6,color)
end

-- A half mask for a costume ball rests on a small stand.
function Goods.mask(k,color,metal)
    k:post(0,0,0,0.05,0.014,metal,0.05,12)
    k:post(0,0.014,0,0.007,0.15,metal)
    k:box(0,0.18,0.008,0.03,0.022,0.016,color)
    for s=-1,1,2 do
        k:loop(s*0.047,0.18,0.01,0.038,0.026,0.013,color,true,12)
        k:tri(s*0.06,(s>0 and 0.165 or 0.2),0.019,s*0.125,0.235,0.002,
            s*0.06,(s>0 and 0.2 or 0.165),0.019,color)
    end
end

-- Three lit shelves hold gloves below and masks above.
function Goods.shelves(k,width)
    k:box(0,1.3,0.03,width,1.9,0.06,M.wear+0x2b2930)
    for s=-1,1,2 do k:box(s*width/2,1.3,0.22,0.05,1.9,0.44,black) end
    for row=0,3 do
        local y = 0.42+row*0.6
        k:box(0,y,0.22,width,0.04,0.44,black)
        k:box(0,y,0.445,width,0.02,0.012,copper)
    end
    if k.detail>0 then return end
    for row=0,2 do
        for i=-2,2 do
            local x,y,color = i*0.42,0.44+row*0.6,Goods.cloth(i+row*2+4)
            if row<2 then
                Goods.glove(k:at(x,y,0.26),color)
            else
                Goods.mask(k:at(x,y,0.26),color,i%2==0 and copper or tin)
            end
        end
        k:box(0,0.99+row*0.6,0.4,width-0.1,0.018,0.03,0x01ffd9b0)
    end
end

local function choker(k,x,y,z,i)
    k:post(x,y,z,0.062,0.13,M.wear+0x4b464c,0.046,12)
    k:post(x,y+0.07,z,0.0575,0.028,Goods.cloth(i),0.055,12)
    k:loop(x,y+0.066,z+0.066,0.014,0.017,0.004,i%2==0 and copper or tin,true,10)
end

-- Buckles lie in front, chokers stand behind them. The case is glazed on every side.
function Goods.vitrine(k)
    k:bevel(0,0.41,0,1.9,0.82,0.8,black,0.03)
    k:box(0,0.835,0,1.86,0.03,0.76,M.wear+0x6f3a2c)
    k:box(0,1.2,0,1.9,0.014,0.8,M.pane+0xf7fbfc)
    for s=-1,1,2 do
        k:box(s*0.943,1.02,0,0.014,0.36,0.8,M.pane+0xe6efee)
        k:box(0,1.02,s*0.393,1.9,0.36,0.014,M.pane+0xe6efee)
        k:box(0,0.86,s*0.4,1.92,0.02,0.02,copper)
        for t=-1,1,2 do k:box(s*0.945,1.03,t*0.395,0.022,0.37,0.022,copper) end
    end
    if k.detail>0 then return end
    for i=-3,3 do
        choker(k,i*0.25,0.85,-0.2,i+3)
        for row=0,1 do
            local x,z = i*0.25,0.06+row*0.17
            local metal = (i+row)%2==0 and copper or tin
            k:loop(x,0.857,z,0.045,0.035+row*0.01,0.007,metal,false,row==0 and 4 or 14)
            k:rod(x-0.045,0.864,z,x+0.047,0.864,z,0.005,metal,4)
        end
    end
end

return Goods
