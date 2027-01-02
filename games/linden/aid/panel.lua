-- The findings of an examination and what can be done about them.
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local Reach = require("games.linden.aid.reach")
local Sheet = {}
Sheet.__index = Sheet
local levels = {[0] = "unverletzt", "leicht verletzt", "verletzt", "schwer verletzt"}
local causes = {
    wound = "Bewusstlos durch Verletzungen", overdose = "Überdosis",
    hunger = "Erschöpft, zu wenig gegessen oder getrunken", unknown = "Ursache nicht mehr erkennbar",
    danger = "Überdosis, wird gleich bewusstlos", effect = "Steht unter Drogen, Medikamenten oder Alkohol",
}
local missing = {bandage = "Kein Verband dabei", defi = "Kein Defibrillator dabei"}
local kinds = {{"shot", "Schusswunde", "Schusswunden"}, {"stab", "Stichwunde", "Stichwunden"}, {"blow", "Prellung", "Prellungen"}}

-- Put the findings into words, the most urgent first.
function Sheet.describe(findings)
    if findings.cause == "dead" then return {"Verstorben"} end
    local lines = {(findings.awake and "Bei Bewusstsein" or "Bewusstlos") .. ", " .. levels[findings.level]}
    if findings.bleeding then lines[2] = "Die Wunde blutet" elseif findings.dressed then lines[2] = "Verband angelegt" end
    if findings.cause then lines[#lines+1] = causes[findings.cause] end
    local wounds = {}
    for _, kind in ipairs(kinds) do
        local count = findings[kind[1]]
        if count > 0 then wounds[#wounds+1] = count == 1 and "1 " .. kind[2] or count .. " " .. kind[3] end
    end
    if #wounds > 0 then lines[#lines+1] = table.concat(wounds, ", ") end
    if findings.lasting then lines[#lines+1] = "Muss in der Klinik versorgt werden" end
    return lines
end

local function first(offers)
    for i, offer in ipairs(offers) do if offer.state == "ok" then return i end end
    return 1
end

-- All prescriptions share one row, which opens a list of its own.
local function sort(offers)
    local rows, scripts = {}, {}
    for _, offer in ipairs(offers) do
        if offer.measure.grants then
            if #scripts == 0 then rows[#rows+1] = {measure = {name = "Rezept ausstellen", note = "Auswahl"}, state = "ok", list = scripts} end
            scripts[#scripts+1] = offer
        else
            rows[#rows+1] = offer
        end
    end
    return rows
end

function Sheet.open(hud, findings)
    local rows = sort(findings.offers)
    return setmetatable({hud = hud, findings = findings, lines = Sheet.describe(findings), rows = rows, row = first(rows),
                         buttons = {}}, Sheet)
end

local function choose(self)
    local offer = self.rows[self.row]
    if not offer then return self.hud:dismiss() end
    if offer.state ~= "ok" then return end
    if offer.list then
        self.main, self.rows, self.row = {rows = self.rows, row = self.row}, offer.list, 1
        return
    end
    self.hud:dismiss()
    self.hud.dispatch("app aid do " .. offer.measure.id .. " " .. self.findings.id)
end

function Sheet:control(view)
    local patient = view.players and view.players[self.findings.id]
    if self.main and input.pressed(key.escape) then
        self.rows, self.row, self.main = self.main.rows, self.main.row, nil
        return
    end
    if input.pressed(key.escape) or not patient or not Reach.to(view.world, view.me, patient, Reach.distance + Reach.slack) then
        return self.hud:dismiss()
    end
    if not window.focused() then return end
    local offers = self.rows
    local delta = input.pressed(key.up) and -1 or input.pressed(key.down) and 1
    if delta and #offers > 0 then self.row = (self.row - 1 + delta) % #offers + 1 end
    local chosen = input.pressed(key.enter) or input.pressed(string.byte("F"))
    if input.clicked(0) then
        for i, button in ipairs(self.buttons) do
            if Panel.hit(button, input.position()) then self.row, chosen = i, true end
        end
    end
    if chosen then choose(self) end
end

-- A low window shrinks the whole panel.
function Sheet:draw()
    local w, h = window.size()
    local offers, fonts = self.rows, self.hud.fonts
    local top = 62 + 25 * #self.lines
    local tall = top + 47 * math.max(1, #offers) + 42
    local k = math.min(1, (h - 16) / tall, (w - 16) / 430)
    local width, height = 430 * k, tall * k
    local x, y = (w - width)/2, (h - height)/2
    local function label(font, text, left, cy, size, color, room, align)
        Panel.label(font, text, x + left*k, y + cy*k, size*k, color, room*k, align)
    end
    overlay.rect(x, y, width, height, 12*k, 0xf1112230)
    label(fonts.bold, self.main and "Rezept ausstellen" or "Untersuchung", 20, 28, 19, 0xffdc92, 390)
    for i, line in ipairs(self.lines) do
        label(fonts.body, line, 20, 33 + 25*i, 16, i == 2 and self.findings.bleeding and 0xff9d86 or 0xf3f2eb, 390)
    end
    self.buttons = {}
    for i, offer in ipairs(offers) do
        local measure, ready, at = offer.measure, offer.state == "ok", top + 47*(i - 1)
        local area = Panel.rect(x + 12*k, y + at*k, 406*k, 42*k)
        self.buttons[i] = area
        overlay.rect(area.x, area.y, area.w, area.h, 7*k, i == self.row and 0xff36566a or 0xff192f40)
        local note = ready and (measure.note or measure.seconds .. " s") or offer.state == "ward" and "Nur in der Klinik" or missing[measure.item]
        label(fonts.bold, measure.name, 26, at + 21, 16, ready and 0xf3f2eb or 0x8fa0a8, 220)
        label(fonts.body, note, 404, at + 21, 14, ready and 0x91e2c6 or 0x8fa0a8, 200, "right")
    end
    if #offers == 0 then
        label(fonts.body, "Im Moment kannst du nichts weiter tun.", 20, top + 21, 16, 0xaac0c2, 390)
    end
    local help = Gamepad.used() and "A   Auswählen     B   Zurück" or "Pfeile   Auswahl     Enter   " .. (self.main and "Ausstellen" or "Helfen") .. "     Esc   Zurück"
    if #offers == 0 then help = Gamepad.used() and "B   Zurück" or "Esc   Zurück" end
    label(fonts.bold, help, 20, tall - 21, 13, 0xc0ccd0, 390)
end

return Sheet
