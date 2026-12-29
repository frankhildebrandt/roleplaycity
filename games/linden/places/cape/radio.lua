local M = require("games.linden.scenery.materials")
local Kit = require("games.linden.scenery.buildings.kit")
local Fixtures = require("games.linden.places.cape.fixtures")
local Props = require("games.linden.scenery.corners.props")
local chart = require("games.linden.scenery.corners.chart")
local aerials = require("games.linden.places.cape.aerials")
local console = require("games.linden.places.cape.console")
local brick, teal = M.salt+0xae6245, M.iron+0x306165
local cream, stone = 0xf0dfbb, M.concrete+0x90897b

local function cabin(k)
    k:box(0,3.91,-0.23, 11.74,0.28,8.52,teal)
    k:box(0,4.146,-0.23, 11.54,0.212,8.32,0x36464b)
    if k.detail == 3 then
        k:box(0,1.4,-0.45, 10.6,4.96,7.58,brick)
        return
    end
    k:box(0,-0.146,0.13, 10.84,0.324,8.67,stone)
    k:box(0,2.832,4.183, 4.15,0.159,1.85,teal)
    for s = -1, 1, 2 do
        k:panel(s*3.554,1.735,3.502,2.653,1.496,M.lit+0x416884)
        k:panel(s*5.336,2.494,-1.882,1.863,0.895,teal,true)
    end
    if k.detail >= 2 then return end
    Fixtures.board(k,0,3.386,3.679, 7.34,0.747,0x26474c,cream)
    for s = -1, 1, 2 do
        local x = s*3.554
        k:box(x,1.735,3.54, 2.653,1.496,0.116,cream)
        k:box(x,1.736,3.609, 2.462,1.315,0.044,M.lit+0x416884)
        k:box(x,0.936,3.596, 2.915,0.126,0.288,stone)
        k:box(s*3.31,0.32,3.531, 4.002,0.567,0.172,stone)
        k:box(s*1.306,1.396,3.535, 0.19,2.809,0.178,teal)
        k:box(s*1.773,1.353,3.675, 0.74,2.67,0.145,teal)
        k:box(s*1.773,2.289,3.765, 0.704,0.124,0.073,cream)
        k:box(s*1.773,0.463,3.765, 0.704,0.124,0.073,cream)
        k:box(x,1.94,3.652, 2.474,0.08,0.08,cream)
        for i = -1, 1, 2 do k:box(x+i*0.413,1.74,3.642, 0.066,1.34,0.063,cream) end
        if k.detail == 0 then
            k:box(s*1.773,1.351,3.788, 0.113,1.879,0.074,cream,s*0.307)
            for i = -2, 2 do k:box(s*5.369,2.494+i*0.162,-1.882, 0.101,0.069,1.72,0x243638) end
            k:tube(s*5.433,-0.05,2.93, s*5.433,3.918,2.93, 0.094,0.094,6,teal)
            Props.stains(k,x,2.804,3.494,2.83,11,0x85482d)
        end
    end
    k:box(0,2.69,4.75, 2.01,0.13,0.162,0x18ffe7a7)
    k:box(0,3.695,0.72, 2.3,0.2,0.26,0x18ffdeae)
    k:box(0,-0.084,6.115, 3.17,0.21,3.742,M.pavers+0xbc9881)
end

local function draw(k)
    aerials(k)
    cabin(k)
    if k.detail >= 2 then return end
    console(k)
    local b = k.b
    chart(Kit.new(k.g,{x=b.x, y=b.y, z=b.z-0.44*b.facing, facing=b.facing},k.detail))
    Fixtures.board(k,-3.39,1.83,-3.941, 2.67,0.94,0x294546,cream)
    if k.detail == 0 then
        for i = -1, 1 do
            local x = 3.34+0.72*i
            k:box(x,1.133,-3.471, 0.689,2.21,0.876,0x546464)
            for j = 1, 3 do
                k:box(x,0.468+j*0.388,-3.012, 0.55,0.196,0.055,0x2d3e40)
                k:box(x-0.166,0.468+j*0.388,-2.981, 0.084,0.034,0.025,0x18ffbd54)
            end
        end
    end
end

return function(site)
    site:box(0,1.826,-4.129, 10.64,4.094,0.274,brick)
    for s = -1, 1, 2 do
        site:box(s*5.19,1.832,-0.353, 0.26,4.023,7.36,brick)
        site:box(s*3.284,1.323,3.343, 4.059,2.844,0.287,brick)
        site:box(s*1.436,0.249,0.14, 0.57,0.51,0.57)
        site:seat(s*1.436,0.14,-1)
    end
    site:box(0,3.23,3.343, 10.64,1.084,0.287,brick)
    site:box(0,4,-0.23, 11.74,0.46,8.52)
    site:box(0,2.832,4.183, 4.15,0.159,1.85)
    site:box(0,0.902,-1.54, 4.66,1.81,1.32)
    site:box(3.34,1.133,-3.471, 2.13,2.21,0.876)
    site:box(-8.4,0.22,-1.6, 2.87,0.763,2.87,stone)
    site:box(-8.4,9.96,-1.6, 1.86,18.91,1.86)
    site:box(7.97,0.216,0, 1.62,0.61,1.62,stone)
    site:box(7.97,3.23,0, 0.52,5.61,0.52)
    site:box(7.97,6.47,0.83, 3.94,3.49,1.63)
    site:box(10.46,5.04,-4.64, 0.31,10.36,0.31)
    site:sign("SEEFUNK   DROSSELKLIFF",0,3.39,3.798,0.46,cream)
    site:sign("HÖRWACHE   23.40", -3.39,1.979,-3.827,0.195,cream)
    site:sign("Rufzeichen  K 17", -3.39,1.676,-3.827,0.19,cream,"body")
    site:light(0,2.51,4.68, 6.24,0xffcb82,1.09,true)
    site:light(0,3.35,0.72, 6.63,0xffd69a,0.84)
    site:light(0,1.55,-0.554, 2.83,0x59d6ad,0.67)
    site:light(-8.4,22.98,-1.6, 2.8,0xff4526,1.35,true)
    return draw
end
