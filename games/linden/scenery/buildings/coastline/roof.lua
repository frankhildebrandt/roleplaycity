local Materials = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Dormers = require("games.linden.scenery.buildings.coastline.dormers")
local Roof = {}
local brick = Materials.brick + 0x965143
local reed = Materials.grass + 0x5b4b38

-- A mansard changes pitch at the knee. A clipped gable instead shortens the ridge
-- and caps the upper part of each end in thatch. Both share the same lower shell.
local function folded(k, p, u, v, top, ridge)
    local low = p.eave
    local mid = low + (top-low)*(p.reed and 0.455 or 0.594)
    local knee = u*(p.reed and 0.545 or 0.682)
    for s = -1, 1, 2 do
        local x, m, z, t = s*u, s*knee, s*v, s*ridge
        k:tri(x,low,z, x,low,-z, m,mid,-z, p.roof)
        k:tri(x,low,z, m,mid,-z, m,mid,z, p.roof)
        k:tri(m,mid,z, m,mid,-z, 0,top,-t, p.roof)
        k:tri(m,mid,z, 0,top,-t, 0,top,t, p.roof)
        k:tri(-x,low,z, x,low,z, m,mid,z, p.wall)
        k:tri(-x,low,z, m,mid,z, -m,mid,z, p.wall)
        k:tri(-m,mid,z, m,mid,z, 0,top,t, p.reed and p.roof or p.wall)
        if k.detail == 0 and p.reed then
            k:tube(x*0.98,low-0.048,-v-0.031, x*0.98,low-0.048,v+0.031, 0.163,0.163,7, p.roof)
            k:tube(-m,mid,z, m,mid,z, 0.085,0.085,6, reed)
            local length = math.sqrt((u-knee)^2+(mid-low)^2)
            local angle = math.atan((mid-low)/(u-knee))
            for t = -1, 1, 2 do
                k:box(t*(u+knee)/2, (low+mid)/2, z+s*0.027, length, 0.161, 0.16, reed, -angle*t)
            end
        end
    end
    if k.detail < 2 then
        k:box(0,low-0.1,0, u*2,0.2,v*2, p.reed and reed or p.roof)
    else
        k:tri(-u,low,-v, u,low,-v, u,low,v, p.roof)
        k:tri(-u,low,-v, u,low,v, -u,low,v, p.roof)
    end
end

-- Cap just the exposed shoulders. Continuous horizontal stripes would cut through the loft windows.
local function steps(k, p, u, z)
    local n = math.max(4, math.floor(u+0.5))
    local rise = (p.h-p.eave-0.04)/n
    local s = z > 0 and 1 or -1
    for i = 1, n do
        local half = u*(n-i+1)/n
        local y = p.eave+i*rise
        if k.detail == 2 then
            k:panel(0, y-rise/2, z+s*0.131, half*2, rise, p.wall)
        else
            k:box(0,y-rise/2,z+s*0.047, half*2,rise,0.168, p.wall)
        end
        if k.detail == 0 then
            if i == n then
                k:box(0,y-0.023,z+s*0.04, 2*half+0.112,0.126,0.264, Joinery.stone)
            else
                for t = -1, 1, 2 do
                    k:box(t*(half-u/(2*n)),y-0.033,z+s*0.04, u/n+0.092,0.105,0.256, Joinery.stone)
                end
            end
        end
    end
    return z+s*0.131
end

local function loft(k, p, u, z, top)
    local rise = top-p.eave
    local s = z > 0 and 1 or -1
    if p.form == "steps" then
        z = steps(k, p, u, z)
    elseif not p.reed and p.form ~= "mansard" and k.detail <= 1 then
        Dormers.rakes(k, 0, z+s*0.025, u, p.eave, top, Joinery.white)
    end
    if k.detail > 1 then return end
    local count = p.reed and u >= 5.3 and 3 or (u >= 3.78 and 2 or 1)
    local height = math.min(rise*(p.reed and 0.31 or 0.417), 1.37)
    for i = 1, count do
        local x = (i-(count+1)/2)*math.min(2.545,u*0.365)
        local shutters = p.reed and i == 2 and count == 3
        Joinery.window(k, x, p.eave+0.282+height/2, z, height*0.852, height, shutters and p.paint, not p.gable)
    end
    if k.detail == 0 and not p.reed and rise > 2.86 then
        local y = p.eave + rise*0.743
        k:tube(0,y,z, 0,y,z+s*0.095, 0.30,0.30,12, Joinery.white)
        k:tube(0,y,z+s*0.089, 0,y,z+s*0.122, 0.207,0.207,12, p.paint)
        k:panel(0,y,z+s*0.14, 0.041,0.437, Joinery.white)
        k:panel(0,y,z+s*0.152, 0.437,0.041, Joinery.white)
    end
end

-- Half the span and half the ridge. A roof without a gable to the street lies a quarter turn from its house.
local function extents(p)
    local overhang = (p.form == "long" or p.form == "cross") and 0.192 or 0.32
    if p.gable then return p.w/2+0.205, p.d/2+0.105 end
    return p.d/2+overhang, p.w/2+0.055
end

local function stack(p, seed)
    local u, v = extents(p)
    return u*(p.form == "mansard" and 0.853 or 0.51), v*(seed%2 == 0 and 0.635 or -0.635)
end

-- The place of the chimney as seen from the middle of the house.
function Roof.flue(p, seed)
    local x, z = stack(p, seed)
    if p.gable then return x, z end
    return Frame.place(x, z)
end

local function chimney(k, p)
    local x, z = stack(p, k.b.seed)
    local low, high = p.eave+0.117, p.h-0.176
    k:box(x,(low+high)/2,z, 0.651,high-low,0.748, brick)
    if k.detail < 2 then
        k:box(x, high+0.037, z, 0.79, 0.17, 0.879, Joinery.stone)
        k:box(x, high+0.117, z, 0.671, 0.085, 0.743, k.iron)
    end
end

function Roof.draw(k, p)
    local roof = p.gable and k or Frame.turn(k)
    local u, v = extents(p)
    local top = p.h - (p.reed and 0.193 or 0.093)
    local ridge = p.reed and v*0.565 or v
    if p.reed or p.form == "mansard" then
        folded(roof, p, u, v, top, ridge)
    else
        roof:gable(0, 0, u*2, v*2, p.eave, top, p.wall, p.roof, false, p.form == "steps")
    end
    if k.detail == 3 then return end
    for s = -1, 1, 2 do
        if p.gable or not Frame.joined(k.b, s) then loft(roof, p, u, s*v, top) end
    end
    chimney(roof, p)
    if k.detail == 0 then
        local r = p.reed and 0.213 or 0.116
        roof:tube(0,top-0.025,-ridge-0.034, 0,top-0.025,ridge+0.034, r,r,8, p.reed and reed or p.roof)
    end
    Dormers.draw(k, p, u, 2*v)
end

return Roof
