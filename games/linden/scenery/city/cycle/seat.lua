local Loft = require("games.linden.scenery.city.cycle.loft")
local cos, sin, pi = math.cos, math.sin, math.pi

-- From tail to nose: x, half width, underside and crown.
local stations = {
    {-0.392,0.048,0.921,0.939}, {-0.38,0.071,0.909,0.952}, {-0.35,0.085,0.901,0.96}, {-0.305,0.081,0.9,0.957},
    {-0.258,0.056,0.902,0.95}, {-0.208,0.032,0.905,0.947}, {-0.15,0.024,0.908,0.947}, {-0.121,0.018,0.911,0.943},
    {-0.111,0.008,0.918,0.934},
}

-- The crown dips along the middle, the flanks roll under into a flat belly.
local function shell(k, color)
    local loops = {}
    for i, station in ipairs(stations) do
        local x, half, low, high = unpack(station)
        local loop, middle, rise = {}, (low+high)/2, (high-low)/2
        for j = 1, 12 do
            local a = (j-0.5)*pi/6
            local c, s = cos(a), sin(a)
            local up = s > 0 and s^0.7 or -math.min(1,-1.7*s)
            local dip = s > 0.9 and 0.0045*math.min(1,half/0.05) or 0
            loop[j] = {x, middle+rise*up-dip, -half*c}
        end
        loops[i] = loop
    end
    local first, last = stations[1], stations[#stations]
    table.insert(loops, 1, Loft.pinch(first[1]-0.003,(first[3]+first[4])/2,0,12))
    loops[#loops+1] = Loft.pinch(last[1]+0.003,(last[3]+last[4])/2,0,12)
    Loft.skin(k, loops, color)
end

return function(k, look)
    shell(k, look.leather)
    for s = -1, 1, 2 do
        Loft.tube(k, {-0.14,0.911,s*0.008, -0.2,0.893,s*0.02, -0.3,0.89,s*0.024, -0.352,0.876,s*0.052},
                  0.0035, look.steel, 5)
        -- Coils of the sprung tail
        local path, radii = {}, {}
        for i = 0, 4 do
            local n = #path
            path[n+1], path[n+2], path[n+3] = -0.352,0.872+i*0.008,s*0.052
            radii[i+1] = i%2 == 0 and 0.009 or 0.014
        end
        Loft.tube(k, path, radii, look.steel, 6)
    end
    Loft.tube(k, {-0.277,0.889,-0.03, -0.277,0.889,0.03}, 0.011, look.steel, 6, true)
end
