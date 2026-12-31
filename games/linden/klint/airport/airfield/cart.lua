local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Scuffs = require("games.linden.klint.airport.airfield.scuffs")
local Wheel = require("games.linden.klint.airport.airfield.wheel")
local iron,zinc,ochre = M.iron+0x393c3b,M.iron+0x97968d,M.iron+0xb3822f
local teal,bare,rubber = M.iron+0x2f6a68,0x99968b,0x1d1f20
local canopy,liner,tarp,strap = M.iron+0xb9b4a3,0x8b887d,M.wear+0x3d5458,0x2a2c2c
local planks,amber = M.planks+0x7b6a52,0xc4761f
local Cart = {deck=0.56,eye={x=-2.08,y=0.37}}
local post = {x=1.165,z=0.62,top=1.7}
local axles = {-0.82,0.82}

local function chassis(k)
    for side=-1,1,2 do
        k:box(0,0.492,side*0.52,2.36,0.085,0.055,iron)
        k:bevel(0,0.527,side*0.652,2.4,0.082,0.032,ochre,0.009)
        k:bevel(side*1.185,0.527,0,0.03,0.082,1.27,ochre,0.009)
    end
    k:box(0,0.545,0,2.34,0.03,1.272,planks)
    for _,x in ipairs(axles) do
        k:rod(x,Wheel.ground+0.21,-0.55,x,Wheel.ground+0.21,0.55,0.03,iron,6)
        k:box(x,0.38,0,0.13,0.14,0.86,iron)
        for side=-1,1,2 do k:box(x,0.29,side*0.4,0.09,0.1,0.05,iron) end
    end
    if k.detail>0 then return end
    k:post(axles[1],0.42,0,0.17,0.035,zinc,0.17,14)
    for i=-3,3 do k:box(i*0.33,0.5615,0,0.028,0.003,1.25,bare) end
end

-- Pressed ribs stiffen the lower sheet. Bars above it leave the load in view.
local function gable(k,side)
    local x = side*post.x
    for s=-1,1,2 do k:bevel(x,(Cart.deck+post.top)/2,s*post.z,0.045,post.top-Cart.deck,0.045,zinc,0.012) end
    k:box(x,0.85,0,0.014,0.55,1.2,zinc)
    for _,y in ipairs({0.575,1.135}) do Surface.beam(k,x,y,-0.6,x,y,0.6,0.036,0.036,zinc) end
    for i=1,3 do k:rod(x,1.135+i*0.135,-0.6,x,1.135+i*0.135,0.6,0.011,zinc,k.detail==0 and 6 or 3) end
    if k.detail>0 then return end
    for i=-2,2 do k:rod(x,0.63,i*0.21,x,1.07,i*0.21,0.03,zinc,4) end
end

-- The canopy bends across the cart and ends in folded gutters.
local function roof(k)
    local section = {{0.6,1.695},{0.665,1.695},{0.668,1.742},{0.645,1.762},{0.45,1.79},{0.23,1.806},{0,1.811},
                     {-0.23,1.806},{-0.45,1.79},{-0.645,1.762},{-0.668,1.742},{-0.665,1.695},{-0.6,1.695}}
    local rows = {}
    for i,x in ipairs({-1.2,1.2}) do
        rows[i] = {}
        for j,p in ipairs(section) do rows[i][j] = {x,p[2],p[1]} end
    end
    Surface.smooth(k,32,function() Surface.skin(k,rows,canopy,true) end)
    for i,row in ipairs(rows) do
        for j=2,#row-2 do
            local a,b,c = row[1],row[j],row[j+1]
            if i==2 then b,c = c,b end
            k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],canopy)
        end
    end
    k:box(0,1.704,0,2.37,0.016,1.2,liner)
    if k.detail>0 then return end
    for _,x in ipairs({-0.6,0,0.6}) do k:box(x,1.684,0,0.035,0.028,1.2,zinc) end
end

-- Weather curtains are rolled up under both gutters and tied with straps.
local function curtain(k,side)
    local z,sides = side*0.612,k.detail==0 and 9 or 6
    local rolls = {{-1.13,1.638,0.044},{-0.62,1.632,0.051},{0.05,1.637,0.046},{0.58,1.631,0.052},{1.13,1.638,0.045}}
    for i=2,#rolls do
        local a,b = rolls[i-1],rolls[i]
        k:tube(a[1],a[2],z,b[1],b[2],z,a[3],b[3],sides,tarp)
    end
    if k.detail>0 then return end
    for i=2,4 do
        local p = rolls[i]
        k:rod(p[1]-0.018,p[2],z,p[1]+0.018,p[2],z,p[3]+0.006,strap,10)
        k:box(p[1],p[2]-0.09,z+side*0.043,0.026,0.12,0.005,strap)
    end
end

-- A forged eye at the end of two welded arms. The upright grip has lost its paint.
local function drawbar(k)
    local x,y = Cart.eye.x,Cart.eye.y
    for side=-1,1,2 do Surface.beam(k,-0.86,y,side*0.34,-1.62,y,side*0.035,0.055,0.042,ochre) end
    k:box(-0.88,y,0,0.05,0.07,0.8,iron)
    Surface.beam(k,-1.56,y,0,-2.02,y,0,0.05,0.05,ochre)
    if k.detail>0 then return k:box(x,y,0,0.11,0.034,0.11,bare) end
    k:loop(x,y-0.009,0,0.04,0.04,0.017,bare,false,14)
    k:bevel(-1.6,y,0,0.13,0.062,0.13,iron,0.012)
    k:cord(0.0115,bare,{-1.74,y+0.02,-0.03, -1.74,y+0.15,-0.05, -1.74,y+0.15,0.05, -1.74,y+0.02,0.03})
    k:cord(0.0085,rubber,{-1.2,0.45,0.1, -1.42,0.34,0.13, -1.66,0.27,0.13,
                           -1.86,0.33,0.1, -2.04,0.52,0.1, -2.128,0.52,0.1})
end

local function jaw(k)
    local x,y = 1.25,Cart.eye.y
    k:box(1.13,y+0.03,0,0.1,0.14,0.15,iron)
    for side=-1,1,2 do k:box(x-0.02,y+side*0.034,0,0.16,0.016,0.13,iron) end
    if k.detail==0 then k:post(x,y-0.065,0,0.015,0.19,bare,0.015,8) end
end

local function finish(k,side)
    local f = side>0 and k or k:at(0,0,0,180)
    Scuffs.stripe(f,-1.15,1.15,0.527,0.036,0.6705,teal,side*5+13)
    -- One bar keeps the load on the deck.
    f:rod(-1.14,0.7,0.632,1.14,0.7,0.632,0.013,zinc,k.detail==0 and 6 or 3)
    for _,x in ipairs({-1.1,1.1}) do f:box(x,0.527,0.672,0.055,0.03,0.008,amber) end
    if k.detail>0 then return end
    Scuffs.chips(f,0.672,bare,{{-0.71,0.556,0.16,0.012,1},{0.16,0.499,0.09,0.012,-3},{0.83,0.551,0.05,0.02,14}})
    Paint.face(f,0.42,0.558,0.6722,0.2,0.007,bare)
end

local function distant(k)
    k:box(0,0.5,0,2.4,0.12,1.33,ochre)
    k:box(0,1.755,0,2.4,0.1,1.33,canopy)
    for side=-1,1,2 do k:box(side*post.x,1.13,0,0.03,1.14,1.24,zinc) end
    k:box(-1.55,Cart.eye.y,0,1,0.05,0.09,iron)
end

local function draw(k,wheel)
    for _,x in ipairs(axles) do
        for side=-1,1,2 do wheel(k,x,side*0.6) end
    end
    if k.detail>1 then return distant(k) end
    chassis(k)
    roof(k)
    drawbar(k)
    jaw(k)
    for side=-1,1,2 do
        gable(k,side)
        curtain(k,side)
        finish(k,side)
    end
end

function Cart.draw(k,second)
    local wheel = Wheel.make(k,0.21,0.12,4)
    draw(k,wheel)
    if second then draw(second,wheel) end
end

return Cart
