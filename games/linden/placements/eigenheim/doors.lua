local Sliding = require("games.linden.placements.schiebetueren")
local Doors = {}

Doors.entrances = {
    eigenheim_deichhaus = {
        z = -.15, w = 1.60, h = 2.36, model = "eigenheim_haustuer", swing = -1, single = true,
        rear = {x = 3.04, z = -10.25, yaw = 180, w = 1.98, h = 2.36, style = "oak", swing = 1},
    },
    eigenheim_kuestenvilla = {
        z = -.15, w = 2.24, h = 2.68, model = "eigenheim_portal", swing = -1,
        rear = {x = 2.5, z = -11.65, yaw = 180, w = 2.84, h = 2.76, style = "steel", swing = 1},
    },
}

-- The entrance controller finds the open leaves at the hinges before its first update.
function Doors.place(site, id, base)
    local gate = Doors.entrances["eigenheim_" .. id]
    local depth = gate.single and gate.w or gate.w/2
    for side = -1, gate.single and -1 or 1, 2 do
        site:place(gate.model, {x = side*gate.w/2, z = gate.z-depth/2, yaw = 90, lift = base+.026})
    end
    local function panel(x, z, yaw)
        local model = id == "deichhaus" and "eigenheim_kassette" or "eigenheim_furniertuer"
        Sliding.place(site, model, {x = x, z = z, yaw = yaw, lift = base+.012}, 1.26)
    end
    if id == "deichhaus" then
        panel(-1.98, -1.88, 90)
        panel(-1.98, -5.62, 90)
        panel(.22, -6.4, 180)
    else
        panel(-7.48, -4.64, 180)
        panel(-3.55, -4.64, 180)
        panel(-5.81, -8.13, 90)
        panel(-3.23, -10.74, 180)
        panel(-6.91, -12.15, 90)
    end
end

return Doors
