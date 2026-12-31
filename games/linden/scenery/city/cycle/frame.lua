local Loft = require("games.linden.scenery.city.cycle.loft")

-- The lugs at both ends are a little thicker than the tube they hold.
local function lugged(k, x, y, u, v, r, color)
    local length = math.sqrt((u-x)^2+(v-y)^2)
    local path, radii = {}, {}
    for i, at in ipairs({0, 0.043, 0.0445, length-0.0445, length-0.043, length}) do
        local t, n = at/length, #path
        path[n+1], path[n+2], path[n+3] = x+(u-x)*t, y+(v-y)*t, 0
        radii[i] = (i < 3 or i > 4) and r+0.003 or r
    end
    Loft.tube(k, path, radii, color, 8)
end

-- Slim stays bow around the rear tyre and end in one flattened dropout per side.
local function stays(k, s, paint)
    Loft.tube(k, {-0.52,0.349,s*0.056, -0.31,0.608,s*0.04, -0.222,0.722,s*0.016}, {0.007,0.008,0.008}, paint, 6)
    Loft.tube(k, {-0.52,0.349,s*0.056, -0.235,0.311,s*0.04, -0.1,0.292,s*0.024}, {0.007,0.01,0.011}, paint, 6)
end

local function fork(k, s, look)
    Loft.tube(k, {0.349,0.709,s*0.037, 0.392,0.585,s*0.043, 0.45,0.433,s*0.049, 0.482,0.379,s*0.051,
                  0.52,0.349,s*0.052},
              {0.0125,0.0125,0.0095,0.008,0.007}, look.paint, 8)
end

return function(k, look)
    local paint, chrome = look.paint, look.chrome
    lugged(k, -0.085,0.29, -0.233,0.759, 0.0145, paint)
    lugged(k, -0.085,0.29, 0.333,0.745, 0.0165, paint)
    lugged(k, -0.222,0.724, 0.309,0.808, 0.0135, paint)
    Loft.tube(k, {0.344,0.716,0, 0.3,0.835,0}, 0.0195, paint, 10)
    for s = -1, 1, 2 do
        stays(k, s, paint)
        fork(k, s, look)
    end
    Loft.tube(k, {0.349,0.709,-0.05, 0.349,0.709,0.05}, 0.0145, paint, 8, true)
    Loft.tube(k, {0.3475,0.707,0, 0.3425,0.7205,0}, 0.0235, chrome, 10, true)
    Loft.tube(k, {0.3015,0.831,0, 0.2955,0.847,0}, {0.0235,0.019}, chrome, 10, true)
    Loft.tube(k, {-0.085,0.29,-0.038, -0.085,0.29,0.038}, 0.0215, paint, 10, true)
    Loft.tube(k, {-0.2295,0.748,0, -0.2345,0.764,0}, 0.0195, chrome, 8, true)
    -- Seat post
    Loft.tube(k, {-0.233,0.759,0, -0.277,0.899,0}, 0.0125, chrome, 8, true)
end
