local Paint = require("games.linden.scenery.traces.paint")
local ink,red,gold,green,blue = 0x25272b,0xb23a32,0xd9a441,0x4f7352,0x3f6480
local Flash = {}

-- Discs lie in the paper plane. Later layers sit a little higher.
local function disc(k,x,y,r,color,layer) k:rod(x,y,0.006,x,y,0.0072+layer*0.0006,r,color,14) end
local function line(k,x,y,u,v,r,color) k:rod(x,y,0.009,u,v,0.009,r,color,4) end

local motifs = {
    function(k,x,y,s)
        k:tri(x-0.34*s,y-0.3*s,0.008,x-0.02*s,y-0.06*s,0.008,x-0.1*s,y+0.04*s,0.008,ink)
        k:tri(x-0.18*s,y-0.42*s,0.008,x+0.02*s,y-0.06*s,0.008,x-0.1*s,y+0.04*s,0.008,ink)
        k:tri(x-0.1*s,y-0.1*s,0.0086,x+0.34*s,y+0.14*s,0.0086,x+0.08*s,y+0.16*s,0.0086,blue)
        k:tri(x-0.08*s,y,0.009,x+0.1*s,y+0.06*s,0.009,x-0.38*s,y+0.38*s,0.009,ink)
        k:tri(x+0.02*s,y-0.04*s,0.009,x+0.44*s,y-0.26*s,0.009,x+0.14*s,y+0.08*s,0.009,ink)
        disc(k,x+0.27*s,y+0.14*s,0.07*s,red,3)
    end,
    function(k,x,y,s)
        k:tri(x-0.07*s,y+0.1*s,0.009,x,y-0.48*s,0.009,x+0.07*s,y+0.1*s,0.009,0x9fb0b6)
        Paint.face(k,x,y+0.13*s,0.0095,0.34*s,0.06*s,gold)
        Paint.face(k,x,y+0.27*s,0.0092,0.07*s,0.24*s,ink)
        disc(k,x,y+0.41*s,0.06*s,red,4)
        k:cord(0.018*s,green,{x-0.2*s,y-0.02*s,0.012,x+0.13*s,y-0.1*s,0.013,x-0.13*s,y-0.21*s,0.013,x+0.1*s,y-0.31*s,0.012})
    end,
    function(k,x,y,s)
        for t=-1,1,2 do disc(k,x+t*0.14*s,y+0.1*s,0.17*s,red,1) end
        k:tri(x-0.295*s,y+0.03*s,0.0085,x,y-0.36*s,0.0085,x+0.295*s,y+0.03*s,0.0085,red)
        Paint.face(k,x,y-0.03*s,0.0098,0.66*s,0.13*s,0xeadcb9,-8)
        for t=-1,1,2 do line(k,x+t*0.2*s,y+0.26*s,x+t*0.28*s,y+0.42*s,0.014*s,gold) end
        line(k,x,y+0.24*s,x,y+0.45*s,0.014*s,gold)
    end,
    function(k,x,y,s)
        line(k,x,y-0.38*s,x,y+0.3*s,0.03*s,ink)
        line(k,x-0.17*s,y+0.18*s,x+0.17*s,y+0.18*s,0.026*s,ink)
        k:loop(x,y+0.37*s,0.009,0.07*s,0.07*s,0.018*s,ink,true,10)
        k:cord(0.032*s,ink,{x-0.32*s,y-0.1*s,0.009,x-0.2*s,y-0.32*s,0.009,x,y-0.4*s,0.009,x+0.2*s,y-0.32*s,0.009,x+0.32*s,y-0.1*s,0.009})
        k:cord(0.016*s,gold,{x-0.2*s,y+0.3*s,0.013,x+0.12*s,y+0.08*s,0.013,x-0.12*s,y-0.1*s,0.013,x+0.18*s,y-0.26*s,0.013})
    end,
    function(k,x,y,s)
        for i=0,4 do
            local a,b = math.pi/2+i*1.2566,math.pi/2+(i+0.5)*1.2566
            local c = math.pi/2+(i-0.5)*1.2566
            local u,v = x+0.42*s*math.cos(a),y+0.42*s*math.sin(a)
            k:tri(x,y,0.008,u,v,0.008,x+0.17*s*math.cos(b),y+0.17*s*math.sin(b),0.008,ink)
            k:tri(x,y,0.008,x+0.17*s*math.cos(c),y+0.17*s*math.sin(c),0.008,u,v,0.008,i%2==0 and red or gold)
        end
    end,
    function(k,x,y,s)
        line(k,x,y-0.02*s,x+0.05*s,y-0.44*s,0.018*s,green)
        for t=-1,1,2 do k:tri(x+0.03*s,y-0.24*s,0.0085,x+t*0.28*s,y-0.3*s,0.0085,x+t*0.16*s,y-0.12*s,0.0085,green)
            k:tri(x+0.03*s,y-0.24*s,0.0085,x+t*0.16*s,y-0.12*s,0.0085,x+t*0.28*s,y-0.3*s,0.0085,green) end
        for i=0,5 do disc(k,x+0.14*s*math.cos(i*1.047),y+0.14*s+0.14*s*math.sin(i*1.047),0.12*s,i%2==0 and red or 0x8f2c2b,i%2) end
        disc(k,x,y+0.14*s,0.11*s,0xcf5a48,4)
        disc(k,x+0.02*s,y+0.15*s,0.05*s,0x8f2c2b,5)
    end,
    function(k,x,y,s)
        disc(k,x,y,0.34*s,gold,0)
        disc(k,x+0.13*s,y+0.07*s,0.28*s,0xeee3ca,2)
        for i=0,2 do disc(k,x+0.1*s+i*0.12*s,y+0.18*s-i*0.15*s,0.024*s,ink,4) end
    end,
}

-- A sheet shows one large motif or a grid of four small ones. It is pinned at the top.
function Flash.sheet(k,x,y,w,h,i,frame)
    if frame then k:box(x,y,0.001,w+0.07,h+0.07,0.008,frame) end
    Paint.face(k,x,y,0.006,w,h,i%3==1 and 0xe5d6b4 or 0xeee3ca,frame and 0 or i*7%5-2)
    local first = i*3
    if i%4==2 then
        for n=0,3 do
            motifs[(first+n*2)%#motifs+1](k,x+(n%2-0.5)*w*0.46,y+(math.floor(n/2)-0.5)*h*0.46,math.min(w,h)*0.44)
        end
    else motifs[first%#motifs+1](k,x,y,math.min(w,h)*0.86) end
    if not frame then k:rod(x,y+h/2-0.02,0.006,x,y+h/2-0.02,0.016,0.009,0xb9422f,6) end
end

-- Rows of sheets cover a wall around local X=0. Gaps remain where customers took one down.
function Flash.wall(k,columns,rows,seed)
    for row=0,rows-1 do
        for i=0,columns-1 do
            local n = row*columns+i+seed
            if n%11~=7 then Flash.sheet(k,(i-(columns-1)/2)*0.45,row*0.56,0.38,0.48,n) end
        end
    end
end

return Flash
