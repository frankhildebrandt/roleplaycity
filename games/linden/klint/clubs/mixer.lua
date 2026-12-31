-- Five channels face the operator. Changing the trim must leave every control in place.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local black,knob = M.iron+0x1c1c25,M.lacquer+0x2a2a32
local slot,amber = 0x0c0d13,M.backlit+0xe79944
local salon = {cue=4}

-- A headphone cue box docks on the operator's edge, in line with the active fader.
local function cue(k,x,body,cap,lamp)
    k:box(x,0.041,-0.242,0.074,0.082,0.058,body)
    k:post(x,0.082,-0.239,0.023,0.0365,knob,0.019,10)
    Paint.sheet(k,x,0.119,-0.248,0.004,0.012,cap)
    Paint.sheet(k,x+0.03,0.083,-0.247,0.005,0.009,lamp)
end

-- The two deck channels have tape marks next to the polished stretch of the fader slot.
local function channel(k,x,z,strip,lamp)
    local level,tape,angle = unpack(strip)
    if tape then
        Paint.sheet(k,x,0.0865,z-0.017,0.023,0.088,M.iron+0x44434b)
        Paint.sheet(k,x+0.032,0.087,z+0.021,0.016,0.009,tape,angle)
    end
    for i=1,4 do
        local color = i>level and slot or i==4 and amber or lamp
        Paint.sheet(k,x,0.088,0.13+i*0.01,0.015,0.007,color)
    end
end

return function(k,w,body,cap,lamp,strips)
    k:bevel(0,0.043,0,w,0.086,0.426,body,0.016,0.009,true)
    if k.detail>0 then return end
    strips = strips or salon
    for channelIndex=1,5 do
        local i = channelIndex-3
        local x = i*w*0.18
        local z = -0.128+i%3*0.048
        if channelIndex==strips.cue then cue(k,x,body,cap,lamp) end
        local strip = strips[channelIndex]
        local tint = strip and strip[2]
        if strip then channel(k,x,z,strip,lamp) end
        Paint.sheet(k,x,0.087,-0.08,0.012,0.181,strip and slot or black)
        k:bevel(x,0.098,z,0.055,0.023,0.027,tint and M.lacquer+tint or cap,0.006)
        Paint.sheet(k,x,0.11,z,0.046,0.003,tint and cap or black)
        k:post(x,0.086,0.079,0.021,0.032,knob,0.019,10)
        Paint.sheet(k,x,0.119,0.079,0.004,0.028,cap,-31+13*i)
        if not strip then Paint.sheet(k,x,0.088,0.155,0.015,0.033,i==1 and black or lamp) end
    end
end
