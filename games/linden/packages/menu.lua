local Levels = require("games.linden.levels")
local Menu = {}

function Menu.isOpen(spec, stamp)
    local minute = math.floor(stamp / 60) % 1440
    local first, last = spec.opens, spec.closes
    if first < last then return minute >= first and minute < last end
    return minute >= first or minute < last
end

function Menu.near(view)
    local me, world = view.me, view.world
    local s, best, distance = me.state, nil, math.huge
    if s.car or s.depth or s.lift or s.ragdoll or s.bed or s.sitting or s.carry then return end
    for _, spec in ipairs(view.packages.active.interactions) do
        local a = spec.anchor
        local d = (me.x-a.x)^2 + (me.z-a.z)^2
        if d < distance and d <= spec.radius^2 then
            local y = Levels.view(world, s.floor):height(me.x, me.z)
            if math.abs(world:height(a.x, a.z) + a.lift - y) < 1.65 then
                best, distance = spec, d
            end
        end
    end
    return best
end

function Menu.open(hud, view)
    if not view.packages then return end
    local active = view.packages.active
    if next(active.commands) and input.pressed(key.enter) then
        hud.command, hud.device = "", "phone"
        hud:show("commands", view)
        return true
    end
    if #active.interactions > 0 and input.pressed(string.byte("E")) then
        local spec = Menu.near(view)
        if spec and not require("games.linden").interaction(view.world, view.me, view.players) then
            hud.device = "phone"
            hud:show("package", view, spec.id)
            return true
        end
    end
end

function Menu.press(hud, view, keyName)
    local id = keyName:match("^package ([a-z0-9_]+)$")
    if id then
        local spec = view.packages.active.byID[id]
        if spec and spec.title then hud:show("package", view, id) end
        return true
    elseif keyName == "packagePin" then
        local spec = view.packages.active.byID[hud.number]
        if spec then hud:show("map", view, nil, {x=spec.anchor.x, z=spec.anchor.z, name=spec.title}) end
        return true
    end
end

function Menu.draw(ui, view, hud)
    local spec = view.packages.active.byID[hud.number]
    if not spec or not spec.title then return end
    local open = Menu.isOpen(spec, view.stamp or 0)
    local dist = math.sqrt((view.me.x-spec.anchor.x)^2 + (view.me.z-spec.anchor.z)^2)
    local width, pad = ui.w - 44, 22
    ui:text(spec.title, pad, 120, 27, ui.theme.ink, width, nil, "bold")
    local state = open and "Geöffnet" or "Geschlossen"
    ui:text(state .. "   ·   " .. spec.hours, pad, 153, 16, open and ui.theme.accent or ui.theme.warn, width)
    local step = math.min(47, (ui.h-258) / #spec.items)
    for i, item in ipairs(spec.items) do
        local y = 176 + (i-0.5)*step
        local special = open and i == spec.special
        if special then overlay.rect(14, y-step/2+1, ui.w-28, step-2, 6, ui.theme.panel) end
        local font = special and "bold" or "body"
        ui:text(item.name, pad, y, 17, special and ui.theme.accent or ui.theme.ink, width*0.68, nil, font)
        ui:text(item.value, pad+width, y, 17, ui.theme.soft, width*0.28, "right", font)
    end
    if hud.preview then return end
    ui:button("packagePin", ("Auf der Karte   ·   %.0f m"):format(dist), 18, ui.h-70, ui.w-36, 40)
end

function Menu.commands(ui, view, hud)
    local width = ui.w - 36
    overlay.rect(18, 102, width, 42, 7, ui.theme.field)
    ui:text("/" .. hud.command .. "_", 30, 123, 19, ui.theme.ink, width-24, nil, "bold")
    local i = 0
    for _, spec in ipairs(view.packages.active.list) do
        if spec.command and spec.command:sub(1, #hud.command) == hud.command then
            ui:button("package " .. spec.id, "/" .. spec.command .. "    ·    " .. spec.title,
                18, 156 + i*40, width, 34, ui.theme.field, ui.theme.ink)
            i = i+1
        end
    end
    if i == 0 then ui:text("Kein Treffer", 18, 180, 17, ui.theme.soft) end
end

function Menu.type(hud, view)
    if input.pressed(key.backspace) or input.repeated(key.backspace) then hud.command = hud.command:sub(1,-2) end
    while true do
        local c = input.codepoint()
        if c == 0 then break end
        if c < 128 and #hud.command < 24 and not input.command() then
            hud.command = hud.command .. (string.char(c):lower():match("[a-z_0-9]") or "")
        end
    end
    if input.pressed(key.enter) then
        local spec = view.packages.active.commands[hud.command]
        if spec then hud:show("package", view, spec.id) end
        return true
    end
end

return Menu
