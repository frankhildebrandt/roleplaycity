local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local Loft = require("games.linden.klint.clubs.ruby.loft")
local Panels = {}
local wood,brass = M.planks+0x5c2a30,M.lacquer+0xb98a4a
local velvet,paper,stripe = M.velvet+0x7a1c30,M.wear+0x5e1c2b,M.wear+0x702536
local opal,red = 0x01ffb070,0x01d84a38
local runner = M.wear+0x4a141f

-- Each run gives the middle of a wall face, the direction it looks in degrees, its width and its floor.
local up = Loft.y
local channels = {
    {2.625,-4.16,180,0.62},{5.475,-4.16,180,3},{-0.3,-4.16,180,2.5},{6.99,-4.98,-90,1.6},
    {5.65,-14,0,2.66},{-5.6,-14,0,2.66},{-1.66,-2.8,-90,2.5},{-2.64,-1.52,180,1.92},
    {6.97,-10.1,-90,7.7,up},{-3.15,-0.29,180,7.5,up},{-6.97,-3.2,90,5.8,up},
}
local framed = {
    {-1.54,-2.42,90,3.2},{-0.33,-4.04,0,2.4},{1,-2.81,180,2.5},{4.65,-2.74,180,4.6},{5.475,-4.04,0,3},
    {0.88,-1.68,90,2.8,up},{0.88,-5.25,90,1.85,up},{0.76,-1.68,-90,2.8,up},{0.76,-5.25,-90,1.85,up},{6.97,-4.4,-90,3.3,up},
    {2.97,-17,90,5.9},{2.97,-22.35,90,2.2},{0.9,-23.62,180,4},{4.35,-24.95,0,5},
}
-- Sconces carry the eye from the entrance to the hall and along the cabins to the service door.
local sconces = {
    {-1.54,-1.9,90},{-0.3,-4.04,0},{6.3,-4.04,0},{5.5,-2.74,180},{2.97,-14.9,90},{2.97,-17.26,90},{2.97,-19.5,90},
    {2.97,-22.35,90},{0.9,-23.62,180},{4.35,-24.95,0},{6.99,-5,-90},
    {6.97,-6.6,-90,up},{6.97,-10.2,-90,up},{6.97,-13.2,-90,up},{-6.97,-4.1,90,up},{-5.3,-0.29,180,up},{-1.6,-0.29,180,up},
    {0.88,-2.4,90,up},{6.97,-2.9,-90,up},
}

-- Every wall shares one panelled base with a brass rail.
local function base(k,w)
    k:box(0,0.52,0.014,w,1,0.028,wood)
    k:box(0,0.1,0.022,w,0.2,0.044,wood)
    k:rod(-w/2,1.04,0.03,w/2,1.04,0.03,0.018,brass,6)
    local n = math.max(1,math.floor(w/0.62+0.5))
    for i=1,n do k:bevel(-w/2+(i-0.5)*w/n,0.61,0.032,w/n-0.13,0.66,0.02,wood,0.02,0.008) end
end

-- Upright velvet channels run up to a second rail.
local function channelled(k,w)
    base(k,w)
    local n = math.floor(w/0.2+0.5)
    for i=1,n do k:bevel(-w/2+(i-0.5)*w/n,2.02,0.035,w/n-0.008,1.84,0.07,velvet,0.03,0.026) end
    k:rod(-w/2,2.97,0.045,w/2,2.97,0.045,0.018,brass,6)
end

-- Striped paper sits in slim brass frames.
local function papered(k,w)
    base(k,w)
    local n = math.max(1,math.floor(w/1.25+0.5))
    for i=1,n do
        local f,half = k:at(-w/2+(i-0.5)*w/n,0,0),w/n/2-0.09
        f:box(0,2.14,0.004,2*half,1.9,0.008,paper)
        local m = math.floor(half/0.1)
        for j=-m,m do
            if j%2==0 then f:box(j*half/(m+0.5),2.14,0.009,half/(m+0.5),1.88,0.003,stripe) end
        end
        for s=-1,1,2 do
            f:box(s*half,2.14,0.014,0.024,1.92,0.02,brass)
            f:box(0,2.14+s*0.95,0.014,2*half+0.024,0.024,0.02,brass)
        end
    end
end

local function sconce(k)
    k:bevel(0,1.95,0.03,0.1,0.34,0.04,brass,0.02,0.012)
    k:cord(0.011,brass,{0,1.88,0.04, 0,1.86,0.1, 0,1.93,0.13})
    k:post(0,1.93,0.13,0.05,0.02,brass,0.058,12)
    k:post(0,1.95,0.13,0.042,0.16,opal,0.06,12)
    k:post(0,2.11,0.13,0.064,0.012,brass,nil,12)
end

-- Tubes of different lengths behind the decks follow the swing of a record level.
local function organ(k)
    for i=-8,8 do
        local h = 0.34+0.62*math.abs(math.sin(i*0.9))*(1-math.abs(i)/14)
        k:box(i*0.17,1.96,0.085,0.05,h+0.06,0.02,brass)
        k:box(i*0.17,1.96,0.099,0.02,h,0.012,i%3==0 and opal or 0x01b03a30)
    end
end

-- Small lamps close to the floor mark both edges of the long carpet past the cabins.
local function path(k)
    k:box(3.6,0.014,-19.3,0.86,0.012,10.4,runner)
    for s=-1,1,2 do k:box(3.6+s*0.4,0.021,-19.3,0.016,0.003,10.4,0x8f6a3e) end
    k:box(1.7,0.0135,-24.28,4.6,0.012,0.86,runner)
    for i=0,7 do k:box(3,0.24,-14.5-i*0.72,0.014,0.03,0.12,opal) end
    for i=0,4 do k:box(1.3+i*1.1,0.24,-24.935,0.12,0.03,0.014,opal) end
end

-- A red pilot lamp sits over each cabin. Inside, padding runs on above the back of the couch.
local function cabins(k)
    for _,z in ipairs(Plan.cabins) do
        k:post(4.235,2.5,z-1.66,0.05,0.025,brass,nil,12)
        local f = k:at(4.245,2.62,z-1.66,-90)
        f:bevel(0,0,0.02,0.12,0.16,0.03,brass,0.03,0.01)
        f:oval(0,0,0.045,0.034,0.05,0.03,10,red)
        local g = k:at(5.65,0,z-0.07,180)
        for i=-6,6 do g:bevel(i*0.2,1.62,0.03,0.192,1.1,0.06,velvet,0.03,0.022) end
        for s=-1,1,2 do g:rod(-1.3,1.62+s*0.57,0.04,1.3,1.62+s*0.57,0.04,0.016,brass,6) end
        g:box(0,2.215,0.05,2.5,0.012,0.012,0x018a2c26)
    end
end

function Panels.draw(k)
    if k.detail>0 then return end
    for _,r in ipairs(channels) do channelled(k:at(r[1],r[5] or 0,r[2],r[3]),r[4]) end
    for _,r in ipairs(framed) do papered(k:at(r[1],r[5] or 0,r[2],r[3]),r[4]) end
    for _,r in ipairs(sconces) do sconce(k:at(r[1],r[4] or 0,r[2],r[3])) end
    organ(k:at(5.45,0,-4.16,180))
    path(k)
    cabins(k)
end

return Panels
