local Editor = require("games.linden.editor")
local Settings = require("games.linden.settings")
local Wardrobe = require("games.linden.labor.wardrobe")
local Panels = {}

-- The lab has its own graphics preferences and a session-only character, never a game account.
function Panels.attach(ui)
    local config = {name=ui.me.name, lab=true, hidden=ui.hidden}
    if ui.settings then
        setmetatable(ui.settings, Settings)
    else
        ui.settings = Settings.new(config, ui.fonts)
        ui.settings:apply(ui)
    end
    ui.editor = Editor.new({name=ui.me.name, hidden=true}, ui.fonts)
end

-- K serves the shop, salon or tailor around the figure, Shift+K the closet. Elsewhere it edits the figure freely.
local function dress(ui)
    local editor, sheet = ui.editor, input.down(key.shift)
    if Wardrobe.available(ui, sheet) then
        ui.wardrobe = Wardrobe.open(ui, sheet)
        return
    end
    editor.desired = nil
    editor:prepare(ui.me.state.look)
    editor:select(5)
end

local function leave(ui)
    if ui.wardrobe then
        ui.wardrobe:close()
        ui.wardrobe = nil
    elseif ui.editor.desired then
        ui.me.state.look = ui.editor.desired
    end
end

-- Share the modal slot with the map and inventory so Escape closes just the foreground menu.
function Panels.control(ui, dt)
    local owner = ui.admin or ui
    local settings, editor = ui.settings, ui.editor
    if settings.active then
        settings:control()
        settings:apply(ui)
        if not settings.active then owner.menu = nil end
    elseif editor.active then
        editor:control(dt)
        if ui.wardrobe then ui.wardrobe:sync() end
        if not editor.active then
            leave(ui)
            owner.menu = nil
        end
    elseif owner.menu or not window.focused() then
        return false
    elseif input.pressed(key.f3) or input.pressed(string.byte("O")) then
        settings:open()
        owner.menu = settings
    elseif input.pressed(string.byte("K")) then
        dress(ui)
        owner.menu = editor
    else
        return false
    end
    return true
end

return Panels
