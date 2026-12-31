local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local tint,grit,wet,lime = Paint.tint,Paint.grit,Paint.wet,Paint.lime
local Foot = {}

-- Fold the silt over the corner. Retain the paving material on the raised flags.
function Foot.silt(k,seed,step,flags)
    local x,y,z = -4*step,0.012,0.014
    local seam = Paint.seam
    local pale = M.concrete+(flags and 0x555753 or 0x55554c)
    local pavingOffset = flags and M.flags-M.concrete or 0
    local dark = seam+pavingOffset
    local dust = flags and M.flags+0x7d7a71 or M.concrete+0x696761
    local base = tint(k,wet,seam,seam,pale)
    local edge = tint(k,grit,seam,pale,pale)
    local dry = tint(k,grit+pavingOffset,dark,dust,dust)
    local shade = tint(k,wet+pavingOffset,dark,dust,dark)
    local d = 0.005
    for i=-3,4 do
        local u = i*step
        local width = 4-math.abs(i)
        local v = 0.012+width*(0.021+(seed+i*i*3+i*7)%11*0.003)
        local w = 0.014+width*(0.023+(seed+7*i)%5*0.007)
        k:tri(x,d,d, u,d,d, u,v,d,base)
        k:tri(x,d,d, u,v,d, x,y,d,edge)
        k:tri(x,d,d, x,d,z, u,d,w,dry)
        k:tri(x,d,d, u,d,w, u,d,d,shade)
        if (seed+i)%3==0 then
            k:tri(x,y,d, u,v,d, x+step*0.5,(y+v)/2+0.018,d,tint(k,lime,grit,lime,lime))
        end
        x,y,z = u,v,w
    end
end

-- Carry the joint out through the leaf stems, then taper into the pavement.
local function split(k,x,z,seed)
    local y = 0.0085
    local u,v = x-0.043+seed%9*0.011,z+0.065
    local core = M.concrete+0x1e241c
    local shade = tint(k,Paint.seam,Paint.seam,core,core)
    k:tri(-0.012,y,0.006, x-0.011,y,z, x+0.009,y,z,shade)
    k:tri(-0.012,y,0.006, x+0.009,y,z, 0.011,y,0.006,tint(k,Paint.seam,Paint.seam,core,Paint.seam))
    k:tri(x-0.011,y,z, u-0.004,y,v, x+0.009,y,z,tint(k,grit,core,grit,core))
    k:tri(x+0.009,y,z, u-0.004,y,v, u+0.004,y,v,tint(k,grit,core,grit,grit))
    k:tri(u-0.004,y,v, x+0.023,y,v+0.083, u+0.004,y,v,tint(k,grit,grit,Paint.wall,grit))
end

-- The rosette opens out of one crack. Fold the two sides down from the midrib.
function Foot.sprout(k,height,seed)
    local root = M.leaves+0x33402b
    local x,d = 0.056,0.053
    split(k,x,d,seed)
    for i=0,4+seed%3 do
        local leaf = k:at(x,0,d,(seed+i*103)%158-79)
        local h = height*(0.39+(i*3+seed)%7*0.1)
        local reach = height*1.29-h*0.92
        local w,z = height*0.108,reach*0.32
        local green = M.leaves+0x576834+((seed+i*7)%17)*0x020201
        local rib,tip = green+0x211c0a,green+0x0d0b05
        local y,v = h*0.67,h*0.67-w*0.36
        local a,b,c = w*0.83,h-w*0.25,reach*0.72
        local t = h*(0.81+i%3*0.081)
        leaf:tri(0,0,0, -w,v,z, 0,y,z,tint(k,green,root,green,rib))
        leaf:tri(0,0,0, 0,y,z, w,v,z,tint(k,green,root,rib,green))
        leaf:tri(-w,v,z, -a,b,c, 0,h,c,tint(k,green,green,green,rib))
        leaf:tri(-w,v,z, 0,h,c, 0,y,z,tint(k,green,green,rib,rib))
        leaf:tri(w,v,z, 0,y,z, 0,h,c,tint(k,green,green,rib,rib))
        leaf:tri(w,v,z, 0,h,c, a,b,c,tint(k,green,green,rib,green))
        leaf:tri(0,h,c, -a,b,c, 0,t,reach,tint(k,green,rib,green,tip))
        leaf:tri(0,h,c, 0,t,reach, a,b,c,tint(k,green,rib,tip,green))
        local back = green-0x0b1005
        leaf:tri(0,0,0, w,v,z, -w,v,z,tint(k,back,root,back,back))
        leaf:tri(-w,v,z, w,v,z, a,b,c,tint(k,back,back,back,green))
        leaf:tri(-w,v,z, a,b,c, -a,b,c,tint(k,back,back,green,green))
        leaf:tri(-a,b,c, a,b,c, 0,t,reach,tint(k,green,green,green,tip))
    end
end

-- The East Cut pier sits on the raised flags. Stay on the flats between bevels.
function Foot.pier(k)
    local front = k:at(0.6345,0.15,0,90)
    Foot.silt(front,23,0.113,true)
    local side = k:at(0,0.16,0.6345)
    local stone = M.concrete+0x555753
    local low = tint(k,wet,wet,wet,stone)
    local high = tint(k,grit,wet,stone,stone)
    side:tri(-0.53,0,0.005, 0.53,0,0.005, 0.53,0.27,0.005,low)
    side:tri(-0.53,0,0.005, 0.53,0.27,0.005, -0.53,0.14,0.005,high)
end

return Foot
