local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Slip = {}
local iron, primer, hull = M.iron+0x373837, M.iron+0x8a3928, M.iron+0x36464a
local oxide, ochre, zinc = M.iron+0x723728, M.iron+0xb8792c, M.iron+0xa49e8c
local stations = {
    {-33,5.4,4.1,10.8}, {-28,6.6,2.1,10.7}, {-20,7.5,1.56,10.5},
    {-11,7.7,1.56,10.5}, {-2,7.7,1.56,10.5}, {7,7.7,1.56,10.5},
    {15,7.54,1.56,10.5}, {22,6.76,1.7,10.9}, {28,4.86,2.24,11.8},
    {33,2.22,3.54,12.7}, {36,0.12,6.78,13.4},
}

function Slip.populate(cell,x,z)
    for i = 2,#stations do
        local a,b = stations[i-1],stations[i]
        cell.solids[#cell.solids+1] = {
            x=x,z=z+(a[1]+b[1])/2,w=a[2]+b[2],d=b[1]-a[1],h=b[4],
        }
    end
    for s = -1,1,2 do
        cell.solids[#cell.solids+1] = {x=x+s*10.47,z=z+8,w=1.6,d=13,h=3}
    end
end

-- Follow the upper triangle of the primer plate from its welded seam down towards the chine.
local function runoff(k,a,b,s)
    local z,w,y,h = unpack(a)
    local u,d,_,t = unpack(b)
    local seed = 7*z+11*s
    local function streak(f,width,drop,lift,color)
        local r = s*width/(2*(u-z))
        local x,v,p = (w+(d-w)*f)*0.97+lift,h-3.52+(t-h)*f,z+(u-z)*f
        local dx,dy,dz = (d-w)*0.97*r,(t-h)*r,(u-z)*r
        k:tri(s*(x-w*0.06*drop),v-(h-3.52-y-2.7)*drop,p, s*(x-dx),v-dy,p-dz,
              s*(x+dx),v+dy,p+dz,color)
    end
    local f = 0.14+seed%7*0.047
    streak(f,0.35+seed%5*0.076,0.24,0.008,M.iron+0x623627)
    streak(f-0.007,0.124,0.34+seed%4*0.05,0.014,M.iron+0xaa542f)
    if seed%3 ~= 0 then streak(f+0.036,0.091,0.19,0.02,M.iron+0xb09976) end
end

-- Leave the upper plating off two forward bays so the frames and inner hull show.
local function skin(k,a,b,s,open)
    local z,w,y,h = unpack(a)
    local u,d,v,t = unpack(b)
    local function plate(r1,p,q,r2,l,m,c)
        local x1,x2 = s*w*r1,s*w*r2
        local x3,x4 = s*d*r1,s*d*r2
        k:tri(x1,p,z, x2,l,z, x4,m,u, c)
        k:tri(x1,p,z, x4,m,u, x3,q,u, c)
        k:tri(x1,p,z, x4,m,u, x2,l,z, c)
        k:tri(x1,p,z, x3,q,u, x4,m,u, c)
    end
    plate(0,y,v,0.62,y+0.28,v+0.28,oxide)
    plate(0.62,y+0.28,v+0.28,0.91,y+2.7,v+2.7,primer)
    plate(0.91,y+2.7,v+2.7,0.97,h-3.52,t-3.52,primer)
    if not open then plate(0.97,h-3.52,t-3.52,1,h,t,hull) end
    k:rod(s*w,h,z,s*d,t,u,0.13,iron)
    k:rod(s*w*0.97,h-3.52,z,s*d*0.97,t-3.52,u,0.092,oxide)
    if k.detail == 0 then runoff(k,a,b,s) end
    if k.detail > 1 then return end
    for j = 0,2 do
        local f = j/3
        local beam = (w+(d-w)*f)*s
        local pos,keel,top = z+(u-z)*f,y+(v-y)*f,h+(t-h)*f
        k:cord(0.117,iron,{0,keel+0.2,pos,beam*0.6,keel+0.4,pos,beam*0.89,keel+2.68,pos,beam*0.985,top,pos})
        if j == 0 then k:rod(0,top-0.18,pos,beam,top-0.18,pos,0.13,iron) end
        if k.detail == 0 and not open then k:rod(beam,top-0.73,pos,beam,top+0.05,pos,0.057,zinc) end
    end
end

-- Wheel flanges polish the head. Scraped paint exposes salt-streaked metal on both ends of the bogie.
local function rail(k,s)
    local x = 10.47*s
    Paint.sheet(k,x,0.149,0,0.094,77,M.iron+0xa09888)
    local face = k:at(x+s*0.8,0,8,90*s)
    for t=-1,1,2 do
        local z = 8+t*4.45
        Paint.spot(k,x+s*0.21,0.029,z,0.41,1.56,M.soil+0x774832,{1,0.5,1.18,0.73,0.88,1.21,0.63})
        for i=-1,1 do
            Paint.face(face,t*5.36+i*0.31,1.18,0.006,0.17,1.23,ochre,24*t)
        end
        Paint.face(face,t*5.29,1.04,0.011,1.38,0.086,M.iron+0x6a4836,3*s)
        Paint.face(face,t*5.17,1.05,0.016,0.87,0.041,zinc,3*s)
    end
end

local function gantry(k)
    for s = -1,1,2 do
        local x = 10.47*s
        k:box(x,0.09,0,0.21,0.11,77,iron)
        k:box(x,1.15,8,1.6,1.64,13,iron)
        if k.detail == 0 then rail(k,s) end
        for t = -1,1,2 do
            k:rod(x,1.19,8+5.33*t,x,26,8+1.6*t,0.81,oxide)
            if k.detail < 2 then
                k:rod(x,5.7,8+t*4.68,x,16.9,8-t*2.7,0.28,ochre)
                for i = -1,1 do
                    local z = 8+t*4.45+i
                    k:rod(x-0.77,0.51,z,x+0.77,0.51,z,0.469,iron,8)
                end
            end
        end
        k:box(0,26,8+1.64*s,30,2.83,1.48,oxide)
        k:box(0,27.47,8+1.64*s,30,0.21,1.86,ochre)
        k:box(10.47*s,27.86,8,0.33,0.66,0.33,0x18fa5930)
        k:rod(3,25,8+1.43*s,3,14,8+1.26*s,0.059,iron)
        if k.detail < 2 then
            for i = -6,6 do k:box(i*2.28,26,8+2.38*s,0.14,2.8,0.24,iron) end
        end
    end
    k:box(3,28.17,8,5.24,1.43,6.51,iron)
    k:box(3,14,8,1.18,0.76,3.17,ochre)
    k:box(-7,23.36,8,2.54,3.45,3.21,ochre)
    k:box(-7,23.47,8,2.62,1.74,3.27,M.glass+0x344c53)
end

function Slip.draw(k)
    for i = 2,#stations do
        for s = -1,1,2 do skin(k,stations[i-1],stations[i],s,i == 6 or i == 7) end
    end
    k:box(0,7.43,-33,10.42,6.4,0.28,hull)
    k:box(0,10.51,-22,12.59,0.39,17.4,hull)
    k:box(0,12.27,-23,10.73,3.28,8.52,zinc)
    k:box(0,15.14,-23,12.3,2.67,6.94,zinc)
    k:box(0,15.44,-23,12.52,1.23,7.08,M.glass+0x2d3f43)
    k:box(0,16.67,-23,12.9,0.5,7.57,iron)
    k:post(0,16.6,-23,0.2,6.46,iron,0.083)
    k:box(0,20.68,-23,5.17,0.23,0.23,iron)
    for z = -26,26,4 do k:box(0,0.84,z,8.87,1.72,1.26,0x4c392b) end
    if k.detail < 2 then
        for i = -5,5 do k:box(i*1.14,15.46,-23,0.15,1.31,7.18,zinc) end
        for z = -17,19,3 do
            for s = -1,1,2 do
                k:rod(7.46*s,0,z,6.63*s,4.27,z,0.19,ochre)
                k:box(8.06*s,8.42,z,0.94,0.19,3,iron)
                k:box(8.39*s,5.13,z,0.104,10.23,0.104,ochre)
            end
        end
    end
    gantry(k)
end

return Slip
