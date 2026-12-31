local M = require("games.linden.scenery.materials")
local Paper = require("games.linden.klint.quarters.paper")
local Patina = require("games.linden.klint.quarters.patina")
local face = require("games.linden.scenery.traces.paint").face
local cedar, oak = M.exterior(M.planks)+0x583524, M.planks+0xb77a44
local indigo, linen = M.wear+0x203959, M.wear+0xf2e5c4
local steel, jade = M.iron+0xadc2bb, M.lacquer+0x287770
local ink, coral = M.wear+0x252731, M.wear+0xc85845

-- Two nested wave crests printed on each separate length of cloth.
local function waves(k,x,y)
    for _,r in ipairs({0.36,0.24}) do
        local u,v = 1,0
        for i=1,8 do
            local a = i*math.pi/8
            local c,s = math.cos(a),math.sin(a)
            local t = r-0.045
            k:tri(x+r*u,y+r*v,1.18, x+r*c,y+r*s,1.18, x+t*u,y+t*v,1.18, linen)
            k:tri(x+t*u,y+t*v,1.18, x+r*c,y+r*s,1.18, x+t*c,y+t*s,1.18, linen)
            u,v = c,s
        end
    end
end

-- Keep the loading shutter open between the two runs of split indigo curtains.
local function noren(k,reverse)
    k:box(0,3.18,0.61,5.32,0.16,1.4,cedar)
    k:box(0,3.25,1.31,5.38,0.07,0.075,oak)
    for i=-2,2 do
        local x = i*1.04
        local drop = 0.68+i*reverse*0.035
        k:box(x,3.12-drop/2,1.14,1,drop,0.043,indigo)
        k:box(x,3.19-drop,1.17,1,0.044,0.018,linen)
        if k.detail==0 then waves(k,x,3.22-drop) end
    end
    for i=-1,1 do
        local x = i*2.55
        k:box(x,1.84,0.13,0.15,2.6,0.32,cedar)
        k:box(x,2.23,0.34,0.21,0.87,0.21,M.backlit+0xffcf88)
        if k.detail==0 then
            k:box(x,3.055,0.59,0.12,0.12,1.28,oak)
            for j=-2,2 do k:box(x,2.23+j*0.21,0.34,0.24,0.036,0.24,cedar) end
            for s=-1,1,2 do k:box(x+s*0.11,1.84,0.23,0.046,2.58,0.14,oak) end
        end
    end
end

-- A line of clipped darkroom proofs, with a different horizon in each print.
local function proofs(k)
    k:rod(-0.94,0.38,0,0.94,0.38,0,0.018,ink)
    for s=-1,1,2 do k:rod(s*0.94,0.38,-0.19,s*0.94,0.38,0,0.032,oak) end
    for i=-1,1 do
        local x = i*0.55
        k:box(x,0,0,0.49,0.74,0.03,linen)
        k:box(x,0.038,0.023,0.41,0.56,0.025,ink)
        if k.detail==0 then
            k:box(x,0.36,0.026,0.049,0.13,0.06,oak)
            k:tri(x-0.2,-0.23,0.043, x+0.2,-0.23,0.043, x+i*0.12,0.13,0.043,steel)
            k:rod(x-i*0.12,0.19,0.035,x-i*0.12,0.19,0.05,0.057,linen,8)
        end
    end
    if k.detail>0 then return end
    -- One uncut strip hangs from the last free centimetres of the drying wire.
    k:box(0.851,0.101,0,0.098,0.58,0.014,ink)
    for i=0,5 do
        local y = 0.317-i*0.09
        face(k,0.852,y,0.013,0.055,0.069,i%3==0 and coral or jade)
        for s=-1,1,2 do face(k,0.851+s*0.039,y,0.013,0.011,0.032,linen) end
    end
    Patina.runs(k,-0.64,-0.245,0.021,0.104,M.wear+0x9a8660)
end

local function bindery(k)
    local cloth = {indigo,coral,linen,jade,oak}
    k:box(0,-0.46,0,1.68,0.085,0.42,cedar)
    for i=1,9 do
        local x,h = (i-5)*0.164,0.52+(i*3)%5*0.054
        k:box(x,h/2-0.42,0,0.156,h,0.33,cloth[i%5+1])
        if k.detail==0 then k:box(x,h-0.54,0.17,0.143,0.037,0.02,0xd7b16c) end
    end
end

-- Leave the outer rear corner of each roof open for the downpipe and its flared sockets.
local function canopy(k,side)
    k:box(0,3.17,0.85,5.38,0.15,1.3,steel)
    k:box(-side*0.36,3.17,0.06,4.66,0.15,0.28,steel)
    k:box(0,2.84,1.43,4.74,0.67,0.092,steel)
    k:box(0,2.5,1.445,4.78,0.047,0.11,0x018aead8)
    -- Keep the jogakbo front on the same plane. Only the near mesh needs its raised edges.
    local function panel(x,y,w,h,tint)
        if k.detail==0 then
            k:box(x,y,1.49,w,h,0.043,M.backlit+tint)
        else
            face(k,x,y,1.5115,w,h,M.backlit+tint)
        end
    end
    local shades = {0x499c93,0xffcb76,0xd97162,0x98c9ad,0xffead0}
    local edge = -2.35
    for i,w in ipairs({0.68,1.17,0.51,0.91,1.43}) do
        local x,h = side*(edge+w/2),0.17+(i*2)%5*0.075
        panel(x,2.54+h/2,w-0.033,h,shades[i])
        panel(x,2.85+h/2,w-0.033,0.57-h,shades[(i+2)%5+1])
        edge = edge+w
    end
    for i=-1,1 do
        local x = i*(i==side and 2.48 or 2.55)
        k:box(x,1.82,0.14,0.27,2.58,0.31,jade)
        if k.detail==0 then
            for j=1,9 do k:box(x,0.54+j*0.27,0.299,0.27,0.018,0.018,steel) end
            k:rod(x,2.72,0.22,x,3.11,1.14,0.039,steel)
        end
    end
end

local function vinyl(k)
    k:box(0,-0.61,-0.022,1.75,0.081,0.33,steel)
    k:box(-0.21,0,0,1.15,1.15,0.068,coral)
    k:rod(0.23,0,0.042,0.23,0,0.089,0.56,ink,24)
    k:rod(0.23,0,0.09,0.23,0,0.107,0.19,0xffc15b,16)
    if k.detail==0 then
        k:loop(0.23,0,0.092,0.47,0.47,0.009,0x67636a,true,24)
        k:rod(0.23,0,0.107,0.23,0,0.12,0.03,ink)
    end
end

local function portraits(k)
    k:box(0,0,-0.09,1.55,0.14,0.18,steel)
    for i=-1,1 do
        local x = i*0.49
        local y = i==0 and 0.09 or -0.07
        k:box(x,y,0,0.43,1.26,0.033,linen)
        for j=-1,1 do
            local v = y+j*0.39
            k:box(x,v,0.026,0.365,0.35,0.025,i==j and coral or jade)
            if k.detail==0 then
                k:rod(x+j*0.046,v+0.048,0.038,x+j*0.046,v+0.048,0.057,0.078,ink,8)
                k:tri(x-0.14,v-0.17,0.05, x+0.14,v-0.17,0.05, x+j*0.046,v+0.018,0.05,ink)
            end
        end
    end
end

-- Hang each display in one existing window, clear of the loft's poster case.
local function frontage(awning,display,x,art)
    return function(k,b)
        local span = b.w/2-3.57
        for side=-1,1,2 do awning(k:at(side*(3.25+span/2),0,0),side) end
        display(k:at(x,1.78,0.16))
        if art and k.detail==0 then art(k) end
    end
end

return {
    ["32 Ravenmere Drive"] = frontage(noren,proofs,-4.595),
    ["34 Ravenmere Drive"] = frontage(noren,bindery,7.285,Paper.book),
    ["31 Pilot Avenue"] = frontage(canopy,vinyl,-7.285,Paper.sound),
    ["33 Pilot Avenue"] = frontage(canopy,portraits,4.595,Paper.plane),
}
