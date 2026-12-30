local mounts = require("games.linden.vehicles.custom.mounts")
local quad = require("games.linden.vehicles.surfaces").quad
local carbon, satin, burnt, red = 0x171e24, 0xaab4b9, 0x6a7fc4, 0xd62531
local Aero = {}

-- Height above the deck, depth and tilt of a blade on two stands. End plates and stands that reach over the blade are
-- for the racetrack.
local blades = {
    [3] = {0.13, 0.19, -0.1}, [4] = {0.27, 0.26, -0.16, plates = true},
    [5] = {0.29, 0.28, -0.19, plates = true, swan = true},
}

local function stands(g, x, y, z, height, depth, swan)
    for side = -1, 1, 2 do
        if swan then
            g:box(side*x,y+height/2+0.03,z-depth*0.55, 0.013,height+0.08,0.075,carbon,0,0.12)
            g:box(side*x,y+height+0.052,z-depth*0.22, 0.013,0.04,depth*0.62,carbon)
        else
            g:box(side*x,y+height/2-0.01,z-0.02, 0.014,height+0.02,0.1,carbon,0,-0.14)
        end
    end
end

local function blade(g, mount, shape, level, tint)
    local y, z, half = unpack(mount.wing)
    local height, depth, tilt = unpack(shape)
    if mount.wing.hatch then height, half = height*0.42, half*1.06 end
    if not shape.plates then half = half*0.96 end
    stands(g, half*0.56, y, z, height, depth, shape.swan)
    g:box(0,y+height,z+0.02, 2*half,0.021,depth,shape.plates and carbon or tint,0,tilt)
    if level > 0 then return end
    g:box(0,y+height+0.026,z+0.02+depth*0.5, 2*half,0.016,0.03,carbon,0,tilt)
    if not shape.plates then return end
    for side = -1, 1, 2 do g:box(side*half,y+height-0.02,z+0.02, 0.012,0.13,depth*1.12,tint,0,tilt/2) end
end

-- A thin lip and a kicked-up tail stand directly on the bodywork.
local function lip(g, mount, height, depth, tint)
    local y, z, half = unpack(mount.wing)
    for side = -1, 1, 2 do
        local function rib(x, drop)
            local h = height*drop
            return {{side*x,y-0.03,z-depth}, {side*x,y+h,z+depth*0.42}, {side*x,y+h-0.014,z+depth*0.46}, {side*x,y-0.05,z+depth*0.2}}
        end
        local a, b = rib(0, 1), rib(half, 0.72)
        for i = 1, 3 do
            if side > 0 then quad(g, a[i], a[i+1], b[i+1], b[i], tint)
            else quad(g, b[i], b[i+1], a[i+1], a[i], tint) end
        end
    end
end

local function spoiler(g, mount, choice, level, tint)
    if choice == 1 then return lip(g, mount, 0.035, 0.09, carbon) end
    if choice == 2 then return lip(g, mount, 0.1, 0.2, tint) end
    blade(g, mount, blades[choice], level, tint)
end

-- A strip around the wheel opening that covers a wider tyre.
local function flare(g, x, z, radius, level, tint)
    local steps, last = level == 0 and 14 or 6, nil
    for i = 0, steps do
        local a = math.pi*(0.02+0.96*i/steps)
        local u, v = -math.cos(a), math.sin(a)
        local function at(r, out) return {out, radius+r*v, z+r*u} end
        local row = {at(radius+0.045, x-0.02), at(radius+0.05, x+0.052), at(radius+0.095, x+0.046), at(radius+0.15, x-0.012)}
        if last then
            for j = 1, 3 do
                local p, q, r, s = last[j], last[j+1], row[j+1], row[j]
                local color = j == 1 and carbon or tint
                quad(g, p, q, r, s, color)
                quad(g, {-s[1],s[2],s[3]}, {-r[1],r[2],r[3]}, {-q[1],q[2],q[3]}, {-p[1],p[2],p[3]}, color)
            end
        end
        last = row
    end
end

-- How far each kit reaches out below the bumpers and the sills.
local reach = {0.035, 0.06, 0.028}

local function kit(g, spec, mount, choice, level, tint)
    local out, y, x = reach[choice], unpack(mount.foot)
    local color, z = choice == 3 and carbon or tint, mount.ends
    local span = 2*(spec.axle-spec.radius)-0.24
    for side = -1, 1, 2 do
        g:box(side*(x+out/2-0.01),y+0.03,0, out+0.05,0.075,span,color)
        g:box(side*(x+out-0.004),y-0.004,0, 0.045,0.012,span*0.98,carbon)
        g:box(0,y+0.025,side*(z+out/2-0.03), 2*x-0.42,0.07,out+0.09,color)
        g:box(0,y-0.012,side*(z+out-0.02), 2*x-0.38,0.012,0.1,carbon)
    end
    if choice == 2 then
        flare(g, mount.arch[1], -spec.axle, spec.radius, level, tint)
        flare(g, mount.arch[2], spec.axle, spec.radius, level, tint)
    end
    if level > 0 then return end
    for i = -2, 2 do g:box(i*0.2,y+0.02,z+out+0.012, 0.012,0.09,0.09,carbon) end
    if choice == 3 then g:box(0.52,y+0.13,-z-out-0.01, 0.045,0.075,0.012,red) end
end

local function pipe(g, x, y, z, radius, tint)
    g:tube(x,y,z-0.12, x,y,z+0.05, radius,radius,14,tint)
    g:tube(x,y,z+0.049, x,y,z+0.052, radius*0.8,radius*0.8,14,0x0c1013)
end

local function exhaust(g, mount, choice)
    local x, y = unpack(mount.pipe)
    for side = -1, 1, 2 do
        if choice == 1 then pipe(g, side*x, y, mount.ends, 0.058, satin)
        elseif choice == 3 then
            for i = -1, 1, 2 do pipe(g, side*x+i*0.062, y, mount.ends, 0.05, burnt) end
        end
    end
    if choice == 2 then pipe(g, x, y, mount.ends+0.03, 0.082, satin) end
end

-- Add the visible parts of the workshop to a finished body. Distant cars only keep their spoiler.
function Aero.build(g, spec, kind, level, fit, tint)
    local mount = mounts[kind]
    if not mount then return end
    if fit.spoiler > 0 then spoiler(g, mount, fit.spoiler, level, tint) end
    if level == 2 then return end
    if fit.kit > 0 then kit(g, spec, mount, fit.kit, level, tint) end
    if fit.exhaust > 0 and level == 0 then exhaust(g, mount, fit.exhaust) end
end

return Aero
