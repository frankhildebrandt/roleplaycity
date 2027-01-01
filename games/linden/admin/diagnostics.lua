local Activity = require("games.linden.admin.activity")
local Connection = require("games.linden.admin.connection")
local Protocol = require("engine.protocol")
local Levels = require("games.linden.levels")
local Lanes = require("games.linden.island.lanes")
local Wind = require("games.linden.environment.wind")
local ground = require("games.linden.sound.ground")
local aim = require("games.linden.admin.aim")
local Diagnostics = {}
local compass = {"N", "NO", "O", "SO", "S", "SW", "W", "NW"}
local materials = {
    asphalt = "Asphalt", paving = "Pflaster/Beton", tile = "Fliesen", wood = "Holz", metal = "Metall",
    grass = "Gras", sand = "Sand", gravel = "Kies", snow = "Schnee", wet = "Wasser",
}

-- Name what the footsteps hear at this place. An adult of average height decides about a roof, also in a vehicle.
local function material(world, p, floor)
    local snow = world.environment and world.environment.snow or 0
    return materials[ground(world, p.x, p.z, p.y, floor, Wind.open(world, p.x, p.z, 1.8), {snow = snow, moisture = 0})]
end

local function duration(seconds)
    return ("%02d:%02d:%02d"):format(math.floor(seconds/3600), math.floor(seconds/60)%60, seconds%60)
end

local function xyz(p)
    return ("%.2f   %.2f   %.2f"):format(p.x, p.y, p.z)
end

function Diagnostics.read(view)
    local me, world, camera = view.me, view.world, view.camera
    local x, z = me.x, me.z
    local cell = world.grid:at(x, z)
    local floor = Levels.view(world, me.state.floor):height(x, z)
    local terrain = world:height(x, z)
    local position = {x = x, y = floor + (me.state.lift or 0), z = z}
    local gap, lane = Lanes.nearest(x, z)
    local street = gap <= 8 and lane.road.name
    local target, distance = aim(world, camera, me.state.car)
    local yaw = math.deg(camera.yaw) % 360
    local heading = compass[math.floor(yaw/45 + 0.5)%8+1]
    local env = world.environment
    local date = env and os.date(env.stamp > 86400 and "!%d.%m.%Y  %H:%M:%S" or "!%H:%M:%S", math.floor(env.stamp))
    local site = view.location or cell.name or "Lindenholm"
    if street and street ~= site then site = site .. " · " .. street end
    local rows = {
        {"Ort", site},
        {"Karte", ("Zelle #%d · %d / %d · Ebene %d"):format(cell.id, cell.i, cell.j, me.state.floor)},
        {"Figur XYZ", xyz(position)},
        {"Kamera XYZ", xyz(camera.eye)},
        {"Blick", ("%s  %.1f° · Neigung %+.1f°"):format(heading, yaw, -math.deg(camera.pitch))},
        {"Boden", ("%s · Y %.2f m"):format(material(world, position, me.state.floor or 0), terrain)},
        {"Höhe", ("%.2f m über Grund"):format(position.y-terrain)},
        {"Ziel", target .. (distance and (" · %.2f m"):format(distance) or "")},
        {"Spielzeit", date or "Warte auf Weltzeit"},
        {"Welt", (env and duration(env.seconds) or "–") .. " · Lokal " .. os.date("%H:%M:%S")},
        {"Version", view.inbox.admin.version .. " · Protokoll " .. Protocol.version},
    }
    for _, row in ipairs(Connection(view)) do rows[#rows+1] = row end
    return rows
end

-- Capture the exact camera that was visible at the click, not a later pose after the reply.
function Diagnostics.copy(view)
    local lines = {"Lindenholm"}
    for _, row in ipairs(Diagnostics.read(view)) do lines[#lines+1] = row[1] .. "  " .. row[2] end
    for _, row in ipairs(Activity.new():rows(view, clock.now())) do lines[#lines+1] = row[1] .. "  " .. row[2] end
    local camera = view.camera
    lines[#lines+1] = "Kameraziel XYZ  " .. xyz(camera.target)
    lines[#lines+1] = ("Kamera yaw %.6f  pitch %.6f  zoom %.2f  Figur yaw %.6f"):format(
        camera.yaw, camera.pitch, camera.zoom, view.me.yaw)
    return table.concat(lines, "\n")
end

return Diagnostics
