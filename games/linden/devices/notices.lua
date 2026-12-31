-- The last events of this session. A tap leads to the app behind them.
local Widgets = require("games.linden.devices.widgets")
local Text = require("games.linden.social.text")
local Notices = {title = "Mitteilungen"}

function Notices.open(view) view.inbox.fresh = 0 end

function Notices.draw(ui, view, hud)
    local list = view.inbox.notices
    if #list == 0 then return Widgets.empty(ui, "Nichts Neues", "Ereignisse sammeln sich hier.", 170) end
    local x, w = Widgets.column(ui)
    Widgets.quiet(ui, "@clear", "Alle entfernen", x, 97, w, 38)
    Widgets.list(ui, hud, list, 145, ui.h - 40, 58, function(notice, left, y, width)
        Widgets.row(ui, "@open " .. notice.id, left, y, width, 58)
        ui:text(notice.title, left + 8, y + 19, 17, ui.theme.ink, width - 70, nil, "bold")
        ui:text(notice.time, left + width - 8, y + 19, 14, ui.theme.soft, 50, "right")
        ui:text(Text.short(notice.detail, ui.phone and 38 or 70), left + 8, y + 40, 15, ui.theme.soft, width - 16)
    end)
end

function Notices.press(action, view, hud)
    if action == "clear" then view.inbox.notices = {} return end
    local id = tonumber(action:match("^open (%d+)$"))
    for _, notice in ipairs(view.inbox.notices) do
        if notice.id == id then return hud:show(notice.app or "home", view, notice.number) end
    end
end

return Notices
