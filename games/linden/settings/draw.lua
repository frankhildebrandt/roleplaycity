local Panel = require("games.linden.ui.panel")
local Presets = require("games.linden.settings.presets")
local Options = require("games.linden.settings.options")
local label = Panel.label
local paper, mint, soft = 0xfff9ee, 0x91e2c6, 0xaac0c2

-- These options work without the picture filters.
local independent = {transition = true, textures = true, shadow = true}

local function arrow(x, y, dir)
    overlay.line(x, y-5, x+dir*4, y, 2, mint)
    overlay.line(x, y+5, x+dir*4, y, 2, mint)
end

return function(self, effects)
    local l, fonts = self:layout(), self.fonts
    local small, page = l.small, self.page
    local size = small and 14 or 17
    local fps = ("%d FPS"):format(window.fps())
    Panel.draw(l, fonts, "Einstellungen", fps, Options.tabs, page)
    local rows = Options.pages[page]
    if l.sections then
        Panel.button(fonts.bold, l.sections[1], "Erster Teil", l.offset == 0, true)
        Panel.button(fonts.bold, l.sections[2], "Zweiter Teil", l.offset > 0, true)
    end
    for slot, r in ipairs(l.rows) do
        local i = slot + l.offset
        Panel.row(r, i == self.row)
        local field, title, choices, _, hint = unpack(rows[i])
        local y = r.cy - (l.compact and 0 or 10)
        label(fonts.bold, title, r.x+13, y, size, paper, r.w*0.52-20)
        if not l.compact then label(fonts.body, hint, r.x+13, r.cy+14, 14, soft, r.w-26) end
        local cx = r.x + r.w*0.75
        local blocked = Options.blocked(field)
        if not blocked then
            arrow(r.cx+13, y, -1)
            arrow(r.x+r.w-14, y, 1)
        end
        local value = field == "profile" and Presets.index(self.draft) or self.draft[field]
        local text = choices[value]
        if field == "textures" and value == 1 then
            text = ("Auto · %d px"):format(Options.textureSize(self.draft))
        end
        label(fonts.bold, blocked or text, cx, y, size, blocked and soft or mint, r.w*0.5-42, "center")
    end
    if Options.tabs[page] == "Sprache" then
        local y = l.rows[2].cy + l.rows[2].h/2 + 23
        label(fonts.bold, "Mikrofon beim Spielen", l.x, y, size, mint, l.size)
        local lines = {"Nur im Spiel und im laufenden Anruf.", "Beim Tippen, in Menüs und bei Fokusverlust",
                       "bleibt das Mikrofon aus. B schaltet es stumm."}
        for i, text in ipairs(lines) do
            label(fonts.body, text, l.x, y + i * (small and 20 or 26), size, soft, l.size)
        end
    end
    local note = l.compact and rows[self.row][5] or "Q / E   Seite wechseln      ·      Pfeile   Einstellen"
    local field = rows[self.row][1]
    if not effects and page >= 2 and page <= 4 and not independent[field] then
        note = "Bildfilter auf diesem Gerät nicht verfügbar"
    end
    if self.failure then note = "Speichern fehlgeschlagen" end
    label(fonts.body, note, l.x, l.note, small and 13 or 15, self.failure and 0xffb49b or soft, l.size)
    Panel.button(fonts.bold, l.back, "Abbrechen", false, small)
    Panel.button(fonts.bold, l.next, "Übernehmen", true, small)
end
