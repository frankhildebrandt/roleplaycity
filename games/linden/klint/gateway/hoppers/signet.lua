-- A burger that pricks up its ears. Everything lies within one metre times the size, seen from +Z.
local golden,meat,salad = 0xf6b73c,0x6b2d1c,0x7fb03f

local function disc(k,x,y,rx,ry,from,to,color)
    local count = k.detail==0 and 14 or 8
    for i=1,count do
        local a,b = from+(to-from)*(i-1)/count,from+(to-from)*i/count
        k:tri(x,y,0,x+rx*math.cos(a),y+ry*math.sin(a),0,x+rx*math.cos(b),y+ry*math.sin(b),0,color)
    end
end

-- The glow is the top byte of every colour, zero for plain paint.
return function(k,size,glow)
    glow = glow or 0
    local pi = math.pi
    for s=-1,1,2 do
        local f = k:at(s*0.13*size,0.2*size,-0.004,0)
        disc(f,s*0.03*size,0.19*size,0.085*size,0.22*size,0,2*pi,glow+golden)
        disc(f:at(0,0,0.003),s*0.03*size,0.18*size,0.042*size,0.15*size,0,2*pi,glow+0xe2574b)
    end
    disc(k,0,0.03*size,0.46*size,0.27*size,0,pi,glow+golden)
    disc(k,0,-0.2*size,0.44*size,0.14*size,pi,2*pi,glow+golden)
    k:box(0,-0.02*size,0,0.96*size,0.07*size,0.004,glow+salad)
    k:box(0,-0.115*size,0,0.9*size,0.1*size,0.004,glow+meat)
    if k.detail>0 then return end
    for i=-2,2 do k:box(i*0.13*size,(0.2-0.015*i*i)*size,0.004,0.05*size,0.022*size,0.004,glow+0xfff0cf,i*12) end
end
