local Panel = require("games.linden.vehicles.custom.panel")
local lettering = require("games.linden.vehicles.custom.lettering")
local shell = require("games.linden.vehicles.surfaces").shell
local dark, steel, glass = 0x182732, 0xbecac8, 0x1362c0
local amber, gold = 0xe87629, 0x18ffc537
local Roof = {}

local function span(spec)
    return math.min(1.16, spec.halfWidth*1.25)
end

local function patrol(g, y, z, width, level)
    if level == 2 then return g:box(0,y+0.081,z, width,0.156,0.22,glass) end
    g:box(0,y+0.063,z, width,0.041,0.234,dark)
    g:box(0,y+0.116,z, width*0.363,0.066,0.195,steel)
    for s = -1, 1, 2 do
        g:box(s*width*0.285,y+0.019,z, 0.092,0.066,0.171,dark)
        g:box(s*width*0.333,y+0.12,z, width*0.303,0.073,0.21,glass)
        if level == 0 then
            g:box(s*width*0.333,y+0.121,z, width*0.276,0.021,0.214,0x459ad7)
            g:box(s*width*0.333,y+0.161,z, width*0.31,0.01,0.21,dark)
        end
    end
end

-- Only the luminous insert changes phase. It fits inside the width of the fixed carrier.
function Roof.beacons(g, spec, phase)
    if not spec.roofY or (phase ~= 1 and phase ~= 2) then return end
    local w, y, z = span(spec), spec.roofY, spec.roofZ
    local x = (phase == 1 and -1 or 1)*w*0.333
    g:box(x,y+0.12,z, w*0.309,0.074,0.222,0x011869ff)
    g:box(x,y+0.12,z, w*0.25,0.036,0.226,0x0182e4ff)
end

local function taxi(g, y, z, width, level)
    local w = math.min(0.528, width)
    if level == 2 then return g:box(0,y+0.086,z, w,0.172,0.184,gold) end
    g:box(0,y+0.017,z, w,0.043,0.212,dark)
    if level == 1 then return g:box(0,y+0.111,z, w*0.914,0.15,0.184,gold) end
    shell(g, {
        {y+0.035,w*0.483,z-0.092,z+0.092,0.024},
        {y+0.171,w*0.434,z-0.092,z+0.092,0.028},
        {y+0.189,w*0.411,z-0.074,z+0.074,0.023},
    }, gold)
    lettering(Panel.sign(g, y+0.104,z,0.095,w*0.73,0.143), "TAXI", 0x0b1621, 1)
end

-- Shorten the folding ladder on forward cabs to clear the wind deflector.
local function trade(g, y, z, width, level, halfLength)
    local length = math.min(1.27, 0.6*(halfLength-math.abs(z)))
    if level == 2 then return g:box(0,y+0.08,z, width*0.77,0.16,length,steel) end
    g:box(width*0.217,y+0.122,z, width*0.306,0.111,length*0.72,amber)
    for s = -1, 1, 2 do
        local anchor = z+s*length/4
        g:box(0,y+0.022,anchor, width*0.875,0.09,0.081,dark)
        local x = width*(-0.19+s*0.163)
        g:box(x,y+0.104,z, 0.049,0.076,length,steel)
        if level == 0 then
            g:box(width*0.217,y+0.125,anchor, width*0.312,0.119,0.045,dark)
            for endSign = -1, 1, 2 do
                g:box(x,y+0.104,z+endSign*length/2, 0.053,0.081,0.061,amber)
            end
        end
    end
    if level == 0 then
        for i = -2, 2 do
            g:box(-0.19*width,y+0.109,z+i*length*0.19, width*0.32,0.048,0.056,steel)
        end
    end
end

local build = {[2] = patrol, [3] = taxi, [4] = trade}
function Roof.add(g, spec, level, service)
    if spec.roofY then build[service](g, spec.roofY, spec.roofZ, span(spec), level, spec.halfLength) end
end

return Roof
