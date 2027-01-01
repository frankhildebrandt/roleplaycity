local M = require("games.linden.scenery.materials")
local Paths = {origin = {x = 408, y = 0, z = 11976, yaw = 0}}
local abs, sin, cos, min = math.abs, math.sin, math.cos, math.min
local gravel, curb = M.gravel + 0x9e9179, M.concrete + 0x635f55
local paving, border = M.flags + 0xa39a8b, M.pavers + 0x635a51
local packed, grit = M.gravel + 0x897961, M.gravel + 0xb5a587

-- The two jogging trails meet the main avenue at either end of the park.
local function trail(side, z)
    return side * (61 + 5*sin(z/16 + side) + 4*cos(z/31))
end

function Paths.lamp(side, cz)
    local z = math.max(-164,min(cz,164))
    return trail(side,z)+side*2.7,z
end

-- A second lamp stands halfway between two tiles, except where another path crosses.
function Paths.between(side, z)
    local middle = 48*math.floor(z/48+0.5)
    if middle%96 == 48 and abs(middle) < 150 then return Paths.lamp(side,middle-0.5) end
end

function Paths.clear(x, z, r)
    if abs(x)+r > 85 or abs(z)+r > 181 then return false end
    local side = x < 0 and -1 or 1
    local u,v = Paths.lamp(side,z-z%48+24)
    if abs(x-u) < r+1 and abs(z-v) < r+1 then return false end
    u,v = Paths.between(side,z)
    if u and abs(x-u) < r+1 and abs(z-v) < r+1 then return false end
    if abs(abs(x)-10) < r+2 and abs(abs(z)-168) < r+2 then return false end
    if abs(x) < 9+r or abs(z) < 4+r or abs(abs(z)-96) < 3+r then return false end
    if x*x + (z+96)^2 < (44+r)^2 or x*x + z*z < (18+r)^2 then return false end
    if abs(z-120) < 19+r and abs(x-28) < 14+r then return false end
    if abs(z) < 165+r and abs(x-trail(side,z)) < 2.4+r then return false end
    return abs(abs(z)-164) > 2+r or abs(x) > 72+r
end

-- Cut the paving on the same boundaries as streamed terrain.
local function slab(k, x, z, w, d, top, color, cx, cz)
    local l, t = math.max(x-w/2,cx-24), math.max(z-d/2,cz-24)
    local r, b = min(x+w/2,cx+24), min(z+d/2,cz+24)
    if r > l and b > t then
        k:tri(l,top,t, l,top,b, r,top,b, color)
        k:tri(l,top,t, r,top,b, r,top,t, color)
    end
end

local function ribbon(k, a, b, z, w, y, color)
    k:tri(a-w,y,z, b-w,y,z+4, b+w,y,z+4, color)
    k:tri(a-w,y,z, b+w,y,z+4, a+w,y,z, color)
end

-- Runners cut the inside corner towards the avenue, kicking gravel over the edging.
local function shortcut(k, cx, z, half, dir)
    if k.detail ~= 0 or abs(cx) < 48 then return end
    local side = cx < 0 and -1 or 1
    local seed = cx+z+dir
    local a = z+dir*(half+0.025)
    local b = a+dir*(0.76+seed%7*0.09)
    local c = b+dir*(0.62+seed%5*0.12)
    local x, u = trail(side,a), trail(side,b)
    local bend = side*(x-u)
    x,u = x-side*(1.91+bend*0.23), u-side*1.74
    local w, r = dir*(0.35+bend*0.35), dir*(0.08+seed%3*0.037)
    local edge = a+dir*(0.05+seed%4*0.041)
    k:tri(x+w,0.012,edge, x-w,0.012,a, u-r,0.012,b, packed)
    k:tri(x+w,0.012,edge, u-r,0.012,b, u+r,0.012,b, packed)
    k:tri(u+r,0.012,b, u-r,0.012,b, trail(side,c)-side*1.58,0.012,c, packed)
    if bend <= 0 then return end
    local v = x-side*(abs(w)+0.1)
    k:tri(v+dir*0.046,0.012,a, v-dir*0.037,0.012,a, v+side*0.05,0.012,a+dir*(0.08+bend*0.4), grit)
end

function Paths.draw(k, cx, cz)
    slab(k,0,0,11,366,0.014,border,cx,cz)
    slab(k,0,0,8.5,366,0.022,paving,cx,cz)
    for z = -96, 96, 96 do
        local d = z == 0 and 7 or 5
        slab(k,0,z,174,d,0.012,curb,cx,cz)
        slab(k,0,z,174,d-0.44,0.018,paving,cx,cz)
        if abs(cz-z) == 24 then shortcut(k,cx,z,d/2,(cz-z)/24) end
    end
    if abs(cz) == 168 then
        local z = cz < 0 and -164 or 164
        local left, right = trail(-1,z)-2, trail(1,z)+2
        slab(k,(left+right)/2,z,right-left,4,0.007,curb,cx,cz)
        slab(k,(left+right)/2,z,right-left-0.4,3.6,0.011,gravel,cx,cz)
        shortcut(k,cx,z,2,cz < 0 and 1 or -1)
    end
    if abs(cx) < 48 then return end
    local side = cx < 0 and -1 or 1
    for z = math.max(-164,cz-24), min(164,cz+24)-4, 4 do
        local a, b = trail(side,z), trail(side,z+4)
        ribbon(k,a,b,z,2,0.005,curb)
        ribbon(k,a,b,z,1.8,0.009,gravel)
    end
end

return Paths
