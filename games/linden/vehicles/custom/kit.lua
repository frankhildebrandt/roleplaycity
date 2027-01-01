local Loft = require("games.linden.vehicles.custom.loft")
local carbon, satin, red = 0x3d171e24, 0x1a1f23, 0xd62531
local Kit = {}

-- How far each kit stands off the body and how deep it hangs below its edge, in metres. The dark blade stands out
-- below it.
local sizes = {{out = 0.030, deep = 0.022, blade = 0.024}, {out = 0.050, deep = 0.030, blade = 0.030},
               {out = 0.026, deep = 0.018, blade = 0.040}}
local clearance, height = 0.085, 0.10
local coarse = {1,2,4,7,9}

-- The top and the bottom of a kit. It keeps off the road on low cars and hangs deeper where a body ends high.
local function band(y, size)
    local bottom = math.max(clearance, y - size.deep - math.max(0, math.min(0.07, 0.6*(y-0.17))))
    return bottom + height, bottom
end

-- A painted skin that leaves the body at a flat angle, rounds its lower edge and ends in a thin blade.
local function skin(frame, size, colour, reach, rise)
    local out, tip, top, low = size.out, size.out + size.blade*reach, band(frame.y, size)
    top, low = top - frame.y + rise, low - frame.y
    return {{-0.014,top+0.008}, {0.010,top,colour}, {out*0.8,top-0.028,colour}, {out,low+0.036,colour},
            {out-0.004,low+0.016,colour}, {tip-0.006,low+0.014+rise,satin}, {tip,low+0.008+rise,satin},
            {tip-0.006,low+rise,satin}, {-0.05,low,satin}}
end

-- Split the lower edge of the body at the wheel openings into nose, sill and tail.
local function runs(skirt)
    local list, run = {}, {}
    for _, p in ipairs(skirt) do
        run[#run+1] = p
        if p.gap then list[#list+1], run = run, {} end
    end
    list[#list+1] = run
    return list
end

-- A racing blade ends in an upright plate in front of the wheel, which turns the air round the tyre.
local function winglet(g, p, size)
    local top, low = band(p[2], size)
    local x = p[1] + size.out + 0.012
    Loft.plate(g, x, 0.01, {
        {{low+0.05,p[3]-0.19}, {low+0.01,p[3]-0.20}}, {{top+0.02,p[3]-0.10}, {low,p[3]-0.10}},
        {{top+0.05,p[3]-0.015}, {low,p[3]-0.015}},
    }, carbon)
end

-- The blade is longest in the middle of the nose and sweeps back to the wheels.
local function nose(g, run, size, colour, level, raced)
    Loft.sweep(g, Loft.frames(run, 1), 1, function(frame)
        return Loft.thin(skin(frame, size, colour, 1.35 - 0.75*frame.share, 0), level, coarse)
    end)
    if raced and level == 0 then winglet(g, run[#run], size) end
end

-- In front of the rear wheel the skin sweeps up and the blade turns into a small fin.
local function sill(g, run, size, colour, level)
    Loft.sweep(g, Loft.frames(run, 1), 1, function(frame)
        local kick = math.max(0, 1 - frame.rest/0.22)^2
        return Loft.thin(skin(frame, size, colour, 0.8 + 0.5*kick, 0.05*kick), level, coarse)
    end)
end

-- A dark face between the corners of the tail. It rises to the rear under the bumper.
local function ramp(frame, size)
    local top, low = band(frame.y, size)
    top, low = top - frame.y, low - frame.y
    return {{-0.014,top+0.008}, {0.012,top,carbon}, {0.034,top-0.016,carbon}, {0.034,top-0.028,carbon},
            {0.018,top-0.034,satin}, {0.008,low+0.04,satin}, {0.004,low+0.008,satin}, {-0.03,low-0.004,satin},
            {-0.20,low-0.008,satin}}
end

-- Fins that stand out by "reach" behind the tail.
local function fins(g, frame, size, width, reach)
    local top, low = band(frame.y, size)
    local z = frame.z
    for i = 0, 2 do
        Loft.plate(g, (i+0.5)*width/3, 0.011, {
            {{top-0.026,z-0.02}, {top-0.030,z+0.036+0.3*reach}}, {{low+0.045,z-0.04}, {low+0.05,z+0.050+0.8*reach}},
            {{low-0.006,z-0.09}, {low-0.008,z+0.044+reach}}, {{low-0.014,z-0.20}, {low-0.016-0.2*reach,z+0.022+0.9*reach}},
        }, carbon)
    end
end

-- The corners of the tail belong to the skin, the middle to the diffuser, which frames the pipes. A car with an "open"
-- tail keeps its own one.
local function tail(g, run, size, colour, width, choice, level, open)
    local corner, middle = {}, {}
    for _, p in ipairs(run) do
        local list = p[1] > width and corner or middle
        list[#list+1] = p
    end
    local a, b = corner[#corner], middle[1]
    local t = (width-a[1])/(b[1]-a[1])
    local seam = {width, a[2]+t*(b[2]-a[2]), a[3]+t*(b[3]-a[3])}
    corner[#corner+1] = seam
    table.insert(middle, 1, seam)
    Loft.sweep(g, Loft.frames(corner, 1), 1, function(frame)
        return Loft.thin(skin(frame, size, colour, 0.5, 0), level, coarse)
    end)
    if open then return end
    local frames = Loft.frames(middle, 1)
    Loft.sweep(g, frames, 1, function(frame) return Loft.thin(ramp(frame, size), level, coarse) end)
    if level > 0 then return end
    fins(g, frames[#frames], size, width, choice > 1 and 0.055 or 0)
    if choice == 3 then
        local last = frames[#frames]
        local _, low = band(last.y, size)
        g:box(0, low+0.05, last.z+0.012, 0.07, 0.036, 0.03, red)
    end
end

function Kit.build(g, mount, choice, level, tint)
    local size, colour = sizes[choice], choice == 3 and carbon or tint
    local front, side, rear = unpack(runs(mount.skirt))
    nose(g, front, size, colour, level, choice == 3)
    sill(g, side, size, colour, level)
    tail(g, rear, size, colour, mount.diffuser or math.max(0.68, mount.pipe[1]+0.06), choice, level, mount.diffuser)
end

return Kit
