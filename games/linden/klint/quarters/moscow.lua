local M = require("games.linden.scenery.materials")
local petrol, brass = M.iron+0x17484d, M.iron+0xcf9952
local jade, cream = M.iron+0x40988c, M.iron+0xffe6af
local clay, saffron = M.iron+0xb44832, M.iron+0xf2a539
local timber = M.exterior(M.planks)+0x80462d

-- Enamel wedges and a raised sun share the same centre on the brass sill.
local function sunrise(k, x, y, z, width, height, color)
    k:box(x,y,z,width,height,0.07,petrol)
    local left, bottom = x-width/2, y-height/2
    local front = z+0.042
    for i = 0, 6, 2 do
        local u = left+i*width/7
        k:tri(x,bottom,front, u+width/7,bottom+height,front, u,bottom+height,front,
            (i==0 or i==6) and jade or color)
    end
    local radius = height*0.68
    local u,v = x+radius,bottom
    for i = 1, 8 do
        local a = i*math.pi/8
        local p,q = x+radius*math.cos(a),bottom+radius*math.sin(a)
        k:tri(x,bottom,front+0.01, u,v,front+0.01, p,q,front+0.01,saffron)
        u,v = p,q
    end
    if k.detail == 0 then
        k:box(x,bottom,z+0.055,width,0.046,0.05,brass)
        for i = -2, 2 do
            k:box(x+i*width/6,y,z+0.058,0.018,height,0.017,petrol)
        end
    end
end

-- Stay above the roller shutters and outside the door phones and canopy supports.
local function entrance(k, b, color)
    for s = -1, 1, 2 do
        local w = b.w/2-3.1
        local x = s*(2.1+w/2)
        k:box(x,3.8,0.19,w,0.31,0.23,petrol)
        k:box(x,3.88,0.32,w,0.06,0.06,color)
        local u = s*1.98
        k:box(u,2.1,0.14,0.21,1.66,0.34,petrol)
        k:box(u,2.15,0.37,0.14,1.04,0.15,0x01ffce83)
        if k.detail == 0 then
            for i = -1, 1 do
                k:box(u,2.15+i*0.51,0.37,0.24,0.065,0.24,brass)
            end
        end
    end
end

-- Match the landings of the existing Ashbank apartment blocks.
local function floorPitch(b)
    local rise = b.h-0.39-4.12
    return rise/math.floor(rise/3.2+0.5)
end

local function tower(k, b)
    entrance(k,b,brass)
    local pitch = floorPitch(b)
    for s = -1, 1, 2 do
        k:box(s*2.52,4.12+3*pitch,1.08,0.31,6*pitch,0.26,petrol)
        k:box(s*2.52,4.12+3*pitch,1.22,0.064,6*pitch,0.05,brass)
    end
    sunrise(k,0,3.83,1.05,5.1,0.77,cream)
    for floor = 1, 6 do
        local y = 4.12+floor*pitch
        k:box(0,y,0.97,4.8,0.21,0.26,petrol)
        k:box(0,y,1.11,4.8,0.052,0.05,brass)
    end
    local half = b.w/2-0.12
    for s = -1, 1, 2 do
        sunrise(k,s*half*0.6,4.63,1.30,half*0.51-0.2,0.76,clay)
    end
end

local function flowers(k, x, y, color)
    k:box(x,y,1.48,1.54,0.28,0.42,timber)
    k:box(x,y+0.13,1.48,1.61,0.06,0.46,brass)
    for i = -1, 1 do
        local u = x+i*0.47
        k:oval(u,y+0.29,1.52,0.31,0.26,0.28,6,M.leaves+0x527432)
        if k.detail == 0 then
            k:ball(u+0.06,y+0.43,1.68,0.12,color)
            k:ball(u-0.11,y+0.28,1.77,0.09,color)
        end
    end
end

local function trellis(k, x, y)
    for s = -1, 1, 2 do
        k:box(x+s*0.58,y+1,1.32,0.05,2.1,0.1,timber)
        for i = 0, 1 do
            k:rod(x+s*0.58,y+i,1.32, x-s*0.58,y+i+1,1.32,0.032,timber)
        end
    end
    if k.detail > 0 then return end
    for i = 1, 9 do
        local u = x+0.58-1.16*math.abs(1-i/5)
        k:oval(u,y+i*0.2,1.38,0.22,0.28,0.17,5,M.leaves+0x557733)
    end
end

local function gardens(k, b, side, color)
    entrance(k,b,color)
    local half, pitch = b.w/2-0.12, floorPitch(b)
    for floor = 0, 4 do
        local x = side*half*0.6
        local y = 4.12+floor*pitch
        sunrise(k,x,y+0.51,1.30,half*0.51-0.2,0.76,color)
        local planter = -x+side*1.53
        if floor == 0 or floor == 2 then trellis(k,planter,y+0.91) end
        flowers(k,planter,y+0.89,floor%2==0 and clay or cream)
        if floor%2 == 0 then side = -side end
    end
end

local function terraces(k, b)
    entrance(k,b,clay)
    local half, pitch = b.w/2-0.12, floorPitch(b)
    for floor = 0, 6, 2 do
        local y = 4.12+floor*pitch
        k:box(0,y,1.39,half*1.78+0.48,0.29,0.14,petrol)
        sunrise(k,0,y,1.48,7.2,0.91,cream)
        for s = -1, 1, 2 do
            k:box(s*half*0.56,y,1.49,half*0.65,0.09,0.07,brass)
        end
    end
end

return {
    ["34 Chain Street"] = tower,
    ["36 Chain Street"] = function(k,b) gardens(k,b,1,cream) end,
    ["47 East Cut Avenue"] = function(k,b) gardens(k,b,-1,clay) end,
    ["49 East Cut Avenue"] = terraces,
}
