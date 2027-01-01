local Editor = require("games.linden.editor")
local Settings = require("games.linden.settings")
local Counter = require("games.linden.labor.counter")
local Figure = require("games.linden.labor.figure")
local Wardrobe = require("games.linden.labor.wardrobe")
local Panels = {}

-- The lab has its own graphics preferences and a figure of its own, never a game account.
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

-- The closet as a "sheet", or the shop, salon or tailor around the figure. Elsewhere the figure is edited freely.
local function dress(ui, sheet)
    local editor = ui.editor
    if Wardrobe.available(ui, sheet) then
        ui.wardrobe = Wardrobe.open(ui, sheet)
        return
    end
    editor.desired = nil
    editor:prepare(ui.me.state.look)
    editor:select(5)
end

-- Only a confirmed look is kept. Leaving with Escape changes neither the figure nor its file.
local function leave(ui)
    local wardrobe, look = ui.wardrobe, ui.editor.desired
    if wardrobe then
        wardrobe:close()
        ui.wardrobe = nil
        if wardrobe.profile.status == "saved" then Figure.save(ui) end
    elseif look then
        ui.me.state.look = look
        Figure.save(ui)
    end
end

function Panels.settings(ui)
    ui.settings:open()
    local owner = ui.admin or ui
    owner.menu = ui.settings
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
        Panels.settings(ui)
    elseif input.pressed(string.byte("K")) or input.pressed(string.byte("P"))
        or ui.admin and input.pressed(string.byte("E")) and Counter.at(ui) == "editor" then
        dress(ui, input.pressed(string.byte("P")))
        owner.menu = editor
    else
        return false
    end
    return true
end

return Panels
