local Materials = require("games.linden.scenery.materials")
local Lookout = require("games.linden.island.lookout")
local Timber = require("games.linden.scenery.buildings.timber")
local oak, pine = Materials.planks + 0x694633, Materials.planks + 0xb07c4d
local polished = Materials.palette(Materials.planks, {0xc59361, 0xbc8f61, 0xc89968})
local colors = {foot = Materials.concrete + 0x938776, beam = oak, floor = pine, roof = oak}

-- Project a small chamfer below the downhill edge without shortening the walking surface.
local function nosing(k, x, top, z, w, d)
    local function endFace(a, low, z1, b, high, z2)
        k:tri(x-a,low,z1, x+a,low,z1, x+b,high,z2, pine)
        k:tri(x-a,low,z1, x+b,high,z2, x-b,high,z2, pine)
    end
    local base = top - 0.1
    for s = -1, 1, 2 do
        local dx, dz, inset = s*w/2, s*d/2, s*(w/2-0.03)
        local edge = z+dz
        if s*x < 0 then
            local lip, y = edge+s*0.009, top-0.012
            local half = dx + (inset-dx)*(top-y)/(top-base)
            endFace(inset, base, edge, half, y, lip)
            endFace(half, y, lip, dx, top, edge)
            k:tri(x+inset,base,edge, x+dx,top,edge, x+half,y,lip, pine)
            k:tri(x-inset,base,edge, x-half,y,lip, x-dx,top,edge, pine)
        else
            endFace(inset, base, edge, dx, top, edge)
        end
        k:tri(x+inset,base,edge, x+inset,base,z-dz, x+dx,top,z-dz, pine)
        k:tri(x+inset,base,edge, x+dx,top,z-dz, x+dx,top,edge, pine)
    end
end

-- The passage curves inwards at the turns and flares over each leading edge.
local function tread(k, x, y, z, w, h, d)
    local top, back, front = y+h/2, z-d/2, z+d/2
    local function strip(left, u, right, v, color)
        k:tri(left,top,back, u,top,front, v,top,front, color)
        k:tri(left,top,back, v,top,front, right,top,back, color)
    end
    local function path(v)
        local center = x * (1 - 0.16*(v/Lookout.half)^2)
        local half = 0.33 - 0.1*x*(v-z)
        return center-half-0.034*math.sin(2.7*v+top), center+half+0.027*math.sin(3.2*v-0.7*top)
    end
    local left, right = path(back)
    local u, v = path(front)
    strip(x-w/2, x-w/2, left, u, pine)
    strip(left, u, right, v, polished[1 + math.floor(top*7)%#polished])
    strip(right, v, x+w/2, x+w/2, pine)

    nosing(k, x, top, z, w, d)
    k:box(x, y-0.05, z, w-0.06, h-0.1, d, oak)
end

-- Recess the crossbar in the posts. Roof supports already fill the corners and midpoints of the perimeter.
local function railing(k, x, y, z, w, h, d, climb)
    local length = math.sqrt(d*d + climb*climb)
    local pitch = -math.atan(climb / d)
    k:box(x, y + h/2 - 0.06, z, w, 0.12, length, oak, 0, pitch)
    if k.detail > 0 then return end
    k:box(x, y, z, w-0.02, 0.09, length-0.02, pine, 0, pitch)
    local span = math.max(w, d)
    local count = math.ceil(span / 1.4)
    local inset = span > 2*Lookout.half and 1 or 0
    for i = inset, count-inset do
        if inset == 0 or i*2 ~= count then
            local t = i/count - 0.5
            k:box(x + t*(w - 0.1), y + t*climb, z + t*(d - 0.1), 0.1, h, 0.1, oak)
        end
    end
end

local function brace(k, x, y, z, w, h, d, climb)
    local dx, dz = w > d and w/2 or 0, d > w and d/2 or 0
    k:tube(x-dx, y-climb/2, z-dz, x+dx, y+climb/2, z+dz, h/2, h/2, 4, pine)
end

return function(k, b)
    local sill
    Lookout.parts(b, function(kind, x, y, z, w, h, d, climb)
        if kind == "rail" then
            if k.detail <= 1 then railing(k, x, y, z, w, h, d, climb or 0) end
        elseif kind == "brace" then
            if k.detail <= 2 then brace(k, x, y, z, w, h, d, climb) end
        elseif kind == "ramp" then
            k:box(x, y, z, w, h, math.sqrt(d*d + climb*climb), oak, 0, -math.atan(climb/d))
        elseif kind == "tread" then
            tread(k, x, y, z, w, h, d)
        elseif kind == "leg" or kind == "post" then
            Timber.post(k, x, y, z, w, h, d, oak, kind == "leg" and sill)
        else
            if kind == "foot" then sill = y+h/2 end
            k:box(x, y, z, w, h, d, colors[kind])
        end
    end, k.detail > 0)
    k:spire(b.w, b.d, b.h * 0.92, b.h, 0x3a645b)
end
