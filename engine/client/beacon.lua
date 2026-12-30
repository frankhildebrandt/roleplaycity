-- The keeper's light sweeps the sound. All coordinates are relative to the waterline.
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local triangle, glow = overlay.triangle, overlay.glow
local ink, iron, white, red = 0x081b30, 0x12283c, 0xffdfa8, 0xd8694d
local sin, cos = math.sin, math.cos

local function light(t)
    local reach = -560*cos(t*1.35-0.8)
    local spread = math.abs(reach)*0.17
    local x, r = 0, 7
    for i = 1, 72 do
        local nextX, nextR = reach*i/72, 7+spread*i/72
        local color = (73-i)*0x1000000+0xffda90
        triangle(x,-267-r,x,-267+r,nextX,-267-nextR,color)
        triangle(x,-267+r,nextX,-267-nextR,nextX,-267+nextR,color)
        x, r = nextX, nextR
    end
    glow(0,-267,168,139,0x4eff9e4e)
end

local function tower()
    for i = 0, 4 do
        local y, r = -239+i*43, 26+i*4
        local color = i%2 == 0 and white or red
        rect(-r,y,r*2,44,0,color)
        triangle(-r,y,-r-4,y+44,-r,y+44,color)
        triangle(r,y,r+4,y+44,r,y+44,color)
        rect(4+i,y,r-4-i,44,0,0x5f152d48)
        triangle(r,y,r+4,y+44,r,y+44,0x5f152d48)
        rect(-10,y+11,8,16,4,iron)
        rect(-10,y+19,8,8,0,iron)
    end
    rect(-48,-34,96,15,0,iron)
    rect(-14,-60,18,29,8,iron)
    rect(-14,-46,18,15,0,iron)
    rect(-44,-244,88,8,1,ink)
    triangle(-42,-236,-26,-236,-27,-221,ink)
    triangle(42,-236,26,-236,27,-221,ink)
    rect(-21,-286,42,38,1,0xffb358)
    for i = -1, 1 do rect(17*i-2,-286,4,38,0,iron) end
    for i = -4, 4 do rect(i*10-1,-257,2,15,0,iron) end
    rect(-42,-258,84,3,1,iron)
    rect(-29,-288,58,5,1,ink)
    triangle(-30,-288,0,-311,30,-288,red)
    triangle(0,-311,30,-288,10,-288,0x984538)
    rect(-1,-329,2,20,0,iron)
    circle(0,-328,3,0xffab6a)
    glow(0,-267,66,51,0xc0ffb153)
    circle(0,-267,10,0xfff6d2)
    glow(0,-267,34,32,0xffffce7b)
end

local function keepersHouse()
    rect(51,-70,84,55,0,0xf2bc8f)
    rect(92,-70,43,55,0,0x95635b)
    triangle(46,-70,71,-94,96,-70,white)
    triangle(71,-94,120,-94,145,-70,red)
    triangle(71,-94,96,-70,145,-70,red)
    rect(110,-107,8,24,0,iron)
    line(42,-68,71,-96,4,ink)
    line(71,-96,99,-68,4,ink)
    for i = 0, 3 do rect(58+20*i,-60,9,15,1,iron) end
    rect(60,-58,5,11,0,0xffe994)
    rect(117,-58,5,11,0,0xffd290)
end

return function(t)
    light(t)
    tower()
    keepersHouse()
    triangle(-158,7,-42,-35,220,7,ink)
    triangle(196,7,53,-35,-38,7,ink)
    for i = -6, 8 do
        local y = -4-math.max(0,25-math.abs(i)*3)
        triangle(i*20-23,7,i*20,y-5+i%4,(i+2)*20,7,ink)
        triangle(i*20-14,4,i*20,y+5,i*20+5,4,iron)
    end
    for i = 1, 36 do
        local dx = 7*sin(t*3+i*8)+i%7-3
        rect(dx-i%10*1.8,i*3+9,4+i%10*3,1.8,1,0x87ffbc76)
    end
end
