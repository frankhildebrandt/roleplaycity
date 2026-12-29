local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local Yard = require("games.linden.places.cape.churchyard")
local belfry = require("games.linden.places.cape.belfry")
local plaster, oak, trim = M.plaster+0xe2d2ad, M.planks+0x604536, M.planks+0x965934
local stone, brass = M.rock+0x817c6c, 0xe7b657

local function rose(k, x, y, z)
    k:tube(x,y,z, x,y,z+0.146, 0.904,0.894,16,oak)
    k:tube(x,y,z+0.132, x,y,z+0.168, 0.766,0.766,16,0x1846788c)
    for i = 1, 8 do
        local a = i*math.pi/4
        local u, v = math.cos(a), math.sin(a)
        local radius = i%2 == 0 and 0.73 or 0.486
        k:tri(x-0.142*v,y+0.142*u,z+0.18, x+0.142*v,y-0.142*u,z+0.18,
              x+radius*u,y+radius*v,z+0.18,0x18ffb847)
    end
    k:tube(x,y,z+0.171, x,y,z+0.203, 0.18,0.18,8,brass)
end

-- The votive ship hangs above the centre aisle, clear of the standing camera.
local function cutter(k)
    for s = -1, 1, 2 do
        k:tube(0,3.68,0, s*1.23,3.778,0, 0.253,0.085,5,oak)
        k:box(0.564*s,4.556,0, 0.044,1.772,0.045,trim)
        k:box(0.564*s,6.53,0, 0.015,2.371,0.015,oak)
        k:tri(-0.51*s,3.951,0, 0.51*s,3.951,0, -0.51,5.261,0,0xeed6aa)
        k:tri(0.912-0.301*s,3.944,0, 0.912+0.301*s,3.944,0, 0.611,4.801,0,0xaf5837)
    end
    k:box(0,3.858,0, 2.215,0.073,0.36,brass)
end

local function nave(k)
    k:box(0,3.585,4.568, 7.212,0.166,0.162,oak)
    k:box(0,3.585,-5.546, 7.212,0.166,0.154,oak)
    k:box(0,0.023,0.817, 1.29,0.014,7.86,0x8c3f32)
    for s = -1, 1, 2 do
        k:box(s*0.577,0.032,0.817, 0.042,0.006,7.826,brass)
        for i = -1, 1 do
            k:box(s*3.646,2.03,i*3-0.4, 0.357,2.013,1.154,oak)
            k:box(s*3.646,2.03,i*3-0.4, 0.375,1.842,0.949,0x18fea65a)
            k:box(s*3.646,2.03,i*3-0.4, 0.409,1.858,0.074,oak)
            k:box(s*3.646,2.224,i*3-0.4, 0.409,0.074,1.037,oak)
        end
        for t = -1, 1, 2 do
            k:box(s*1.993,0.856,t*1.184+0.321, 2.487,0.116,0.138,trim)
        end
    end
    k:box(0,0.933,-4.169, 2.671,0.14,1.033,stone)
    k:box(0,1.016,-4.169, 0.821,0.037,1.106,0x477370)
    rose(k,0,2.415,-5.542)
    if k.detail > 0 then return end
    cutter(k)
    for s = -1, 1, 2 do
        for i = 0, 2 do
            local x, y = s*(0.62+0.231*i), 1.232+i*0.082
            k:tube(x,1.004,-4.08, x,y,-4.08, 0.067,0.067,6,0xffddb7)
            k:tube(x,y,-4.08, x+0.008,y+0.096,-4.08, 0.04,0,5,0x18ff9e38)
        end
    end
end

local function draw(k)
    belfry(k)
    if k.detail == 3 then
        k:box(0,1.437,-0.461, 7.558,4.324,10.472,plaster)
        return
    end
    Yard.draw(k)
    k:box(0,-0.068,-0.447, 7.628,0.163,10.663,M.flags+0xbfb099)
    if k.detail >= 2 then return end
    nave(k)
    rose(k,0.294,5.132,4.799)
    for s = -1, 1, 2 do
        k:box(s*3.527,1.775,4.86, 0.212,3.69,0.217,oak,-0.064)
        k:box(s*1.268,1.367,4.9, 0.181,2.841,0.41,oak)
        k:box(s*2.48,0.283,4.86, 2.312,0.606,0.307,stone)
        k:box(s*1.83,1.383,5.014, 0.956,2.685,0.167,trim)
        for h = 0.53, 2.21, 1.6 do k:box(s*1.83,h,5.103, 0.86,0.106,0.055,0x323d39) end
    end
    k:box(0,2.801,4.89, 2.99,0.246,0.43,oak,-0.036)
    k:box(0,3.542,4.84, 7.841,0.209,0.276,oak)
    Fixtures.board(k,0,3.174,4.972, 3.577,0.514,0x39615b,oak)
end

return function(site)
    Yard.install(site)
    site:box(0,1.741,-5.69, 7.56,3.772,0.267,plaster)
    site:box(0,3.177,4.73, 2.51,0.93,0.26,plaster)
    for s = -1, 1, 2 do
        site:box(s*3.646,1.72,-0.46, 0.269,3.731,10.247,plaster)
        site:box(s*2.507,1.73,4.73, 2.529,3.784,0.26,plaster)
        for t = -1, 1, 2 do
            site:bench(s*1.993,t*1.184,-1,trim,oak)
            site:box(s*1.993,0.674,t*1.184+0.318, 2.44,0.403,0.105,oak)
        end
        site:light(s*2.663,2.3,1.14, 5.26,0xffb762,0.719)
    end
    site:box(0,0.43,-4.17, 2.405,0.897,0.821,oak)
    site:box(0,3.892,-0.46, 7.799,0.64,10.743)
    site:sign("SEEMANNSKAPELLE",0,3.174,5.086,0.251,0xffe6bb,"serif")
    site:light(0,1.699,-3.775, 5.25,0xffa750,1.19)
    site:light(1.08,9.359,3.241, 4.31,0xffb451,1.03,true)
    return draw
end
