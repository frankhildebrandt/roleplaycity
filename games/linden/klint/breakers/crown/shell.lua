local M = require("games.linden.scenery.materials")
local Glass = require("games.linden.klint.breakers.glazing")
local Site = require("games.linden.klint.breakers.crown.site")
local wood,metal = M.planks+0x7d4631,M.iron+0x394845
local glass,rail = Glass.solar(207),Glass.screen(192)
local stone,linen = M.concrete+0x786f65,M.plaster+0xe2d8c6
local height = Site.pitch-0.34

return function(box,wall,door)
    local function windows(y,a,b,z,side)
        local count = math.ceil((b-a)/2.22)
        local step = (b-a)/count
        local function panel(x,w,d,color,place)
            if side then place(z,y+height/2,x,d,height,w,color)
            else place(x,y+height/2,z,w,height,d,color) end
        end
        panel((a+b)/2,b-a-0.06,Glass.thickness,glass,wall)
        for i=0,count do panel(a+i*step,0.078,0.125,metal,box) end
    end

    local function doorway(n,x,z,w,h,style,travel)
        local y = n*Site.pitch
        for sign=-1,1,2 do wall(x+sign*(w/2+0.035),y+h/2,z,0.07,h,0.18,metal) end
        local glazed = style=="steel"
        local infill = n==0 and wood or glazed and glass or linen
        wall(x,y+(h+height)/2,z,w+0.14,height-h,glazed and Glass.thickness or 0.13,infill)
        door(n,x,z+(n==0 and 0.23 or 0.145),w,h,style,travel)
    end

    local function pavilion(n,l,r,rear,front)
        local y = n*Site.pitch
        for _,x in ipairs({l,r}) do windows(y,rear,front,x,true) end
        windows(y,l,r,rear)
        if n==0 then
            windows(y,l,-1.72,front)
            windows(y,1.72,r,front)
            wall(-1.35,1.505,6.78,0.74,height,0.42,wood)
            wall(1.17,1.505,6.78,1.1,height,0.42,wood)
            doorway(0,-0.18,6.91,1.48,2.77,"crown",-1.56)
            box(0.82,1.38,7.011,0.43,2.76,0.042,0x354648)
            box(-1.28,1.58,7.02,0.105,0.97,0.1,0x18ffdda4)
            for i=1,5 do box(1.05+i*0.095,1.48,7.04,0.055,2.96,0.12,metal) end
        else
            local x = n==1 and 1.4 or 0.6
            windows(y,l,x-0.76,front)
            windows(y,x+0.76,r,front)
            doorway(n,x,front,1.46,2.45,"steel",-1.51)
        end
    end

    local function balcony(n)
        local l,r,a,b = unpack(Site.levels[n])
        local y = n*Site.pitch
        l,r,a,b = l+0.13,r-0.13,a+0.13,b-0.13
        for _,z in ipairs({a,b}) do
            wall((l+r)/2,y+0.54,z,r-l,1.08,0.035,rail)
            box((l+r)/2,y+1.08,z,r-l,0.047,0.06,metal)
            local count = math.ceil((r-l)/1.84)
            for i=0,count do box(l+(r-l)*i/count,y+0.54,z,0.035,1.08,0.047,metal) end
        end
        for _,x in ipairs({l,r}) do
            wall(x,y+0.54,(a+b)/2,0.035,1.08,b-a,rail)
            box(x,y+1.08,(a+b)/2,0.06,0.047,b-a,metal)
        end
    end

    local function slats(x,y,z,w)
        local count = math.floor(w/0.24)
        for i=1,count do box(x+(i-(count+1)/2)*w/count,y+1.5,z,0.096,3,0.26,wood) end
    end

    -- Original copper villa, with its stepped pavilions, stone pier and two timber screens.
    box(0,-5.185,0,18,10.31,14,stone)
    box(0,-0.015,0,18,0.03,14,M.flags+0xbdb6a8)
    pavilion(0,-8.68,8.68,-6.645,6.645)
    pavilion(1,-8.4,8.4,-6.395,4.455)
    pavilion(2,-3.168,7.632,-6.04,2.66)
    slats(5.395,0,6.82,4.98)
    slats(3.78,2*Site.pitch,2.83,4.32)
    for n=1,3 do balcony(n) end
    for n=0,1 do
        wall(-5.976,n*Site.pitch+height/2,4.78,3.24,height,0.22,stone)
        wall(-5.976,n*Site.pitch+height/2,-6.38,3.24,height,0.22,stone)
    end
    wall(-5.976,2*Site.pitch+1.505,-1,3.24,height,11.78,stone)

    -- Separate the bedrooms and bathroom from the shared gallery facing the balcony.
    local y = Site.pitch+height/2
    for _,x in ipairs({-2.85,0.65}) do wall(x,y,-3.06,0.14,height,6.62,linen) end
    for _,span in ipairs({{-8.4,-5.1},{-3.8,-1.75},{-0.45,1.8},{3.1,4.45}}) do
        wall((span[1]+span[2])/2,y,0.25,span[2]-span[1],height,0.14,linen)
    end
    for _,x in ipairs({-4.45,-1.1,2.45}) do doorway(1,x,0.25,1.16,2.32,"privacy",1.24) end
    -- Continue the low splash guard in glass, leaving the gallery side open for entry.
    wall(-2.31,Site.pitch+1.50,-0.881,0.81,1.05,0.028,Glass.screen(207))
    box(-1.905,Site.pitch+1.50,-0.881,0.026,1.05,0.032,metal)
    wall(-1.1,y,-6.29,3.5,height,0.1,linen)
    wall(-5.6,y,-6.28,5.44,height,0.1,linen)
    wall(Site.centre-Site.width,y,-0.41,0.085,height,1.33,linen)
    wall(-8.545,1.505,-1.6,0.15,height,4.62,stone)
    wall(8.53,1.505,2.65,0.13,height,4.6,wood)
    wall(-3.04,2*Site.pitch+1.505,-3.19,0.15,height,4.98,wood)
end
