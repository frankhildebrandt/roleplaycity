local M = require("games.linden.scenery.materials")
local Glass = require("games.linden.klint.breakers.glazing")
local Site = require("games.linden.klint.breakers.flint.site")
local wood,metal = M.planks+0xb37a4e,M.iron+0x21242a
local glass,rail,partition = Glass.solar(220),Glass.screen(177),Glass.screen(220)
local stone,linen = M.concrete+0x605e58,M.plaster+0xf0e9dc
local trim = M.plaster+0x36393a

return function(box,wall,door)
    local function windows(y,a,b,z,side,h,pane)
        h = h or 3.01
        local count = math.ceil((b-a)/2.24)
        local function panel(x,w,d,color,place)
            if side then place(z,y+h/2,x,d,h,w,color)
            else place(x,y+h/2,z,w,h,d,color) end
        end
        panel((a+b)/2,b-a-0.06,Glass.thickness,pane or glass,wall)
        for i=0,count do panel(a+(b-a)*i/count,0.078,0.125,metal,box) end
    end

    local function opening(n,x,z,w,h,style,travel,top)
        local y = Site.levels[n].y
        for sign=-1,1,2 do wall(x+sign*(w/2+0.035),y+h/2,z,0.07,h,0.18,metal) end
        local glazed = style=="steel"
        local infill = glazed and (n==0 and partition or glass) or wood
        wall(x,y+(h+top)/2,z,w+0.14,top-h,glazed and Glass.thickness or 0.14,infill)
        door(n,x,z+(style=="crown" and 0.235 or 0.155),w,h,style,travel)
    end

    local function railing(n)
        local level = Site.levels[n]
        local a,b,c,d = unpack(level)
        local y = level.y
        a,b,c,d = a+0.12,b-0.12,c+0.12,d-(n==1 and 0.07 or 0.12)
        for _,z in ipairs({c,d}) do
            wall((a+b)/2,y+0.54,z,b-a,1.08,0.034,rail)
            box((a+b)/2,y+1.08,z,b-a,0.05,0.062,metal)
            local count = math.ceil((b-a)/1.82)
            for i=0,count do box(a+(b-a)*i/count,y+0.54,z,0.03,1.08,0.048,metal) end
        end
        for _,x in ipairs({a,b}) do
            wall(x,y+0.54,(c+d)/2,0.04,1.08,d-c,rail)
            box(x,y+1.08,(c+d)/2,0.062,0.05,d-c,metal)
        end
    end

    local function screen(x,y,z,w)
        local n = math.floor(w/0.24)
        for i=1,n do box(x+(i-(n+1)/2)*w/n,y+1.5,z,0.093,3,0.27,wood,24) end
    end

    box(0,-3.32,0,17,6.6,14,stone)
    box(0,-0.01,0,17,0.02,14,M.concrete+0xe2dac8).tiled = true
    for _,x in ipairs({-8.18,8.18}) do windows(0,-6.645,6.645,x,true) end
    windows(0,-8.18,8.18,-6.645)
    windows(0,-8.18,-1.72,6.645)
    windows(0,1.72,8.18,6.645)
    wall(-1.35,1.505,6.78,0.74,3.01,0.42,wood)
    wall(1.11,1.505,6.78,1.22,3.01,0.42,wood)
    opening(0,-0.24,6.91,1.36,2.77,"crown",-1.45,3.01)
    box(0.73,1.39,7.004,0.46,2.78,0.042,0x354648)
    box(-1.26,1.6,7.035,0.105,0.97,0.1,0x18ffdda4)
    for i=1,5 do box(1.05+i*0.095,1.49,7.04,0.055,2.98,0.12,metal) end
    screen(5.145,0,6.82,4.63)

    -- The study borrows daylight through its glazed wall to the hall.
    wall(-1.85,1.505,-4.21,0.14,3.01,4.87,linen)
    wall(3.55,1.505,-4.21,0.14,3.01,4.87,wood)
    windows(0,-1.85,0.16,-1.78,false,3.01,partition)
    windows(0,1.54,3.55,-1.78,false,3.01,partition)
    opening(0,0.85,-1.78,1.24,2.4,"steel",1.33,3.01)
    wall(-8.04,1.505,-3.46,0.14,3.01,4.85,linen)
    wall(8.04,1.505,3.45,0.14,3.01,4.62,stone)

    -- Preserve the gabled wing and use the timber core for the two stair flights.
    local y,edge = Site.levels[1].y,Site.galleryEdge
    wall(-3.06,6.426,-0.12,10.09,0.338,13.56,trim)
    box(-3.06,6.255,-0.12,9.34,0.018,12.79,linen)
    -- Recess the shutters behind the glass to keep the narrow balcony clear.
    screen(-6.035,y,5.95,2.21)
    windows(y,-7.735,edge,6.13,false,2.91)
    windows(y,-7.735,edge,-6.52,false,2.91)
    windows(y,-6.52,6.13,-7.735,true,2.91)
    windows(y,-6.52,-0.77,edge,true,2.91)
    windows(y,1.47,6.13,edge,true,2.91)
    windows(y,edge,3.4,-0.77,false,2.91)
    wall(2.51,6.426,0.35,1.8,0.338,2.24,trim)
    wall(3.4,y+1.72,-3.22,0.15,3.44,4.9,wood)
    wall(5.525,y+1.72,-5.67,4.25,3.44,0.16,wood)
    wall(7.65,y+1.72,-2.1,0.15,3.44,7.14,wood)
    windows(y,edge,4.05,1.47,false,2.91)
    opening(1,4.82,1.47,1.4,2.46,"steel",1.48,3.44)
    wall(6.62,y+1.72,1.47,2.06,3.44,0.16,wood)
    wall(3.4,y+3.16,0.35,0.16,0.56,2.24,wood)
    wall(3.76,y+3.16,1.47,0.72,0.56,0.16,wood)
    railing(1)
    railing(2)

    -- Two private bedrooms share a gallery. Opaque linings stop below the clerestories.
    local mid = y+1.455
    wall(-3.15,mid,-4.11,0.14,2.91,4.82,linen)
    wall(-3.06,y+1.13,-6.42,9.33,2.26,0.11,wood)
    for _,x in ipairs({-7.63,1.51}) do wall(x,y+1.13,-4.1,0.11,2.26,4.8,linen) end
    for _,span in ipairs({{-7.735,-4.88},{-3.58,-0.65},{0.65,edge}}) do
        wall((span[1]+span[2])/2,mid,-1.7,span[2]-span[1],2.91,0.14,linen)
    end
    opening(1,-4.23,-1.7,1.16,2.32,"privacy",-1.24,2.91)
    opening(1,0,-1.7,1.16,2.32,"privacy",-1.24,2.91)
    for _,z in ipairs({0.04,4.02}) do wall(-5.91,mid,z,3.65,2.91,0.14,linen) end
    wall(-7.63,y+1.15,2.03,0.11,2.3,4,linen)
    wall(-6.95,y+1.57,0.252,0.89,1.02,0.032,partition)
    box(-6.51,y+1.57,0.252,0.028,1.02,0.038,metal)
    wall(-4.12,mid,0.53,0.14,2.91,1.04,linen)
    wall(-4.12,mid,3.16,0.14,2.91,1.72,linen)
    wall(-4.12,y+2.615,1.675,0.14,0.59,1.25,wood)
    door(1,-3.965,1.675,1.25,2.32,"privacy",-1.34,90)
end
