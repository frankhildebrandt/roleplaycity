-- The first page for everybody who has not accepted the rules yet. Nothing in the game reacts before that.
local Panel = require("games.linden.ui.panel")
local Text = require("games.linden.social.text")
local Terms = {}
Terms.__index = Terms

local points = {
    {"Du spielst eine Rolle", "Im Spiel spricht und schreibt nur deine Figur. Angaben über echte Menschen gehören nicht hinein."},
    {"Andere streamen", "Jeder darf jederzeit streamen und aufnehmen. Deine Figur und deine Stimme können dabei öffentlich werden."},
    {"Geschriebenes bleibt", "Nachrichten und E-Mails speichert der Server. Was du löschst, behält die andere Seite."},
    {"Alle Regeln", "roleplaycity.hildebrandt.io/terms"},
}

function Terms.new(editor)
    return setmetatable({editor = editor}, Terms)
end

function Terms:layout()
    return Panel.layout(1, 4)
end

function Terms:back()
    self.editor.leave = true
end

function Terms:control()
    if input.pressed(key.escape) then return self:back() end
    if input.pressed(key.enter) then return self.editor:agree() end
    if not input.clicked(0) then return end
    local l, x, y = self:layout(), input.position()
    if Panel.hit(l.back, x, y) then return self:back() end
    if Panel.hit(l.next, x, y) then return self.editor:agree() end
end

function Terms:draw(l)
    local fonts, size = self.editor.fonts, l.small and 13 or 17
    Panel.draw(l, fonts, "Bevor es losgeht", "Lindenholm", {"Regeln und Streams"}, 1)
    local y = l.rows[1].y + size
    for _, point in ipairs(points) do
        Panel.label(fonts.bold, point[1], l.x, y, size + 1, 0xfff9ee, l.size)
        y = y + size * 1.5
        for _, line in ipairs(Text.wrap(point[2], fonts.body, size, l.size)) do
            Panel.label(fonts.body, line, l.x, y, size, 0xd1dcde, l.size)
            y = y + size * 1.4
        end
        y = y + size * 0.8
    end
    Panel.button(fonts.bold, l.back, "Beenden", false, l.small)
    Panel.button(fonts.bold, l.next, "Ich bin einverstanden", true, l.small)
end

return Terms
