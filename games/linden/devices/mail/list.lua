-- Inbox and sent mail, the newest first.
local Address = require("games.linden.social.mail.address")
local People = require("games.linden.devices.people")
local Stack = require("games.linden.devices.stack")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Write = require("games.linden.devices.mail.write")
local List = {}

local function row(ui, mail, x, y, w)
    Widgets.row(ui, "@open " .. mail.id, x, y, w, 62)
    People.face(ui, {name = mail.address, number = tostring(#mail.address * 7 + mail.address:byte())}, x + 24, y + 30, 18)
    local age = Widgets.age(mail.at)
    local wide = ui.fonts.body:width(age, 14, 0)
    ui:text(mail.address, x + 52, y + 19, 17, ui.theme.ink, w - wide - 74, nil, mail.unread and "bold" or nil)
    ui:text(age, x + w - 8, y + 19, 14, ui.theme.soft, wide + 4, "right")
    local font, subject = mail.unread and ui.fonts.bold or ui.fonts.body, mail.subject
    if font:width(subject, 16, 0) > w - 78 then subject = Text.trim(Text.wrap(subject, font, 16, w - 92)[1]) .. "..." end
    ui:text(subject, x + 52, y + 42, 16, mail.unread and ui.theme.ink or ui.theme.soft, w - 78, nil, mail.unread and "bold" or nil)
    if mail.unread then overlay.circle(x + w - 13, y + 42, 4.5, ui.theme.accent) end
end

function List.draw(ui, top, c)
    local x, w = Widgets.column(ui)
    local folder, answer = c.page.folder, Stack.fetch(c, "list " .. c.page.folder)
    ui:button("@new", Write.begun(c, "new") and "Entwurf fortsetzen" or "Neue Mail", x, top, w, 42)
    if not answer then return Widgets.empty(ui, "Einen Moment", "Deine Mails werden geladen.", top + 110) end
    if #answer == 0 then
        return Widgets.empty(ui, folder == "in" and "Keine Post" or "Noch nichts gesendet",
            folder == "in" and "Gib deine Adresse weiter: " .. c.store.address .. Address.domain or "Hier liegen deine eigenen Mails.", top + 110)
    end
    Widgets.list(ui, c.hud, answer, top + 50, ui.h - 40, 62, function(mail, left, y, width) row(ui, mail, left, y, width) end)
end

function List.press(verb, value, c)
    if verb == "new" then Write.open(c, "new")
    elseif verb == "open" then Stack.go(c, {name = "letter", id = tonumber(value)}) end
end

return List
