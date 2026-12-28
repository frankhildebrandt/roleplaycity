local Curves = {}

function Curves.segments(car, level)
    if level == 2 then return 1 end
    return level == 0 and car.corners or math.max(2, math.floor(car.corners/2))
end

-- Share the quarter-circle samples between the wings, shoulders and wraparound lamps.
function Curves.corner(car, t)
    local angle = t*math.pi/2
    local u,v = math.sin(angle), 1-math.cos(angle)
    return car.stripeX-car.bevel*(1-u), car.bodyZ-car.bevel*v, u,v
end

-- A quadratic turns the vertical flank into a horizontal lip at the foot of the window.
function Curves.shoulder(car, edge, x, y, t)
    return edge-(edge-x)*t*t, y-(y-car.belt)*(1-t)^2
end

-- Limit the tangents at each station to keep a level roof or a straight waist perfectly flat.
local function slope(a, b, c, key)
    if not a or not a[key] or not c or not c[key] then return 0 end
    local u = (b[key]-a[key])/(b[1]-a[1])
    local v = (c[key]-b[key])/(c[1]-b[1])
    return u*v > 0 and 2*u*v/(u+v) or 0
end

local function between(stations, i, t)
    local a,b = stations[i], stations[i+1]
    local dz = b[1]-a[1]
    local p = {a[1]+dz*t}
    for key = 2, math.min(#a, #b) do
        local u = slope(stations[i-1], a, b, key)
        local v = slope(a, b, stations[i+2], key)
        p[key] = a[key]+(b[key]-a[key])*t*t*(3-2*t)+dz*t*(1-t)*((1-t)*u-t*v)
    end
    return p
end

local function endcap(car, a, b, t)
    local edge, _, u, v = Curves.corner(car, t)
    local p = {a[1]+(b[1]-a[1])*v, a[2]+(b[2]-a[2])*u, edge = edge}
    for k = 3, #a do p[k] = a[k]+(b[k]-a[k])*(u*0.72+v*0.28) end
    return p
end

-- Use common end stations for the upper and lower wings, and a tighter bow on the roof.
function Curves.samples(car, level, stations, roof)
    local count = Curves.segments(car, level)
    local last = #stations
    local points = {stations[1]}
    for i = 1, last-1 do
        local a,b = stations[i], stations[i+1]
        if i == 1 or i == last-1 then
            for j = 1, count-1 do
                points[#points+1] = i == 1 and endcap(car, a, b, j/count)
                    or endcap(car, b, a, 1-j/count)
            end
        elseif level == 0 and a[4] and b[4] and a[4] ~= b[4] and b[1]-a[1] > 0.1 then
            local n = roof and 3 or 2
            for j = 1, n-1 do points[#points+1] = between(stations, i, j/n) end
        end
        points[#points+1] = b
    end
    return points
end

return Curves
