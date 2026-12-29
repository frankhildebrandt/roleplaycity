local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local white, gilt, blush = 0xfff1d4, 0xe7b758, 0xd97a78
local jade, ivory = 0x35685e, 0xfff5dd
local flowers = {0xef847b, 0xffeadb, 0xdf5169, 0xffb792}
local posts = {}

-- Eight open sides leave room for the couple, the officiant and the photographer.
for i = 0, 7 do
    local angle = (i+0.5)*math.pi/4
    if i == 0 or i == 7 then angle = i == 0 and 0.686 or -0.686 end
    posts[i+1] = {0.39,0.39,3.55, x=3.36*math.sin(angle), z=3.36*math.cos(angle)}
end

-- Curl the petal tips away from the darker foliage behind them.
local function flower(k, x, y, z, size, seed)
    local tint = flowers[seed%4+1]
    local function point(i)
        local a = seed + i*math.pi/10
        local r = size*(i%4 == 0 and 0.42 or (i%2 == 0 and 1 or 0.89))
        return x+r*math.cos(a),y+r*math.sin(a),z+r*0.33
    end
    local u,v,w = point(0)
    for i = 1, 20 do
        local a,b,c = point(i)
        k:tri(x,y,z, u,v,w, a,b,c,tint)
        u,v,w = a,b,c
    end
end

local function bloom(k, x, y, z, i)
    k:oval(x,y,z, 0.21,0.16,0.16,5,i%2 == 0 and jade or 0x588154)
    if k.detail == 1 then
        k:oval(x,y,z+0.13, 0.133,0.111,0.095,5,flowers[i%4+1])
        return
    end
    flower(k,x,y,z+0.158,0.147,i)
    flower(k,x+math.cos(i)*0.154,y+math.sin(i)*0.132,z+0.12,0.106,i+1)
    k:oval(x,y,z+0.182, 0.038,0.038,0.024,4,gilt)
end

local function arch(k)
    local x, y, z = posts[1].x, 2.18, posts[1].z+0.125
    for s = -1, 1, 2 do
        k:rod(s*x,0.26,z, s*x,y,z, 0.088,jade)
        if k.detail < 2 then
            for i = 1, 8 do bloom(k,s*(x+math.sin(i)*0.065),0.29+i*0.225,z,i) end
        end
    end
    local start, steps = x, k.detail == 2 and 10 or 24
    for i = 1, steps do
        local a = i*math.pi/steps
        local u, v = start*math.cos(a), 2.18 + 1.01*math.sin(a)
        k:rod(x,y,z, u,v,z, 0.102,jade)
        if k.detail < 2 then bloom(k,(x+u)/2,(y+v)/2,z,i) end
        x, y = u, v
    end
end

local function pavilion(k)
    k:post(0,-0.06,0, 3.64,0.086,C.pine,3.64,16)
    for i, p in ipairs(posts) do
        local x, z = p.x, p.z
        local u, v = posts[i%8+1].x, posts[i%8+1].z
        k:box(x,1.76,z, 0.186,3.52,0.186,white)
        k:rod(x,3.46,z, u,3.46,v, 0.142,white)
        if k.detail < 2 then
            k:box(x,0.18,z, 0.337,0.35,0.337,white)
            k:box(x,0.359,z, 0.37,0.068,0.37,gilt)
            k:box(x,3.27,z, 0.352,0.198,0.352,white)
            k:rod(x,3.59,z, 0,5.04,0, 0.06,C.wood)
            if i ~= 8 then
                k:rod(x,3.26,z, (x+u)/2,2.95,(z+v)/2, 0.053,blush)
                k:rod(u,3.26,v, (x+u)/2,2.95,(z+v)/2, 0.053,blush)
            end
        end
    end
    k:post(0,3.48,0, 3.83,0.16,white,3.8,16)
    k:post(0,3.64,0, 3.83,1.11,jade,0.99,16)
    k:post(0,4.75,0, 0.87,0.58,white,0.87,8)
    k:post(0,5.33,0, 1.11,0.88,jade,0.04,8)
    k:ball(0,6.25,0, 0.153,gilt)
    if k.detail < 2 then
        for i = 0, 7 do
            local face = k:at(0,0,0,i*45)
            face:box(0,5.035,0.822, 0.41,0.397,0.12,0x18ffdc90)
            face:rod(0,3.69,3.8, 0,4.77,0.99, 0.036,0x85aa8e)
        end
        k:post(0,2.93,0, 0.031,0.55,gilt)
        k:ball(0,2.81,0, 0.207,0x18ffda88)
    end
    arch(k)
end

-- Keep the certificate and rings on the table and the centre aisle free for the procession.
local function registry(k)
    k:box(0,0.897,0, 1.57,0.103,0.698,white)
    for s = -1, 1, 2 do k:box(s*0.642,0.433,0, 0.111,0.866,0.59,white) end
    if k.detail > 0 then return end
    k:box(-0.15,0.966,0, 0.558,0.035,0.336,jade)
    for s = -1, 1, 2 do
        local x = -0.15+s*0.132
        Paint.sheet(k,x,0.986,0,0.253,0.312,ivory)
        for i = 1, 5 do Paint.sheet(k,x,0.988,i*0.031-0.083,0.17,0.005,jade) end
        k:loop(0.464+s*0.058,0.984,0, 0.043,0.043,0.012,gilt,false)
    end
    k:box(0.465,0.959,0, 0.275,0.021,0.184,blush)
    k:post(-0.601,0.949,-0.063, 0.063,0.095,C.navy,0.044,6)
    k:rod(-0.6,1.039,-0.063, -0.714,1.361,-0.063, 0.011,gilt)
    Paint.face(k,-0.689,1.287,-0.063,0.062,0.193,ivory,21)
end

local function pew(k)
    k:box(0,0.424,0, 2.32,0.135,0.595,white)
    k:box(0,0.788,0.258, 2.32,0.319,0.094,white)
    if k.detail < 2 then Paint.face(k,0,0.9,0.308, 2.31,0.032,gilt) end
    for s = -1, 1, 2 do
        k:box(s*0.949,0.221,0, 0.116,0.44,0.556,white)
        if k.detail < 2 then
            k:box(s*0.95,0.677,0.249, 0.116,0.58,0.134,white)
            k:box(s*0.95,0.787,0.32, 0.14,0.347,0.039,blush)
            if k.detail == 0 then bloom(k,s*0.95,0.852,0.359,3) end
        end
    end
end

local function aisle(k)
    Paint.sheet(k,0,0.038,0, 1.55,10.4,0xb35152)
    if k.detail == 2 then return end
    for s = -1, 1, 2 do
        Paint.sheet(k,s*0.696,0.042,0, 0.044,10.4,gilt)
        for i = 1, 17 do
            Paint.sheet(k,s*(0.62+0.121*math.sin(i*1.63)),0.046,i*0.582-5.3, 0.072,0.078,ivory,i*32)
        end
    end
end

local function welcome(k)
    k:box(0,1.321,0, 2.273,0.784,0.135,jade)
    for s = -1, 1, 2 do
        k:box(s*0.993,0.489,0, 0.091,1.051,0.13,white)
        k:box(s*0.993,0.067,0, 0.188,0.151,0.442,white)
        if k.detail < 2 then
            k:box(0,1.321+s*0.342,0.072, 2.207,0.024,0.023,gilt)
            k:loop(s*0.07,1.497,0.104+s*0.014, 0.104,0.104,0.013,gilt,true,10)
            if k.detail == 0 then bloom(k,s*1.013,1.631,0.118,2) end
        end
    end
end

return {
    models = {
        summer_welcome = {2.28,0.45,1.73, draw = welcome, sign = {1.211,0.098,0.178}},
        summer_pavilion = {parts = posts, draw = pavilion, light = {2.7,0,7.7}},
        summer_registry = {1.57,0.7,0.97, draw = registry},
        summer_pew = {2.32,0.72,0.98, seat = 0.55, draw = pew},
        summer_aisle = {parts = {}, draw = aisle},
    },
    place = function(put)
        put("summer_pavilion",0,-13)
        put("summer_registry",0,-14.5)
        put("summer_aisle",0,-6.8)
        put("summer_welcome",-3.49,-1,0,"DÜNENVERSPRECHEN")
        for s = -1, 1, 2 do
            for i = 0, 2 do put("summer_pew",s*2.39,-3.05-i*2.4) end
            put("box",s*4.74,-5.45,90)
            put("lantern",s*4.69,-8.32)
        end
    end,
}
