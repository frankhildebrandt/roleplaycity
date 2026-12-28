local Chassis = require("games.linden.vehicles.chassis")
local Panels = require("games.linden.vehicles.convertibles.panels")
local canopy = require("games.linden.vehicles.convertibles.canopy")
local sin, cos, atan2 = math.sin, math.cos, math.atan2
local seal = 0x222c34

-- The two tapered pillars leave a full opening between the upper and lower bows.
local function bow(g, h, z, level, accent)
    local lower = {{0.559,-0.032,0}, {0.737,-0.035,-0.025}, {0.726,0,0.04}, {0.56,0,0.04}}
    local upper = {{0.495,h,z}, {0.694,h,z-0.012}, {0.643,h+0.052,z+0.046}, {0.501,h+0.056,z+0.052}}
    if level == 0 then
        lower = {lower[1], {0.717,-0.035,-0.025}, {0.734,-0.028,-0.016}, {0.737,-0.015,0.01},
                 {0.731,-0.004,0.032}, {0.717,0,0.04}, lower[4]}
        upper = {upper[1], {0.675,h,z-0.012}, {0.691,h+0.012,z-0.007}, {0.688,h+0.027,z+0.012},
                 {0.671,h+0.046,z+0.034}, upper[3], upper[4]}
    end
    for i = 1, #lower do
        local j = i%#lower+1
        Panels.quad(g, lower[i], upper[i], upper[j], lower[j], i == 1 and seal or accent)
    end
    for i = 2, #lower-1 do
        Panels.triangle(g, lower[1], lower[i], lower[i+1], seal)
        Panels.triangle(g, upper[1], upper[i+1], upper[i], accent)
    end
    if level == 0 then Panels.header(g, 0.602,h+0.038,z+0.018, 0.032,0.029,accent)
    else g:box(0,h+0.03,z+0.018, 1.28,0.067,0.056,accent) end
    if level == 2 then return end
    g:box(0,-0.015,0, 1.418,0.05,0.024,accent)
    if level == 0 then
        g:tube(-0.608,h,z, 0.608,h,z, 0.038,0.038,12,seal)
        for side = -1, 1, 2 do
            g:tube(side*0.561,0,0.02, side*0.493,h,z+0.027, 0.016,0.015,5,seal)
            g:tube(side*0.714,0,0, side*0.742,0,0, 0.036,0.034,8,seal)
        end
    end
end

local function tray(g, model, level, paint)
    local length = model.wellEnd-model.wellStart
    g:box(0,-0.017,0, 1.488,0.034,length,paint)
    if level ~= 0 then return end
    local half, y = length/2, 0.002
    Panels.quad(g, {0.726,y,-half}, {0.726,y,half}, {0.743,y,half}, {0.743,y,-half}, seal)
    for _, z in ipairs({-half,half-0.014}) do
        Panels.quad(g, {0,y,z}, {0,y,z+0.014}, {0.726,y,z+0.014}, {0.726,y,z}, seal)
    end
end

local function mesh(build, ...)
    local g = Geometry.new()
    build(g, ...)
    if g.smooth then g:smooth(38) end
    g:upload()
    return g
end

-- Compose the local X hinge after the car's roll. The renderer takes Y-X-Z Euler angles.
local function swing(yaw, pitch, roll, angle)
    if roll == 0 or angle == 0 then return yaw, pitch+angle, roll end
    local cp, sp, cr, sr = cos(pitch), sin(pitch), cos(roll), sin(roll)
    local c, s = cos(angle), sin(angle)
    return yaw + atan2(sr*s, cp*c-sp*cr*s),
           math.asin(math.max(-1, math.min(1, cp*cr*s+sp*c))),
           atan2(cp*sr, cp*cr*c-sp*s)
end

local function ease(t)
    t = math.max(0, math.min(1, t))
    return t*t*(3-2*t)
end

return function(model)
    local y = model.deck+0.043
    local h, z = model.spec.height-0.09-y, model.joint-model.pivot
    local travel = atan2(h, z) - math.asin(0.055/math.sqrt(h*h+z*z))

    -- First fold the bows, then lower the whole package into its well.
    return function(renderer, cache, car, pitch, roll, level, t, paint, accent)
        if not cache.bow then
            accent = accent or model.spec.accent
            cache.bow = mesh(bow, h, z, level, accent)
            cache.canopy = mesh(canopy, model, level, accent)
            if level < 2 then cache.tray = mesh(tray, model, level, paint or model.spec.paint) end
        end
        local progress = ease(t/0.8)
        local drop = 0.157*ease((t-0.78)/0.22)
        local angle = travel*progress
        if cache.tray then
            local x, b, d = Chassis.mount(car, pitch, roll, 0, model.deck-drop, (model.wellStart+model.wellEnd)/2)
            renderer:draw(cache.tray, x, b, d, car.yaw, pitch, roll)
        end
        local x, b, d = Chassis.mount(car, pitch, roll, 0, y-drop, model.pivot)
        renderer:draw(cache.bow, x, b, d, swing(car.yaw, pitch, roll, angle))
        local lift = 0.245*sin(math.pi*progress) + 0.018*progress
        local dy = y - drop + h*cos(angle) - z*sin(angle)
        local dz = model.pivot + h*sin(angle) + z*cos(angle)
        x, b, d = Chassis.mount(car, pitch, roll, 0, dy, dz)
        renderer:draw(cache.canopy, x, b, d, swing(car.yaw, pitch, roll, lift))
    end
end
