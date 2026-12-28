local sin, cos, pi = math.sin, math.cos, math.pi
local function ignore() end

-- Read one meridian from the actual tyre mesh, excluding the brake rotors inside it.
local function section(v, front)
    local points, tyre = {}, {box = ignore, tube = ignore, oval = ignore}
    function tyre:triangle(x, y, z, _, _, _, a, b, c)
        if z == 0 and c == 0 and math.min(y,b) > v.radius*0.55 then
            points[#points+1] = {x, y}
            points[#points+1] = {(x+a)/2, (y+b)/2}
        end
    end
    v.wheel(tyre, 0, front)
    assert(#points >= 4, "Missing tyre section")
    return points
end

-- Project a rolling tyre sample onto each finite tube of the fork, stays and drivetrain.
local function tubes(v, make)
    local parts = {triangle = ignore, box = ignore, oval = ignore}
    function parts:tube(x, y, z, u, b, w, base, tip)
        local dx, dy, dz = u-x, b-y, w-z
        local d = dx*dx + dy*dy + dz*dz
        self[#self+1] = function(a, h, c)
            a, h, c = a-x, h-y, c-z
            local t = (a*dx + h*dy + c*dz)/d
            if t < 0 or t > 1 then return end
            local r = base + (tip-base)*t
            assert((a-t*dx)^2+(h-t*dy)^2+(c-t*dz)^2 >= r*r, v.name .. " tyre clips a tube")
        end
    end
    make(parts, 0, v.paint, v.accent)
    return parts
end

return function(v)
    local body, fork = tubes(v, v.build), tubes(v, v.handlebar)
    for _, front in ipairs({true, false}) do
        local steps = front and 10 or 0
        for _, p in ipairs(section(v, front)) do
            for j = 0, 95 do
                local a = j*pi/48
                local x, y, z = p[1], v.radius+p[2]*cos(a), p[2]*sin(a)
                if front then
                    for _, test in ipairs(fork) do test(x, y-v.handleY, z) end
                end
                for i = -steps, steps do
                    local c, s = cos(i*0.062), sin(i*0.062)
                    local u, w = x*c+z*s, z*c-x*s + (front and -v.axle or v.axle)
                    for _, test in ipairs(body) do test(u, y, w) end
                end
            end
        end
    end
end
