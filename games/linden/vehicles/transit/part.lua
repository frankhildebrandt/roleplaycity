local Hull = require("games.linden.vehicles.transit.hull")
-- What all parts of a vehicle on the Boddengut chassis share: the wheels, the seats and the plates.
local common = {
    hull = Hull, axle = 2.06, radius = 0.435, seatX = -0.54, seatY = 0.82, seatZ = -2.34, plateY = 0.529, frontZ = -3.536,
}

return function(shape)
    local spec = {coach = shape}
    for key, value in pairs(common) do spec[key] = value end
    return spec
end
