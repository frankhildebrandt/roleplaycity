-- The whole text of one announcement. It disappears when the game master takes it back or its time is over.
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Announcement = {title = "Durchsage", icon = "speaker"}

function Announcement.back() return "notices" end

function Announcement.draw(ui, view, hud)
    local entry = view.inbox.announcements[hud.number]
    if not entry then return Widgets.empty(ui, "Nicht mehr aktuell", "Diese Durchsage ist beendet.", 170) end
    local x, w = Widgets.column(ui)
    ui:text(entry.sender, x + 2, 109, 21, ui.theme.ink, w - 4, nil, "bold")
    ui:text(Widgets.age(entry.at), x + 2, 133, 15, ui.theme.soft, w - 4)
    Widgets.list(ui, hud, Text.wrap(entry.text, ui.fonts.body, 18, w - 4), 152, ui.h - 40, 25, function(line, left, y, width)
        ui:text(line, left + 2, y + 12, 18, ui.theme.ink, width - 4)
    end)
end

return Announcement
