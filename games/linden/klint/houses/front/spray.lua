local M = require("games.linden.scenery.materials")
local Paints = require("games.linden.klint.houses.front.paints")
local ink = M.wear+0x23272a

-- Fat letters nobody can read, each leaning its own way, over a wider outline in a second colour.
local function throwup(k,x,y,z,w,h,seed)
    local fill,line = Paints.spray[seed%#Paints.spray+1],Paints.spray[math.floor(seed/7)%#Paints.spray+1]
    if fill==line then line = ink end
    local n = 3+seed%3
    local step = w/n
    for i=0,n-1 do
        local key = seed*(i+3)+i*i*5
        local u,low = x-w/2+(i+0.5)*step,y+key%5*0.05
        local lean,rise = (key%7-3)*0.07*step,h*(0.62+math.floor(key/3)%5*0.09)
        for layer=0,1 do
            local grow,color,out = (1-layer)*0.055,layer==0 and line or fill,z+i*0.002+layer*0.012
            local a,b,c = step*0.52+grow,step*(0.3+key%3*0.1)+grow,step*0.6+grow
            local l,t,m = low-grow,low+rise+grow,low+rise*(0.45+key%4*0.05)
            k:tri(u-a+lean*0.5,l,out,u+b,l+0.05,out,u+c,m,out,color)
            k:tri(u-a+lean*0.5,l,out,u+c,m,out,u+b*0.8+lean,t,out,color)
            k:tri(u-a+lean*0.5,l,out,u+b*0.8+lean,t,out,u-c*0.7+lean,t-0.09,out,color)
        end
        if key%3~=0 then k:tri(u-0.06,low+rise*0.55,z+0.03,u+0.05,low+rise*0.5,z+0.03,u+lean*0.6,low+rise*0.72,z+0.03,line) end
    end
end

-- One thin line of ink in a single sweep.
local function scribble(k,x,y,z,w,h,seed)
    local color,n = Paints.spray[math.floor(seed/5)%#Paints.spray+1],7
    local u,v = x-w/2,y
    for i=1,n do
        local key = seed*(i+2)+i*7
        local p,q = x-w/2+i*w/n+(key%5-2)*0.05,y+(i%2==0 and 0.04 or 0.6)*h+key%4*0.08*h
        local dx,dy = p-u,q-v
        local l = 0.024/math.sqrt(dx*dx+dy*dy)
        local a,b = -dy*l,dx*l
        k:tri(u-a,v-b,z,p-a,q-b,z,p+a,q+b,z,color)
        k:tri(u-a,v-b,z,p+a,q+b,z,u+a,v+b,z,color)
        u,v = p,q
    end
end

-- Where a tag has been rolled over, the patch never quite matches.
local function buff(k,x,y,z,w,h,color,seed)
    local shade = seed%2==0 and 0x0c0c0a or -0x0a0a0a
    k:panel(x+(seed%3-1)*0.12*w,y+h*0.45,z,w*0.58,h*0.62,color+shade)
    k:panel(x+(seed%5-2)*0.1*w,y+h*0.32,z+0.004,w*0.34,h*0.48,color+shade/2)
end

-- What years of spray cans and rollers leave on a closed gate of this size. Many stay clean.
return function(k,x,z,low,high,w,color,seed)
    if high-low<1.2 then return end
    local mark,side = seed%7,(math.floor(seed/7)%3-1)*w*0.16
    if mark<1 then throwup(k,x+side,low+0.5,z,math.min(w*0.62,2.3),math.min(1.15,high-low-0.9),seed)
    elseif mark<3 then scribble(k,x+side,low+0.75,z,0.9+seed%4*0.2,0.55,seed)
    elseif mark<6 then buff(k,x,low+0.4,z,w,high-low-0.6,color,seed) end
end
