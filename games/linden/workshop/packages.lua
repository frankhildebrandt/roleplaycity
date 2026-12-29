local Bridge = require("games.linden.packages.bridge")
local Frame = require("games.linden.devices.frame")
local Menu = require("games.linden.packages.menu")
local Packages = {}

function Packages.control(editor)
    local p = editor.packages
    if input.pressed(string.byte("M")) then
        if p.bridge then Bridge.disable(p) else Bridge.enable(p) end
        editor:notice(p.note)
        return true
    end
    if p.bridge and not p.preview and input.pressed(string.byte("L")) then
        Bridge.toggleLab(p)
        editor:notice(p.note)
        return true
    end
    if input.pressed(string.byte("X")) and (p.preview or p.labor) then
        p:reset()
        editor:notice("Vorschau beendet")
        return true
    end
    if input.pressed(key.enter) and p.preview then
        editor.showMenu = not editor.showMenu
        return true
    end
    if editor.showMenu and (input.pressed(key.escape) or input.clicked(0)) then
        editor.showMenu = nil
        return true
    end
    return editor.showMenu and not input.pressed(key.f5)
end

-- Keep workshop-only controls and the local sample clock out of the multiplayer HUD.
function Packages.draw(editor, marker)
    local p = editor.packages
    if p.labor then return require("games.linden.labor.badge")(p.labor, editor.fonts, marker) end
    local spec = p.preview and p.preview.target
    if not spec then editor.showMenu = nil return end
    local a = spec.anchor
    if not editor.map.active and not editor.help and (marker.x-a.x)^2 + (marker.z-a.z)^2 < 32^2 then
        p.preview.displayed = true
    end
    if not spec.title then editor.showMenu = nil return end
    if not editor.showMenu then return end
    local ui = Frame.new(editor.fonts, "phone")
    local stamp = 12 * 3600 + editor.time
    p:tick(stamp)
    ui.time = os.date("!%H:%M", math.floor(stamp))
    ui:begin()
    ui:text("Vorschau", 22, 61, 22, 0x112f39, 177, nil, "bold")
    ui:text("Esc", ui.w-22, 61, 17, 0x116c61, 84, "right")
    Menu.draw(ui, {me=marker, packages=p, stamp=stamp}, {number=spec.id, preview=true})
    ui:finish(false)
end

return Packages
