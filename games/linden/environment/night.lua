local ease = require("games.linden.environment.cells").ease
-- The light of the night. It follows from the shared clock and the place alone, so everybody sees the same sky.
local Night = {}

-- Towns whose street lamps outshine faint stars, up to this distance in metres.
Night.towns = {
    {name = "Lindenholm", x = 0, z = 0, reach = 1100},
    {name = "Westhafen", x = -3582, z = -694, reach = 500},
    {name = "Südhafen", x = 426, z = 3574, reach = 600},
    {name = "Klint", x = 400, z = 12000, reach = 2600},
}

-- The light of the moon as a share of a full one high in the sky.
function Night.moonlight(height, phase)
    return (0.5 - 0.5 * math.cos(2 * math.pi * phase)) * ease((height - 0.04) / 0.26)
end

-- One in the middle of a town, zero in the open country.
function Night.townlight(x, z)
    local most = 0
    for _, town in ipairs(Night.towns) do
        local distance = math.sqrt((x - town.x)^2 + (z - town.z)^2)
        most = math.max(most, ease(2 * (1 - distance / town.reach)))
    end
    return most
end

-- How clearly the Milky Way shows. It needs a night without moon, haze and town.
function Night.milkyWay(climate, x, z)
    local haze = climate.mood and math.max(0, climate.mood.haze) or 0
    return ease((-climate.sun[2] - 0.20) / 0.25) * (1 - 0.92 * climate.moonlight) * (1 - 0.5 * haze)
        * (1 - ease(climate.weather[3] / 0.5)) * (1 - Night.townlight(x, z))
end

return Night
