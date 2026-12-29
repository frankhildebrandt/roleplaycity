local Stone = require("games.linden.scenery.nature.stone")
local Material = require("games.linden.scenery.materials")
local Bed = {}
local sin, cos, pi = math.sin, math.cos, math.pi
local drab = {0x467354, 0x739535, 0x888941, 0x215f43}
local shell = {0x243b51, 0x3e5962, 0x31304c}

-- Rotate a rectangular timber so its two ends meet the supplied points in the site's local frame.
function Bed.beam(k,x,y,z,u,v,w,width,height,color)
    local dx,dy,dz = u-x,v-y,w-z
    local a,b = (x+u)/2,(z+w)/2
    local right, back = dx*k.c+dz*k.s, dz*k.c-dx*k.s
    local length = math.sqrt(dx*dx+dy*dy+dz*dz)
    k.g:box(k.x+a*k.c+b*k.s, k.y+(y+v)/2, k.z+b*k.c-a*k.s,
        width,height,length,color, math.atan2(right,math.sqrt(back*back+dy*dy)), -math.atan2(dy,back))
end

function Bed.rock(k,x,z,w,h,d,seed)
    if math.abs(k.s) > 0.5 then w,d = d,w end
    Stone.boulder(k.g, k.x+x*k.c+z*k.s,k.y,k.z+z*k.c-x*k.s,
        {w=w, h=h, d=d, variant=seed}, w < 0.5 and 2 or w < 1 and 1 or k.detail)
end

-- Sweep a blade between its edges. There is a darker underside and a narrow, curved tip.
local function blade(k,x,y,z,height,reach,a,phase,color)
    local dx,dz = cos(a),sin(a)
    local width = math.min(0.10, height*0.084)
    local left,front = x-width*0.25*dz,z+width*0.25*dx
    local right,back = x+width*0.25*dz,z-width*0.25*dx
    local bottom = y
    local steps = height > 0.8 and 5 or 2
    for i=1,steps do
        local t = i/steps
        local r = reach*t*t + height*0.052*sin(t*7+phase)*t
        local u,top,v = x+r*dx+height*0.11*t, y+t*height, z+r*dz
        local f = width*sin(0.21+t*(pi-0.21))*(0.91+0.19*sin(i+phase))
        local ax,az,bx,bz = u-f*dz,v+f*dx,u+f*dz,v-f*dx
        k:tri(left,bottom,front, right,bottom,back, ax,top,az, color)
        k:tri(ax,top,az, right,bottom,back, bx,top,bz, color)
        k:tri(ax,top,az, right,bottom,back, left,bottom,front, 0x386444)
        k:tri(bx,top,bz, right,bottom,back, ax,top,az, 0x386444)
        left,front,right,back,bottom = ax,az,bx,bz,top
    end
end

function Bed.kelp(k,x,y,z,h,seed)
    for i=1,k.detail == 0 and 5 or 3 do
        local a = seed*1.53 + i*2.4
        local height = h*(0.70 + 0.30*sin(i*8.15+seed))
        blade(k,x,y,z,height,h*0.24,a,seed,drab[(seed+i)%#drab+1])
    end
end

function Bed.mussels(k,x,y,z,seed)
    for i=1,9 do
        local r,a = 0.065*math.sqrt(i),i*2.4+seed
        local u,v = x+r*cos(a),z+r*sin(a)
        k:tube(u,y,v, u+0.053*cos(a),y+0.092,v+0.053*sin(a), 0.023,0.041,5, shell[i%3+1])
    end
end

function Bed.star(k,x,y,z,r)
    for i=1,5 do
        local a = i*2*pi/5+z
        k:tube(x,y+r*0.1,z, x+r*cos(a),y,z+r*sin(a), r*0.22,r*0.028,5, 0xed7640)
    end
end

-- A marked descent line leads to a weighted eye on the starboard side of every mooring.
function Bed.draw(k,site)
    local x = 1.9
    k:tube(x,-0.12,0, x,0.28,0, 0.51,0.36,8, Material.concrete+0x9b9586)
    k:tube(x,0.27,0, x,site.depth-1.1,0, 0.024,0.024,6, 0xffc15c)
    for n=1,site.depth-0.5 do
        local y = site.depth-n
        k:tube(x,y-0.085,0, x,y+0.085,0, 0.038,0.038,6, 0x273b42)
        k:tube(x,y,0, x,y+0.057,0, 0.04,0.04,6, 0xe9f7de)
    end
    if k.detail ~= 0 then return end
    for i=1,68 do
        local a = i*2.39996 + site.number
        local r = 1.18+6.85*math.sqrt(i/68)
        local u,v = r*cos(a), r*sin(a)
        local size = 0.16 + 0.35*(sin(i*11.7)^2)
        Bed.rock(k,u,v,size,size*0.43,size*0.8,i)
        if i%2 == 0 then Bed.kelp(k,u+0.21,-0.04,v,0.32+0.26*sin(i),i) end
        if site.number < 5 and i%7 == 0 then Bed.star(k,u-0.32,0.019,v,0.21) end
    end
end

return Bed
