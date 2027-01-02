local Ferry = {
    {x = 432, z = 3650, sea = 1, target = "klint", name = "Klint", radius = 82},
    {x = 408, z = 11522, sea = -1, target = "sued", name = "Südhafen", radius = 18, dolphins = true},
}

-- Only the dry side of the gate admits passengers. The server selects the opposite landing.
local function approach(player)
    local state = player.state
    if not state or state.car or state.bed or state.sitting or state.depth or state.carry or state.lift
        or state.ragdoll or state.climb or state.activity == 4 or (state.floor or 0) ~= 0
        or player.flight and not player.hidden then return end
    for _, port in ipairs(Ferry) do
        local dx, dz = port.x - player.x, port.z - player.z
        if dz * port.sea >= 0 and math.abs(dx) <= 16 and dx*dx + dz*dz <= port.radius^2 then
            return port, dx, dz
        end
    end
end

local function boarding(dx, dz)
    return math.abs(dx) <= 2 and math.abs(dz) <= 3
end

function Ferry.destination(player)
    local port, dx, dz = approach(player)
    if port and boarding(dx, dz) then return port.target end
end

function Ferry.prompt(view, fonts)
    if not view.me then return end
    local port, dx, dz = approach(view.me)
    if not port then return end
    local title = "Fähre nach " .. port.name
    local hint = "E  ·  " .. title
    if not boarding(dx, dz) then
        local angle = (math.atan2(dx, -dz) - view.yaw + math.pi) % (2 * math.pi) - math.pi
        local direction = math.abs(angle) < 0.18 and "geradeaus" or math.abs(angle) > 2.45 and "hinter dir"
            or angle < 0 and "links" or "rechts"
        hint = ("%s  ·  %d m %s"):format(title, math.ceil(math.sqrt(dx*dx + dz*dz)), direction)
    end
    local w, h = window.size()
    local width = math.min(w-24, fonts.bold:width(hint, 15, 0) + 36)
    overlay.rect((w-width)/2, h-68, width, 38, 12, 0xe0122931)
    require("games.linden.ui.panel").label(fonts.bold, hint, w/2, h-49, 15, 0x91e2c6, width-16, "center")
end

return Ferry
