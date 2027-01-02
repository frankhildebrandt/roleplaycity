-- The first page without a mailbox: choose the address that stays.
local Address = require("games.linden.social.mail.address")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Claim = {}

local note = "Such dir eine Adresse aus. Andere sehen nur sie, weder deinen Namen noch deine Nummer. Sie lässt sich später nicht ändern und gilt, solange es deine Figur gibt."

function Claim.draw(ui, top, c)
    local x, w = Widgets.column(ui, 420)
    c.page.focus = c.page.focus or Field.new(Address.most, {only = "[%w._-]"})
    ui:text("Dein Postfach", ui.w / 2, top + 24, 25, ui.theme.ink, w, "center", "bold")
    for i, line in ipairs(Text.wrap(note, ui.fonts.body, 16, w - 16)) do
        ui:text(line, x + 8, top + 62 + (i - 1) * 21, 16, ui.theme.soft, w - 8)
    end
    local name = c.page.focus.value:lower()
    local y = Field.draw(ui, c.page.focus, x, top + 180, w, 1, "Dein Wunschname", c.time) + 20
    ui:text((name == "" and "name" or name) .. Address.domain, ui.w / 2, y, 17, name == "" and ui.theme.soft or ui.theme.ink,
        w, "center", "bold")
    ui:text("3 bis 20 Zeichen: a bis z, Ziffern, Punkt und Strich", ui.w / 2, y + 25, 14, ui.theme.soft, w, "center")
    local ready = Address.valid(name)
    ui:button("@claim", "Adresse einrichten", x, y + 46, w, 42, not ready and ui.theme.quiet or nil, not ready and ui.theme.soft or nil)
end

function Claim.submit(c)
    local name = c.page.focus and c.page.focus.value:lower() or ""
    if Address.valid(name) then c.hud:send("mail claim " .. name) end
end

function Claim.press(_, _, c) Claim.submit(c) end

return Claim
