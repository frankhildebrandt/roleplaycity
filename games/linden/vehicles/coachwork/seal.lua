-- Panels meet without a joint above the tail, beside the diffuser and the apron and in front of the boot. Their corners
-- differ there, so strips of the same paint just below the metal keep daylight out of the hairlines. This adds to
-- seams.lua for a "sealed" body.
local depth, half = 0.003, 0.016

return function(body)
    local s, hull = body.shape, body.hull
    local function strip(surface, count, place)
        local rows = {}
        for i = 0, count do
            rows[i+1] = {}
            for k, side in ipairs({-half, half}) do
                local a, b = place(i/count, side)
                rows[i+1][k] = {a, b, sink = depth}
            end
        end
        body:skin(surface, rows, body.paint)
    end
    local foot, corner = s.boot.window, {s.boot.side, s.boot.front}
    strip("wing", 16, function(t, side) return hull:across(1, (hull.reach + 0.04)*(1-t)), side end)
    strip("deck", 8, function(t, side) return foot[1]*(1-t), foot[2] + side end)
    strip("deck", 2, function(t, side)
        return foot[1] + (corner[1]-foot[1])*t - side, foot[2] + (corner[2]-foot[2])*t
    end)
    strip("wall", 8, function(t, side) return hull:across(1, hull.reach*(1-t)), s.stern.bar + side end)
    strip("wall", 4, function(t, side) return hull:across(1, s.stern.diffuser.half) - side, s.low + (s.stern.bar-s.low)*t end)
    if s.snout then
        strip("wall", 4, function(t, side) return hull:across(-1, s.bonnet.front) - side, s.low + (s.snout.cut-s.low)*t end)
    end
end
