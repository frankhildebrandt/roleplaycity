local curve = require("games.linden.vehicles.coachwork.curve")

-- Swellings that run along the car on the bonnet and the boot, like the wings above the wheels. Each one names the
-- distance of its crest from the middle and its height as curves along the car, and how far it runs out towards the
-- middle ("inner") and the side ("outer"). A "sharp" one falls off straight, so its crest is an edge. Returns the height
-- that they add at a place X, Z.
return function(list)
    local ridges = {}
    for i, r in ipairs(list) do
        ridges[i] = {at = curve(r.at), high = curve(r.high), inner = r.inner, outer = r.outer, sharp = r.sharp}
    end
    return function(x, z)
        local sum = 0
        for _, r in ipairs(ridges) do
            local away = math.abs(x) - r.at(z)
            local left = 1 - math.min(1, away < 0 and -away/r.inner or away/r.outer)
            sum = sum + r.high(z) * (r.sharp and left or left*left*(3 - 2*left))
        end
        return sum
    end
end
