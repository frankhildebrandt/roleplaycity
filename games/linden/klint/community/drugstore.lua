local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local Goods = require("games.linden.klint.community.drugstore_goods")
local plum,tansy,cream = 0x472443,0xf5cb45,0xf3e9d8
local marble,steel,oak = M.concrete+0xe8e2d8,M.lacquer+0xaeb6b8,M.planks+0x7a5238
local Drugstore = {shop=true,skin=M.exterior(M.concrete)+0xbdb8ab,stone=M.concrete+0xd6d2c6,trim=plum,floor=M.concrete+0xd8ccb6}
local gondolas = {2,4.6}
local bar,back = {x=-4.7,z=-5.4,w=0.62,h=0.8,d=5.2},{x=-7.08,z=-5.4,w=0.6,h=0.94,d=5.2}
local till = {x=5,z=-8.3,w=4.8,h=1.02,d=0.7}

-- The prescription counter closes off the right rear corner. Staff walk round its open end.
function Drugstore.fit(b)
    Shop.front(b,"Tansy Drugs",tansy,false)
    b:light(-6.9,2.35,0.75,3.2,0xffe2b0,0.7)
    for _,p in ipairs({bar,back,till}) do b:wall(p.x,p.h/2,p.z,p.w,p.h,p.d,p==till and plum or cream) end
    for _,x in ipairs(gondolas) do b:wall(x,0.73,-4,0.12,1.46,3.4,cream) b:solid(x,0.73,-4,0.84,1.46,3.4) end
    b:solid(7.16,1.1,-3.5,0.5,2.2,3.4)
    b:solid(5,1.3,-10.32,4.7,2.6,0.4)
    for s=-1,1,2 do b:solid(s*4.4,0.2,-0.62,3.6,0.4,0.7) end
    for i=0,3 do b:prop("kneipe_barhocker",-3.95,-3.55-i*1.22,-90) end
    b:prop("klint_kasse",4,-8.34,0,1.075)
    b:prop("mode_salon_kartenleser",4.48,-8.12,-8,1.075)
    b:prop("baudi_markt_siebtraeger",-7.01,-7.3,90,0.985)
    b:prop("friseur_wartebank",6.93,-6.55,-90)
    b:solid(-2.75,0.8,-10.12,0.5,1.6,0.7)
    b:prop("krankenhaus_gruenpflanze",-6.9,-10)
end

-- The signet: one capsule in two colours, leaning to the right.
local function capsule(k,x,y,z,size,top,bottom)
    local a,r = 0.27*size,0.17*size
    k:rod(x,y,z,x+a,y+a,z,r,top,16)
    k:rod(x,y,z,x-a,y-a,z,r,bottom,16)
    k:oval(x+a,y+a,z,r,r,r,16,top)
    k:oval(x-a,y-a,z,r,r,r,16,bottom)
end

-- Drug stores once announced themselves with coloured water in tall show globes.
local function globe(k,x,color)
    k:post(x,0.4,-0.62,0.15,0.05,tansy,0.06,14)
    k:post(x,0.45,-0.62,0.035,0.2,tansy)
    k:oval(x,0.9,-0.62,0.24,0.27,0.24,18,color)
    k:post(x,1.13,-0.62,0.07,0.2,color,0.05,12)
    k:oval(x,1.42,-0.62,0.1,0.13,0.1,12,tansy)
end

local function windows(k)
    for s=-1,1,2 do k:box(s*4.4,0.2,-0.62,3.6,0.4,0.7,oak) end
    globe(k,-5.5,0xb8402f)
    globe(k,-4.4,0x2f7f8a)
    globe(k,-3.3,0xd08a24)
    for row=0,2 do
        for i=0,3-row do
            local u,y = 3+i*0.3+row*0.15,0.5+row*0.2
            k:box(u,y,-0.6,0.28,0.19,0.2,(i+row)%2==0 and cream or tansy)
            k:box(u,y,-0.497,0.28,0.05,0.008,plum)
        end
    end
    k:box(5.4,0.43,-0.62,0.9,0.06,0.5,plum)
    capsule(k,5.4,0.98,-0.62,1.15,0x01000000+tansy,0x01fff0dc)
end

local function checks(k)
    for i=-9,9 do
        for j=0,13 do
            local x,z = i*0.78,-0.5-j*0.78
            if (i+j)%2==0 and z>-10.3 then k:box(x,0.003,z,0.78,0.006,0.78,plum) end
        end
    end
end

-- Cups, straws and two chrome taps stand on the marble. Local +Z is the side with the stools.
local function fountain(k)
    local w = bar.d
    k:box(0,0.83,0,w+0.1,0.06,bar.w+0.16,marble)
    k:box(0,0.79,0.385,w+0.1,0.03,0.02,steel)
    k:box(0,0.07,0.32,w,0.14,0.02,plum)
    for i=-16,16 do k:box(i*0.158,0.46,0.318,0.05,0.56,0.016,i%4==0 and tansy or plum) end
    k:rod(-w/2,0.2,0.48,w/2,0.2,0.48,0.022,steel,8)
    for i=-2,2 do k:rod(i*1.2,0.2,0.3,i*1.2,0.2,0.48,0.015,steel) end
    for _,u in ipairs({-0.35,0.35}) do
        k:post(u,0.86,-0.14,0.07,0.04,steel,nil,12)
        k:cord(0.024,steel,{u,0.88,-0.14, u,1.2,-0.14, u,1.29,-0.08, u,1.27,0.01, u,1.2,0.03})
        k:oval(u,1.32,-0.14,0.045,0.045,0.045,10,u<0 and tansy or 0xb8402f)
    end
    for i,u in ipairs({-1.9,-1.05,1.3,2.1}) do Goods.sundae(k:at(u,0.86,0.06,i*20),i) end
    for s=-1,1,2 do
        k:post(s*0.75,0.86,-0.1,0.05,0.13,steel,nil,10)
        for i=-1,1 do k:rod(s*0.75+i*0.02,0.95,-0.1,s*0.75+i*0.05,1.17,-0.1+i*0.02,0.006,i==0 and tansy or cream) end
    end
end

-- A mirror doubles the glasses on the back bar. The lowest shelf ends before the coffee machine.
local function backbar(k)
    local w = back.d
    k:box(0,0.96,0,w+0.06,0.05,back.w+0.06,marble)
    for i=-3,3 do k:box(i*0.73,0.47,0.306,0.68,0.76,0.02,i%2==0 and plum or cream) end
    k:box(0,1.86,-0.25,w,1.74,0.05,plum)
    k:box(0,1.9,-0.215,w-0.2,1.46,0.02,M.glass+0xa9bfc2)
    for i,y in ipairs({1.42,1.86,2.3}) do
        local last = i==1 and 6 or 11
        k:box((last-11)*0.1025,y,-0.1,w-0.3+(last-11)*0.205,0.025,0.22,steel)
        for j=-11,last do
            if i==2 and j%2==0 then Goods.bottle(k,j*0.205,y+0.013,-0.1,j)
            elseif i~=2 then k:post(j*0.205,y+0.013,-0.1,0.032,0.13,0xdfeaea,0.045,8) end
        end
    end
    k:box(0,2.78,-0.18,w+0.1,0.12,0.2,tansy)
end

-- Amber jars and paper bags wait behind the counter under the lit signet.
local function dispensary(k)
    k:box(till.x,1.05,till.z,till.w+0.1,0.05,till.d+0.1,marble)
    k:box(till.x,0.07,till.z+0.36,till.w,0.14,0.02,0x2b1628)
    for i=-6,6 do k:box(till.x+i*0.36,0.55,till.z+0.356,0.3,0.72,0.016,i%2==0 and 0x5a3155 or 0x532c4e) end
    k:box(till.x,0.96,till.z+0.36,till.w,0.03,0.02,tansy)
    k:box(6.2,1.42,till.z+0.3,2.3,0.66,0.02,M.pane+0xeef6f4)
    for _,x in ipairs({5.04,7.36}) do k:box(x,1.42,till.z+0.3,0.04,0.7,0.05,steel) end
    for i=0,2 do Goods.bag(k:at(5.5+i*0.5,1.075,till.z-0.02,i*13-10)) end
    local wall = k:at(5,0,-10.3)
    Goods.rack(wall,4.7,{0.3,0.72,1.14,1.56,1.98},2.3,plum,"medicine")
    wall:box(0,2.72,0.05,4.7,0.72,0.3,plum)
    wall:box(0,2.38,0.2,4.68,0.03,0.03,0x01ffe6b0)
    capsule(wall,0,2.72,0.24,0.8,0x01000000+tansy,0x01fff0dc)
end

-- The penny scale: platform, column and a round dial.
local function scale(k)
    k:box(0,0.06,0.05,0.44,0.12,0.56,plum)
    k:box(0,0.125,0.1,0.36,0.012,0.4,steel)
    k:box(0,0.7,-0.2,0.14,1.2,0.12,cream)
    k:rod(0,1.42,-0.25,0,1.42,-0.08,0.23,plum,20)
    k:rod(0,1.42,-0.08,0,1.42,-0.065,0.2,cream,20)
    k:rod(0,1.42,-0.06,0.08,1.55,-0.06,0.008,0xb8402f)
    k:box(0,1.02,-0.13,0.1,0.14,0.03,tansy)
end

function Drugstore.draw(k)
    capsule(k,-3.75,3.55,0.32,0.78,tansy,cream)
    windows(k)
    if k.detail==0 then checks(k) end
    fountain(k:at(bar.x,0,bar.z,90))
    backbar(k:at(back.x,0,back.z,90))
    dispensary(k)
    for n,x in ipairs(gondolas) do
        for s=-1,1,2 do Goods.rack(k:at(x+s*0.24,0,-4,s*90),3.4,{0.14,0.47,0.8,1.13},1.46,plum,n*s) end
        k:box(x,1.49,-4,0.3,0.05,3.44,tansy)
        for s=-1,1,2 do k:box(x,0.74,-4+s*1.72,0.84,1.48,0.04,plum) end
    end
    Goods.rack(k:at(7.2,0,-3.5,-90),3.4,{0.14,0.52,0.9,1.28,1.66},2.1,plum,5)
    scale(k:at(-2.75,0,-10.12))
    for i=0,2 do Shop.pendant(k,bar.x,-3.7-i*1.7,2.5,tansy) end
end

return Drugstore
