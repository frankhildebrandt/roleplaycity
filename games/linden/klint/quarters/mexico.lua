local M = require("games.linden.scenery.materials")
local Patina = require("games.linden.klint.quarters.patina")
local Paint = require("games.linden.scenery.traces.paint")
local paint = M.exterior(M.plaster)
local cobalt, jade, clay = paint+0x20426b, paint+0x148783, paint+0xc34c31
local ivory, maize, pink = paint+0xffebbc, paint+0xffb52d, paint+0xd93268
local iron = M.iron+0x283335

-- A painted ferry rounding the headland in the empty seventh bay on the west wall.
local function harbour(k, b)
    local wall = k:at(-b.w/2,0,-b.d*0.65,-90)
    wall:box(0,2.06,-0.067, 3.08,3.2,0.12,clay)
    wall:rod(0.47,2.61,0, 0.47,2.61,0.012,0.83,maize,20)
    wall:tri(-1.54,1.56,0.024, 1.54,1.56,0.024, -1.54,2.81,0.024,cobalt)
    wall:box(0,1.02,0.044, 3.08,1.12,0.025,jade)
    wall:box(-0.19,2.02,0.066, 0.24,0.61,0.03,cobalt)
    wall:box(-0.05,1.79,0.089, 1.35,0.39,0.034,ivory)
    wall:box(-0.02,1.64,0.112, 2.19,0.12,0.028,maize)
    wall:tri(-1.11,1.58,0.12, -0.75,1.24,0.12, 1.07,1.58,0.12,cobalt)
    wall:tri(-0.75,1.24,0.12, 0.58,1.24,0.12, 1.07,1.58,0.12,cobalt)
    if k.detail > 0 then return end
    Patina.chip(wall,-0.73,0.68,0.063,0.89,0.162,M.plaster+0xd8b284)
    Patina.chip(wall,1.12,0.597,0.063,0.53,0.117,M.plaster+0xb89668)
    for i=-2,2 do wall:box(i*0.24-0.05,1.84,0.114, 0.15,0.15,0.018,cobalt) end
    for i=0,5 do
        local x = -1.5+i*0.5
        wall:tri(x,0.75,0.074, x+0.5,0.75,0.074, x+0.4,1.04,0.074,ivory)
    end
end

-- Leave the shutter vent exposed above the painted steel slats.
local function shutter(k, ground, flower)
    local face = k:at(-6.97,1.34,0.135)
    face:box(0,0,-0.023, 2.59,1.68,0.066,ground)
    if flower then
        for i=1,12 do
            local a = i*math.pi/6
            face:tri(0,0,0.022, 1.18*math.cos(a),0.78*math.sin(a),0.022,
                1.18*math.cos(a+0.42),0.78*math.sin(a+0.42),0.022,i%2==0 and maize or ivory)
        end
        face:rod(0,0,0.026, 0,0,0.042,0.29,clay,12)
    else
        face:tri(-1.18,-0.72,0.022, 0.5,0.17,0.022, -0.22,0.1,0.022,jade)
        face:tri(-0.24,-0.18,0.034, 0.13,0.22,0.034, -0.99,0.77,0.034,maize)
        face:tri(-0.24,-0.18,0.046, -0.48,0.13,0.046, -1.12,0.25,0.046,clay)
        face:tri(0.34,0.16,0.036, 1.2,-0.11,0.036, 0.34,0.31,0.036,ivory)
        face:rod(0.32,0.2,0.04, 0.32,0.2,0.058,0.24,jade,10)
        if k.detail == 0 then face:rod(0.39,0.26,0.06, 0.39,0.26,0.07,0.048,ivory) end
    end
end

-- A continuous limewash behind the original grilles, with a glazed diamond border.
local function surround(k, x, width, base, tile)
    k:box(x,2.06,-0.067, width,3.23,0.106,base)
    k:box(x,3.29,0.008, width,0.49,0.065,tile)
    k:box(x,0.62,0.024, width,0.21,0.049,tile)
    local count = math.floor(width/0.61)
    for i=1,count do
        local u = x+width*((i-0.5)/count-0.5)
        for s=-1,1,2 do
            k:tri(u-s*0.27,3.29,0.054, u+s*0.27,3.29,0.054, u,3.29+s*0.21,0.054,ivory)
        end
        if k.detail == 0 then k:box(u,3.29,0.064, 0.135,0.135,0.014,maize) end
    end
end

-- Wire staples bridge a crack in the terracotta just below the yellow rim.
local function repair(k,x)
    local split = M.wear+0x663124
    Paint.face(k,x,0.739,0.501,0.023,0.125,split,22)
    Paint.face(k,x+0.008,0.61,0.507,0.018,0.159,split,-13)
    for i=0,1 do k:box(x,0.735-i*0.127,0.507,0.146,0.024,0.026,iron) end
    Patina.chip(k,x,0.813,0.531,0.22,0.016,clay)
end

-- Shallow troughs clip onto the street grilles and projecting oriel sills.
local function flowers(k, x, colour, index)
    k:box(x,0.69,0.29, 2.12,0.32,0.41,clay)
    k:box(x,0.84,0.29, 2.23,0.086,0.47,maize)
    if k.detail==0 then
        if index%3~=0 then
            Patina.runs(k,x+(index%4-2)*0.33,0.797,0.501,0.162+index%5*0.022,M.wear+0x873727)
        end
        if index==1 then repair(k,x+0.41) end
    end
    for i=-2,2 do
        local u = x+i*0.39
        local y = 0.94+0.08*math.sin(i*4+x)
        k:oval(u,y,0.4,0.32,0.19,0.23,5,M.leaves+0x49713a)
        k:ball(u+0.08,y+0.11,0.53,0.14,colour)
        if k.detail == 0 then
            k:ball(u-0.14,y+0.02,0.59,0.085,colour)
            k:ball(u,y+0.15,0.63,0.042,ivory)
        end
    end
end

-- The canvas clears the fire escape on the other half of the house.
local function shade(k)
    for i=0,10 do
        local x = 2.3+i*0.52
        local colour = M.wear+(i%2==0 and 0x167976 or 0xf3cb84)
        k:tri(x,3.63,-0.04, x,3.17,1.46, x+0.52,3.17,1.46,colour)
        k:tri(x,3.63,-0.04, x+0.52,3.17,1.46, x+0.52,3.63,-0.04,colour)
        k:tri(x,3.63,-0.04, x+0.52,3.17,1.46, x,3.17,1.46,colour)
        k:tri(x,3.63,-0.04, x+0.52,3.63,-0.04, x+0.52,3.17,1.46,colour)
        k:hem(3.17, function()
            k:box(x+0.26,3.085,1.46, 0.52,0.17,0.038,colour)
            if k.detail == 0 then
                k:tri(x,3,1.475, x+0.26,2.89,1.475, x+0.52,3,1.475,colour)
            end
        end)
    end
    k:box(5.16,3.14,1.4, 5.72,0.06,0.069,iron)
    for _,x in ipairs({2.32,8}) do k:rod(x,2.46,0,x,3.14,1.4,0.035,iron) end
end

-- The walk-ups with flats keep the colours of the street: tiled window frames and flowers where people live.
local function windows(k, b, base, tile, colour)
    local count = 0
    for n=0,2 do
        for i,o in ipairs(b.homes.plans[n].openings) do
            if o.face=="front" and (n==0 or (i+n)%3==0) then
                local w,h = o.width,o.high-o.low
                for s=-1,1,2 do k:box(o.at+s*(w/2+0.13),o.low+h/2,0.03, 0.2,h,0.08,base) end
                k:box(o.at,o.high+0.26,0.045, w+0.62,0.24,0.09,tile)
                for j=-1,1 do k:box(o.at+j*w*0.36,o.high+0.26,0.095, 0.13,0.13,0.014,maize) end
                count = count+1
                flowers(k:at(o.at,o.low-0.92,0),0,(i+n)%2==0 and colour or ivory,count)
            end
        end
    end
end

-- Repeat the awning colours in the low tile course, with a missing shard at the end.
local function border(k)
    for i=0,5 do
        local x = 2.45+i*0.38
        k:tri(x-0.17,0.619,0.055, x,0.537,0.055, x+0.17,0.619,0.055,ivory)
        if i<5 then k:tri(x-0.17,0.619,0.055, x+0.17,0.619,0.055, x,0.701,0.055,jade) end
    end
    Patina.chip(k,4.36,0.722,0.061,0.41,0.128,M.concrete+0xad8056)
end

return {
    ["1 Chain Street"] = function(k,b)
        harbour(k,b)
        shutter(k,cobalt,false)
        surround(k,-3.65,3.13,clay,jade)
        surround(k,5.19,6.21,clay,jade)
    end,
    ["3 Chain Street"] = function(k,b) windows(k,b,ivory,cobalt,pink) end,
    ["5 Chain Street"] = function(k)
        for s=-1,1,2 do surround(k,s*5.19,6.21,maize,clay) end
        shade(k)
        flowers(k:at(7.36,4,0.72),0,clay,1)
        if k.detail==0 then border(k) end
    end,
    ["6 Chain Street"] = function(k,b) windows(k,b,jade,clay,maize) end,
}
