local Panel = require("games.linden.ui.panel")
local Registration = require("games.linden.character.registration")
local Text = require("games.linden.social.text")
local Register = {}
Register.__index = Register

function Register.new(editor, confirm)
    local self = setmetatable({editor = editor, confirm = confirm, focus = 1, name = "", age = ""}, Register)
    return self
end

function Register:layout()
    return Panel.layout(1, 4)
end

function Register:next()
    if self.confirm then return self.editor:beginCreation(true) end
    self.name = Text.trim(self.name)
    local age = tonumber(self.age)
    if not Registration.valid(self.name, age) then
        self.focus = Registration.valid(self.name, 25) and 2 or 1
        self.error = self.focus == 1 and "Bitte einen gültigen RP-Namen eingeben." or "Das Alter muss zwischen 18 und 99 liegen."
        return
    end
    local editor = self.editor
    editor.registration, editor.form, editor.drag = self, nil, nil
    editor.draft.age = age < 32 and 1 or age < 55 and 2 or 3
    editor:select(1)
end

-- Hear why the server keeps the figure. If that does not pass by itself, the way leads out of the game again.
function Register:sync(session)
    local cast = session.inbox and session.inbox.cast
    if cast and self.answer and cast.answer ~= self.answer then
        self.stuck = cast.note ~= "wait"
        self.error = self.stuck and "Der Wechsel geht gerade nicht." or "Warte kurz und versuche es erneut."
    end
    self.answer = cast and cast.answer
end

-- Whether the account has another figure to go on with.
function Register:others()
    if self.stuck then return false end
    for _, figure in ipairs(self.editor.cast and self.editor.cast.figures or {}) do
        if not figure.here then return true end
    end
    return false
end

function Register:back()
    if self.confirm then
        self.editor.form = nil
    elseif self.editor.mode == "reset" then
        self.editor:finish()
    elseif self:others() then
        self.editor:turnBack()
    else
        self.editor.leave = true
    end
end

function Register:type()
    local name = self.focus == 1
    local value = name and self.name or self.age
    if input.pressed(key.backspace) or input.repeated(key.backspace) then
        self.error, value = nil, Text.erase(value)
    end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() then
            self.error = nil
            if name and Text.length(value) < Registration.limit then
                value = Text.append(value, code)
            elseif not name and code >= 48 and code <= 57 and #value < 2 then
                value = value .. string.char(code)
            end
        end
    end
    if name then self.name = value else self.age = value end
end

function Register:control()
    if input.pressed(key.escape) then return self:back() end
    if not self.confirm then
        self:type()
        if input.pressed(key.tab) or input.pressed(key.up) or input.pressed(key.down) then self.focus = 3-self.focus end
    end
    if input.pressed(key.enter) then
        if not self.confirm and self.focus == 1 and self.age == "" then self.focus = 2 return end
        return self:next()
    end
    if not input.clicked(0) then return end
    local l, x, y = self:layout(), input.position()
    if Panel.hit(l.back, x, y) then return self:back() end
    if Panel.hit(l.next, x, y) then return self:next() end
    for i = 1, 2 do if Panel.hit(l.rows[i], x, y) then self.focus = i end end
end

local function info(l, fonts, y, lines)
    local size = l.small and 14 or 17
    for i, line in ipairs(lines) do
        Panel.label(fonts.body, line, l.x, y + (i-1)*(size+8), size, 0xd1dcde, l.size)
    end
end

function Register:draw(l)
    local fonts, reset = self.editor.fonts, self.editor.mode == "reset" or self.confirm
    local size = l.small and 14 or 17
    local title = reset and "Neuanfang" or "Willkommen"
    local step = self.confirm and "Einmalige Freigabe" or "1   Identität       /       2   Aussehen"
    Panel.draw(l, fonts, title, "Lindenholm", {step}, 1)
    if self.confirm then
        info(l, fonts, l.rows[1].cy, {
            "Du kannst deine Figur einmalig ersetzen.",
            "Name, Kleidung, Taschen, Schlüssel,",
            "Kontakte und Standort gehen verloren.",
            "Geld und Gehaltszeit bleiben erhalten.",
            "Bis zum Speichern kannst du abbrechen.",
        })
    else
        for i, field in ipairs({"RP-Name", "Alter in Jahren"}) do
            local r, selected = l.rows[i], self.focus == i
            Panel.row(r, selected)
            Panel.label(fonts.bold, field, r.x+14, r.cy, size, 0xb5c9cc, r.w*0.36)
            local value = i == 1 and self.name or self.age
            if selected and clock.now() % 1 < 0.62 then value = value .. "|" end
            Panel.label(fonts.bold, value, r.x+r.w-14, r.cy, size+1, 0xfff9ee, r.w*0.57, "right")
        end
        info(l, fonts, l.rows[3].cy, {"Wähle einen Rollenspielnamen und ein Alter",
            "von 18 bis 99 Jahren für deine Figur."})
    end
    local note = self.error or (self.confirm and "Deine alte Figur bleibt bis zum Speichern erhalten." or "Tab   Eingabefeld wechseln")
    Panel.label(fonts.body, note, l.x, l.note, size-1, self.error and 0xffb49b or 0xb5c9cc, l.size)
    Panel.button(fonts.bold, l.back, reset and "Abbrechen" or self:others() and "Andere Figur" or "Beenden", false, l.small)
    Panel.button(fonts.bold, l.next, self.confirm and "Neu erstellen" or "Zum Aussehen", true, l.small)
end

return Register
