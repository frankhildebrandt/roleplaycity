local Terrain = require("games.linden.island.terrain")

-- Only models parallel to the shoreline use this frame. Keep the support on the same sand plane.
local function sand(plan, name, x, z)
    local place = plan:group(name, x, z)
    return function(id, dx, dz)
        local p = place(id, dx, dz)
        p.roll = math.atan(Terrain.height(p.x+0.5,p.z) - Terrain.height(p.x-0.5,p.z))
    end
end

-- The two cushions have independent heights, even under the same umbrella.
local function chair(plan, name, x, z)
    return plan:group(name, x, z, 90, Terrain.height(x,z)+0.5205)
end

return function(plan)
    local castle = sand(plan, "Oststrand · die Flut kommt", 3275, -2094)
    castle("spur_sandburg", 1.447, 2.089)
    castle("spur_sandeimer", 0.825, 2.038)
    castle("spur_sandfoermchen", 1.91, 2.369)
    castle("spur_muschelfund", 1.131, 2.623)
    local family = chair(plan, "Oststrand · im Schatten", 3276.4, -2092.9)
    family("spur_strandtasche", -0.294, -0.055, 9)
    family("spur_sonnenmilch", 0.065, 0.162, -14)
    family("spur_strandkorbdecke", 0.317, -0.099, -8)
    local towel = sand(plan, "Oststrand · noch eine Runde", 3282, -2106)
    towel("spur_badetuch", 2.674, -1.083)
    towel("spur_schwimmring", 3.529, -1.254)
    towel("spur_treibholz", 5.184, -3.787)
    local swim = chair(plan, "Oststrand · Tauchpause", 3283.4, -2107.1)
    swim("spur_schnorchel", -0.233, -0.026, -17)
    swim("spur_badelatschen", 0.333, 0.231, 15)
    local kite = sand(plan, "Oststrand · auf Wind warten", 3281, -2084)
    kite("spur_flugdrache", 1.498, -2.849)
    kite("spur_drachenrolle", 0.807, -2.503)
    local music = chair(plan, "Oststrand · Kopfhörer vergessen", 3278.4, -2066.9)
    music("spur_kopfhoerer", 0.381, 0.181, 14)
    music("spur_zeitung", -0.149, 0.131, 7)
    local poster = plan:wall("Dünenweg · Sommerschluss", 3238, -2124)
    poster("spur_sonnenangebot", 5.089, 0, 0, 1.224)
    poster("spur_wellensticker", 4.888, 0, 0, 0.871)
end
