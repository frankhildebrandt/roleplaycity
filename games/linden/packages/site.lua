local aim = require("games.linden.admin.aim")
local Levels = require("games.linden.levels")
local Site = {}

function Site.anchor(world, me, camera, where)
    local x, z, y = me.x, me.z
    if where == "aim" then
        local _, d = aim(world, camera, me.state.car)
        if not d then return nil, "Kein Ziel im Blick" end
        local e, a = camera.eye, camera.target
        local dx, dy, dz = a.x-e.x, a.y-e.y, a.z-e.z
        local t = d / math.sqrt(dx*dx + dy*dy + dz*dz)
        x, y, z = e.x + dx*t, e.y + dy*t, e.z + dz*t
    elseif where == "ahead" then
        x, z = x + math.sin(camera.yaw)*1.8, z - math.cos(camera.yaw)*1.8
    elseif where ~= "feet" then
        return nil, "Unbekanntes Ziel"
    end
    local level = Levels.view(world, me.state.floor or 0)
    local lift = (y or level:height(x, z)) - world:height(x, z)
    return ("%.3f %.3f %.2f %.3f"):format(x, z, -math.deg(camera.yaw)%360, lift)
end

function Site.status(packs, world, me, camera)
    local lines = {
        ("Revision %d · %s"):format(packs.live.revision, packs.connected and "Server" or "Lokal"),
        "Standort x z yaw lift   " .. Site.anchor(world, me, camera, "feet"),
        "Vor dir   " .. Site.anchor(world, me, camera, "ahead"),
    }
    if camera.eye and camera.target then
        local name, d = aim(world, camera, me.state.car)
        lines[#lines+1] = "Im Blick   " .. name .. (d and (" (%.2f m)"):format(d) or "")
    end
    if world.environment then
        lines[#lines+1] = "Spielzeit   " .. os.date("!%H:%M", math.floor(world.environment.stamp))
    end
    for _, s in ipairs(packs.active.list) do
        lines[#lines+1] = ("%s v%d · %.2f / %.2f · %d Objekte · %s"):format(
            s.id, s.version, s.anchor.x, s.anchor.z, #s.objects, s.title or "Deko")
    end
    local p = packs.preview
    if p then
        lines[#lines+1] = ("Lokale Vorschau %s · %s · %s"):format(
            p.id, p.target and "Laden" or "Entfernen", p.displayed and "angezeigt" or "ausstehend")
    end
    return table.concat(lines, "\n")
end

return Site
