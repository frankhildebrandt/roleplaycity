local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Lantern = {kerb=4.74}
local graphite, zinc = M.iron+0x30383c, M.iron+0x91968e
local oxidized, footing = M.iron+0x735744, M.concrete+0x79766d
local sodium = {y=5.8, z=2.35, depth=1.16, radius=10.6, rgb=0xffbc73, power=1.35, metal=M.iron+0x584c3e}
local works = {y=5.96, z=2.2, depth=1.22, radius=10.6, rgb=0xe6f1fb, power=1.08, metal=M.iron+0x53646b}
local garden = {y=5.24, z=2.6, depth=0.94, radius=9.6, rgb=0xffdaac, power=1.08, metal=M.iron+0x34504b}
local crossing = {y=6.38, z=1.92, depth=1.38, radius=12, rgb=0xc6e5ff, power=1.18, metal=M.iron+0x476276}

-- Follow the road through bends and tile boundaries. The airport service road keeps its sodium heads.
function Lantern.profile(style,bridge)
    if bridge then return crossing end
    if style=="residential" then return garden end
    if style=="estate" or style=="loft" then return works end
    return sodium
end

-- Older sodium heads have a curved refractor. The visor on the pavement side shades the houses.
local function head(k,f)
    k:bevel(0,f.y+0.119,0,0.54,0.19,f.depth,f.metal,k.detail==0 and 0.096 or 0,0.05)
    local glass, length = 0x18000000+f.rgb,f.depth-0.24
    if f==sodium and k.detail==0 then
        k:tube(0,f.y+0.05,-length/2,0,f.y+0.05,length/2,0.151,0.138,6,glass)
    else
        k:box(0,f.y,0,0.39,0.082,length,glass)
    end
    if k.detail>1 then return end
    k:box(0,f.y-0.01,f.depth/2-0.076,0.46,0.15,0.065,graphite)
end

-- The plate sits across the curved casting. Two zinc fasteners face the carriageway.
local function plate(k,z,y,w,h,coat)
    local face = k:at(0,y,z-0.142,180)
    face:box(0,0,0,w,h,0.06,coat)
    for side=-1,1,2 do
        Paint.face(face,0,side*(h/2-0.027),0.033,0.016,0.016,zinc,45)
    end
end

-- Clamp the post to both rails. Spray catches the lower band first.
local function clamps(k,z,coat)
    if k.detail>0 then return k:box(0,1.27,z,0.34,0.21,0.3,graphite) end
    k:post(0,1.174,z,0.164,0.192,graphite,0.156,6)
    k:post(0,0.695,z,0.158,0.15,oxidized,0.149,6)
    plate(k,z,1.27,0.068,0.14,coat)
end

-- Sink the pad through low kerbs. The collar tapers inside the shaft, so it needs no top cap.
local function pedestal(k,z,f)
    if k.detail>0 then return k:box(0,0.36,z,0.32,0.72,0.32,graphite) end
    k:box(0,0.096,z,0.356,0.246,0.356,footing)
    k:post(0,0.205,z,0.168,0.49,graphite,0.15,6)
    k:post(0,0.675,z,0.179,0.24,f==sodium and oxidized or zinc,0,6)
    plate(k,z,0.456,0.118,0.292,f.metal)
end

-- A swept arm and a short return carry the head clear of the pole and the bridge cables.
function Lantern.draw(k,p)
    local f = p.lantern or sodium
    local frame = k:at(p.shift,0,p.lamp*f.z,p.lamp<0 and 180 or 0)
    local z = (p.bridge and 5.79 or Lantern.kerb)-f.z
    local crest = f.y + (p.bridge and 0.68 or 0.43)
    local sides = k.detail>1 and 3 or 4
    frame:post(0,0,z,0.127,f.y-0.05,f.metal,0.076,k.detail>1 and 4 or 6)
    frame:tube(0,f.y-0.19,z,0,crest,0.7,0.095,0.071,sides,f.metal)
    frame:rod(0,crest,0.7,0,f.y+0.15,0.12,0.073,f.metal,sides)
    head(frame,f)
    if k.detail>1 then return end
    frame:rod(0,f.y-1.03,z,0,crest,0.7,0.045,zinc)
    if p.bridge then clamps(frame,z,f.metal) else pedestal(frame,z,f) end
end

-- The light sits below the diffuser, including on the staggered South Channel Bridge.
function Lantern.light(renderer,p,power)
    local f = p.lantern
    local x,z = p.shift,p.lamp*f.z
    renderer:light(p.x+x*p.c+z*p.s,p.y+f.y-0.18,p.z+z*p.c-x*p.s,f.radius,f.rgb,f.power*power,true)
end

return Lantern
