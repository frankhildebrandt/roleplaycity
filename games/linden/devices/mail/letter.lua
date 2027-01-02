-- One mail with its whole text.
local Address = require("games.linden.social.mail.address")
local Stack = require("games.linden.devices.stack")
local Limits = require("games.linden.social.mail.letter")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Write = require("games.linden.devices.mail.write")
local Letter = {}

-- Returns the height that the buttons leave for the text.
local function buttons(ui, mail, c, x, w)
    local y, half = ui.h - 82, (w - 10) / 2
    local left, width = mail.out and x or x + half + 10, mail.out and w or half
    if c.page.sure then ui:button("@delete", "Wirklich löschen", left, y, width, 38, ui.theme.danger)
    else Widgets.quiet(ui, "@ask", "Mail löschen", left, y, width, 38) end
    if mail.out then return y - 12 end
    Widgets.quiet(ui, "@block", mail.blocked and "Freigeben" or "Blockieren", x, y, half, 38)
    ui:button("@reply", Write.begun(c, c.page.id) and "Antwort fortsetzen" or "Antworten", x, y - 48, w, 40)
    return y - 60
end

function Letter.draw(ui, top, c)
    local x, w = Widgets.column(ui)
    local mail = Stack.fetch(c, "open " .. c.page.id)
    if not mail then return Widgets.empty(ui, "Einen Moment", "Die Mail wird geladen.", 220) end
    if mail.gone then return Widgets.empty(ui, "Nicht mehr da", "Diese Mail ist gelöscht.", 220) end
    local y = top + 14
    for _, line in ipairs(Text.wrap(mail.subject, ui.fonts.bold, 21, w - 8)) do
        ui:text(line, x + 4, y, 21, ui.theme.ink, w, nil, "bold")
        y = y + 26
    end
    ui:text((mail.out and "An " or "Von ") .. mail.address .. Address.domain, x + 4, y + 2, 16, ui.theme.ink, w - 8)
    ui:text(Widgets.age(mail.at), x + 4, y + 23, 14, ui.theme.soft, w - 8)
    overlay.rect(x, y + 38, w, 1, 0, ui.theme.stroke)
    local bottom = buttons(ui, mail, c, x, w)
    if mail.width ~= w then mail.width, mail.lines = w, Text.wrap(mail.body, ui.fonts.body, 17, w - 12) end
    Widgets.list(ui, c.hud, mail.lines, y + 50, bottom, 23, function(line, left, place)
        ui:text(line, left + 4, place + 11, 17, ui.theme.ink, w - 8)
    end)
end

function Letter.press(verb, _, c)
    local page, mail = c.page, c.page.kept and c.page.kept["open " .. c.page.id]
    if not mail or mail.gone then return end
    if verb == "ask" then page.sure = true
    elseif verb == "delete" then
        c.hud:send("mail delete " .. page.id)
        Stack.back(c)
    elseif verb == "block" then c.hud:send(("mail block %d %s"):format(mail.blocked and 0 or 1, mail.address))
    elseif verb == "reply" then
        local subject = mail.subject:match("^Re: ") and mail.subject or Text.short("Re: " .. mail.subject, Limits.subject - 1)
        Write.open(c, page.id, mail.address .. Address.domain, subject)
    end
end

return Letter
