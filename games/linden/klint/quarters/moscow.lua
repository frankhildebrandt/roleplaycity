local M = require("games.linden.scenery.materials")
local Crate = require("games.linden.scenery.planter.crate")
local sill = require("games.linden.scenery.planter.sill")
local plans = require("games.linden.klint.sills").moscow
local petrol, brass = M.iron+0x17484d, M.iron+0xcf9952
local jade, cream = M.iron+0x40988c, M.iron+0xffe6af
local clay, saffron = M.iron+0xb44832, M.iron+0xf2a539
local timber = M.exterior(M.planks)+0x80462d
local blossoms = {[clay]=plans.clay, [cream]=plans.cream}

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

local function flowers(k, x, y, z, color)
    k:box(x,y,z,1.54,0.28,0.42,timber)
    k:box(x,y+0.13,z,1.61,0.06,0.46,brass)
    local earth = k:at(x,y+0.166,z)
    Crate.bed(earth,1.46,0.34,0,M.soil+0x493024)
    sill(earth,1.46,blossoms[color])
end

-- The balconies of the real flats carry the suns, planters stand on every second rail.
local function balconies(k, b, bright, bloom)
    local home = b.homes
    for n = 1, home.top do
        for i,s in ipairs(home.plans[n].spaces) do
            if s.kind=="balcony" and s.z1>0 then
                local x,y,z = (s.x1+s.x2)/2,home.heights[n],s.z2-home.d/2-0.06
                sunrise(k,x,y+0.51,z,(s.x2-s.x1)*0.7,0.74,n%2==0 and bright or clay)
                if (n+i)%2==0 then flowers(k,x,y+1.04,z-0.02,bloom) end
            end
        end
    end
    for _,d in ipairs(home.plans[0].doors) do
        for side = -1, d.street and d.z>0 and 1 or -2, 2 do
            local x = d.x+side*(d.width/2+0.46)
            k:box(x,2.1,0.1,0.21,1.66,0.24,petrol)
            k:box(x,2.15,0.25,0.14,1.04,0.1,0x01ffce83)
            if k.detail==0 then for i=-1,1 do k:box(x,2.15+i*0.51,0.25,0.24,0.065,0.18,brass) end end
        end
    end
end

return {
    ["34 Chain Street"] = tower,
    ["36 Chain Street"] = function(k,b) balconies(k,b,cream,clay) end,
    ["47 East Cut Avenue"] = function(k,b) balconies(k,b,saffron,cream) end,
    ["49 East Cut Avenue"] = function(k,b) balconies(k,b,jade,clay) end,
}
