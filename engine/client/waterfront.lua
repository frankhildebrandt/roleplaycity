-- Draw the harbour before the 3D renderer, atlas or game data is available.
local beacon = require("engine.client.beacon")
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local triangle, glow = overlay.triangle, overlay.glow
local floor, sin, cos = math.floor, math.sin, math.cos
local night, ink, light = 0x091b30, 0x112941, 0xffde9d

local function gradient(w, top, bottom, a, b)
    local height = (bottom-top)/96
    local function mix(shift, t)
        local x, y = floor(a/shift)%256, floor(b/shift)%256
        return floor(x+(y-x)*t+0.5)*shift
    end
    for i = 0, 95 do
        local t = i/95
        rect(0, top+i*height, w, height+1, 0, mix(65536,t)+mix(256,t)+mix(1,t))
    end
end

local function sky(w, h, t)
    gradient(w, 0, h*0.68, 0x081b36, 0x365778)
    gradient(w, h*0.68, h, 0x365778, 0xec9982)
    glow(w*0.54, h, w*0.52, h*0.64, 0x7affae74)
    for i = 1, 47 do
        local x, y = (i*977.3)%w, h*((i*13)%53)/95
        circle(x, y, 0.6+(i%3)*0.22, 0x66e4eef0)
    end
    for i = 1, 17 do
        local x = (w*0.6+i*387+t*4)%(w+400)-200
        local y = h*(0.6+(i*7%16)/50)
        glow(x, y, 112+i*7, 5+i%4*3, 0x31ffb899)
    end
    for i = 1, 4 do
        local x = (w*0.55 + i*30 - t*18)%w
        local y = h*0.49 + (i*19)%53 + 4*sin(t+i)
        local dy = 4*cos(3*t+i)
        line(x-9,y-dy,x,y+2,1.8,ink)
        line(x,y+2,x+10,y-dy,1.8,ink)
    end
end

local function waterfront(w, h)
    for i = 0, floor(w/23) do
        local x, height = i*23, 12+(i*29%17)
        rect(x, h-height, 24, height, 0, 0x50516a)
        triangle(x,h-height,x+12,h-height-9,x+24,h-height,0x50516a)
    end
    local steeple = w*0.27
    rect(steeple-10,h-86,20,86,0,ink)
    triangle(steeple-13,h-83,steeple,h-146,steeple+13,h-83,ink)
    circle(steeple,h-74,4,light)
    for i = 0, floor(w/39) do
        local x = i*39-4
        if x < w*0.42 or x > w*0.67 then
            local y = h-31-(i*23%33)
            local wall = i%2 == 0 and ink or 0x172f4a
            rect(x,y,40,h-y,0,wall)
            if i%3 == 0 then
                for j = 1, 4 do rect(x+4*j,y-6*j,40-8*j,7,0,wall) end
            else
                triangle(x-2,y,x+20,y-16,x+42,y,wall)
                rect(x+28,y-16,5,16,0,wall)
            end
            for j = 1, 3 do
                local lit = (i*j+1)%5 < 2
                rect(x+j*10-3,y+8,5,9,1,lit and 0xffc581 or 0x35526b)
                rect(x+j*10-3,y+24,5,8,1,(i+j)%3 == 0 and 0xe7a673 or 0x253d53)
            end
        end
    end
    rect(0,h-4,w,5,0,night)
end

local function water(w, h, bottom, t)
    rect(0,h,w,bottom+1,0,night)
    gradient(w,h,h+bottom*0.60,0x264967,night)
    glow(w*0.53,h,w*0.34,88,0x7ceed2aa)
    for i = 1, 97 do
        local y = h+1+(i*41%97)^2*0.013
        local x = (i*983)%w+6*sin(1.7*t+i)
        rect(x,y,5+i%17,1.3,0,0x506293a5)
    end
    for i = 1, 40 do
        local x = (i*39)%w
        local y = h + (i*67%23)
        rect(x+3*cos(t*2+i), y, 2+i%8, 1.6, 0, 0x80ffc581)
    end
end

local function ferry(x, y, t)
    overlay.push(x,y+1.4*sin(t*2),0.94)
    rect(-50,-22,96,19,1,0xdeb89c)
    rect(-28,-33,55,12,1,0xffd69f)
    rect(-34,-35,66,4,0,ink)
    rect(-20,-48,5,15,0,ink)
    line(12,-34,12,-60,2,ink)
    triangle(12,-60,12,-52,-2,-57,0xff8974)
    for i = -2, 2 do rect(9*i-4,-31,6,8,0,ink) end
    for i = -5, 4 do rect(9*i,-19,6,8,0,ink) end
    rect(-55,-10,101,12,0,night)
    triangle(46,2,45,-10,63,-13,night)
    triangle(46,2,60,-2,63,-13,night)
    line(-53,-6,57,-6,2,0xd66a51)
    for i = 1, 9 do
        local offset = (t*25+i*11)%72
        rect(-45-offset,2+i%4*3,10+i%6,1.7,0,0x7592c6cb)
    end
    rect(-49,2,113,2,0,0x9ca6c8c8)
    overlay.pop()
end

return function(w, h, t)
    local scale = math.min(w/1040, h/760)
    local width, horizon = w/scale, h*0.65/scale
    overlay.clear(night)
    overlay.push(0,0,scale)
    sky(width,horizon,t)
    waterfront(width,horizon)
    water(width,horizon,h/scale-horizon,t)
    overlay.push(width*0.78,horizon,1)
    beacon(t)
    overlay.pop()
    ferry((width*0.47+t*28)%(width+220)-110,horizon+40,t)
    overlay.pop()
end
