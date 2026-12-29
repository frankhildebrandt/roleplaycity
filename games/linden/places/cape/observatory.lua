local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local dome = require("games.linden.places.cape.dome")
local refractor = require("games.linden.places.cape.refractor")
local chalk, stone = M.plaster+0xe4ddc4, M.concrete+0x798188
local navy, gold = 0x233d51, 0xd7ae69
local radius, width = 5.3, 10.6*math.tan(math.pi/12)

-- A waxing and a waning moon flank the entrance on the angled wall panels.
local function moon(k, side)
    local dx, dz = side/2, math.cos(math.pi/6)
    local function disc(depth, size, offset, rise, color)
        local x, z = dx*depth + dz*offset, dz*depth - dx*offset
        k:tube(x-0.045*dx,2.1+rise,z-0.045*dz, x,2.1+rise,z, size,size,14,color)
    end
    disc(5.516,0.758,0,0,gold)
    disc(5.53,0.689,0,0,navy)
    disc(5.546,0.469,0,0,0xffdb8b)
    disc(5.56,0.431,-0.196*side,0.1,navy)
end

local function chart(k)
    Fixtures.board(k,0,1.86,-5.015, 3.75,2.38,0x152941,gold)
    local stars = {{-1.32,2.21}, {-0.77,2.34}, {-0.38,2.05}, {0.17,1.94}, {1.38,2.24}, {1.16,1.33}, {0.37,1.39}}
    for i, star in ipairs(stars) do
        local x, y = unpack(star)
        local near = stars[i+1] or stars[4]
        k:tube(x,y,-4.909, near[1],near[2],-4.909, 0.009,0.009,3,gold)
        k:tube(x,y,-4.921, x,y,-4.883, 0.052,0.052,7,0x18ffe8ae)
    end
    for i = 1, 32 do
        local x, y = (i*0.73)%3.28-1.64, 1+(i*0.53)%1.81
        k:tri(x-0.017,y,-4.912, x+0.017,y,-4.912, x,y+0.027,-4.912, 0xa9d2ce)
    end
end

local function draw(k)
    dome(k)
    refractor(k)
    if k.detail == 3 then
        k:tube(0,-1,0, 0,4.13,0, 5.52,5.52,12,chalk)
        k:tube(0,4.12,0, 0,4.3,0, 5.78,5.78,12,navy)
        return
    end
    local n = k.detail == 0 and 24 or 12
    k:tube(0,-0.29,0, 0,0.016,0, 5.51,5.51,n,M.flags+0x958d81)
    Fixtures.ring(k,0,4.23,0,4.98,5.8,n,navy)
    for i = 0, 11 do
        local a = i*math.pi/6
        local x, z = k.b.x+k.b.facing*math.sin(a)*radius, k.b.z+k.b.facing*math.cos(a)*radius
        k.g:box(x,k.b.y+4.13,z, width+0.23,0.27,0.69,navy,a)
        if k.detail < 2 and i ~= 0 then
            k.g:box(x,k.b.y+0.28,z, width+0.11,0.61,0.51,stone,a)
            k.g:box(x,k.b.y+3.82,z, width+0.055,0.084,0.474,gold,a)
        end
    end
    if k.detail >= 2 then return end
    Fixtures.board(k,0,3.456,5.62, 4.72,0.79,navy)
    k:box(0,2.874,5.73, 4.84,0.176,1.36,navy)
    k:box(0,2.868,6.422, 4.9,0.106,0.063,gold)
    k:box(0,-0.066,7.1, 3.14,0.172,3.6, M.flags+0xb0a694)
    for s = -1, 1, 2 do
        k:box(s*1.478,1.442,5.466, 0.27,2.89,0.43,navy)
        k:box(s*1.478,1.46,5.692, 0.1,2.66,0.04,gold)
        Fixtures.lantern(k,s*1.48,2.2,5.85,0xffa773)
    end
    Fixtures.ring(k,0,0.026,-1.2,1.73,1.81,n,gold)
    if k.detail > 0 then return end
    chart(k)
    for s = -1, 1, 2 do moon(k,s) end
    for i = 0, 11 do
        local a = i*math.pi/6
        local x, z = math.sin(a), math.cos(a)
        local r = i%3 == 0 and 2.86 or 2.12
        k:tri(1.84*x-0.134*z,0.027,1.84*z+0.134*x-1.2, r*x,0.027,r*z-1.2,
              1.84*x+0.134*z,0.027,1.84*z-0.134*x-1.2,navy)
        local u, v = 5.579*math.sin(a+math.pi/12), 5.579*math.cos(a+math.pi/12)
        k:tube(u,0.24,v, u,4.04,v, 0.131,0.107,5,navy)
    end
end

return function(site)
    for i = 1, 11 do
        local a = i*math.pi/6
        site:box(radius*math.sin(a),2.02,radius*math.cos(a), width+0.117,4.39,0.355,chalk,a)
    end
    site:box(0,3.527,radius, width+0.12,1.434,0.355,chalk)
    site:box(0,2.875,5.73, 4.84,0.176,1.36)
    site:box(0,1.62,-1.4, 1.61,3.24,2.01)
    for s = -1, 1, 2 do
        site:bench(s*3.13,1.63,-1,M.planks+0x925332,navy)
        site:light(s*1.48,2.18,6.115, 4.9,0xffa473,0.78,true)
    end
    site:light(0,2.14,-3.39, 5.45,0xff6549,0.81)
    site:light(0,3.25,1.9, 6.7,0xf98b62,0.72)
    site:sign("STERNWARTE  SIEBENGLAS",0,3.46,5.735,0.288,0xffe6a8,"serif")
    return draw
end
