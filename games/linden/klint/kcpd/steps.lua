local M = require("games.linden.scenery.materials")
local Steps = {}
local stone, iron, gold = M.concrete+0xb7b09d,0x263841,0xc0a878
local glow = 0x18ffe6bc
local function flight(count,depth,base,rise,width,start)
    return {count=count,depth=depth,base=base,rise=rise,width=width,start=start}
end

Steps.front = flight(7,0.4,0.15,0.12,11.4,-2.35)
Steps.side = flight(6,0.32,0.03,0.16,2.86,-2.76)
Steps.top = Steps.front.base+Steps.front.count*Steps.front.rise
Steps.door = 1.75

function Steps.height(f,distance)
    if distance<f.start then return end
    local i = math.min(f.count,1+math.floor((distance-f.start)/f.depth))
    return f.base+i*f.rise
end

-- Local +Z points uphill for both flights, including the short landing at the intake.
local function draw(k,f,finish)
    for i=1,f.count do
        local z = f.start+(i-1)*f.depth
        local back = i==f.count and finish or z+f.depth
        local y = f.base+i*f.rise
        k:box(0,y/2-0.01,(z+back)/2,f.width,y+0.02,back-z,stone)
        k:box(0,y-0.026,z-0.008,f.width,0.045,0.017,iron)
        if k.detail<=1 then
            for side=-1,1,2 do
                k:box(side*(f.width/2-0.44),y-0.074,z-0.009,0.51,0.024,0.018,glow)
            end
            for j=-math.floor(f.width/2),math.floor(f.width/2) do
                k:box(j,y+0.001,(z+back)/2,0.009,0.002,back-z,0x756e64)
            end
        end
    end
    local first,last = f.start+0.14,f.start+(f.count-1)*f.depth+0.14
    for side=-1,1,2 do
        local x = side*(f.width/2+0.07)
        local a,h = f.base+f.rise+0.91,Steps.top+0.91
        for _,offset in ipairs({0,-0.43}) do
            k:rod(x,a+offset,first,x,h+offset,last,0.042,iron,12)
            k:rod(x,h+offset,last,x,h+offset,finish-0.15,0.042,iron,12)
        end
        for _,p in ipairs({{first,a},{(first+last)/2,(a+h)/2},{last,h},{finish-0.15,h}}) do
            k:post(x,0,p[1],0.05,p[2],iron,nil,12)
            k:post(x,p[2]-0.14,p[1],0.054,0.06,gold,nil,12)
        end
    end
end

function Steps.draw(k)
    draw(k,Steps.front,Steps.door)
    draw(k:at(18,0,30,-90),Steps.side,-0.08)
end

function Steps.build(b)
    for s=-1,1,2 do
        b:solid(s*5.77,0,-0.3,0.16,2.04,4.1)
        b:solid(19.38,0,30+s*1.5,2.76,2.04,0.16)
        b:lamp(s*4.77,0.53,-1.47,3.8,0xffdbab,0.78)
        b:lamp(s*2.7,3.05,0.92,5.8,0xffefd7,1.25)
        b:box(s*2.7,3.37,0.9,3.71,0.07,0.27,glow)
    end
end

return Steps
