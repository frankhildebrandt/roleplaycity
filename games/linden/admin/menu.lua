local Catalog = require("games.linden.admin.catalog")
local Draw = require("games.linden.admin.draw")
local Panel = require("games.linden.ui.panel")
local Bank = require("games.linden.economy.ui.bank")
-- These tabs draw and control themselves.
local parts = {[5] = require("games.linden.packages.panel"), [6] = require("games.linden.fate.panel"),
               [7] = require("games.linden.treasury.ui"), [8] = require("games.linden.creations.panel")}
local Menu = {}
Menu.__index = Menu

local messages = {
    limiter = "Drosselung für dieses Fahrzeug geändert.",
    parked = "Fahrzeug steht bereit. Mit E einsteigen.",
    space = "Kein freier Platz. Versuche es auf offener Fläche.",
    unavailable = "Alle Exemplare dieses Modells sind im Einsatz.",
    busy = "Gerade nicht möglich. Warte kurz oder steige aus.",
    invalid = "Ungültige Auswahl.", copy = "Position und Kamera kopiert.",
    landed = "Sicher gelandet.", returned = "Zum sicheren Startpunkt zurückgekehrt.",
    added = "Ins Inventar aufgenommen.", paid = "Bargeld gutgeschrieben.",
    owned = "Schon vorhanden.", limit = "Die Geldbörse ist voll.",
    changed = "Bestand aktualisiert. Bitte erneut prüfen.",
    full = "Zu wenig Platz in deinen Taschen.", error = "Speichern fehlgeschlagen.",
    created = "Angelegt. Alle sehen den Gegenstand sofort.", edited = "Gespeichert.",
    withdrawn = "Zurückgezogen. Vorhandene Stücke bleiben.", restored = "Wieder freigegeben.",
    retired = "Zurückgezogen. Es gibt keine neuen Stücke.", fixed = "Maße und Gewicht stehen seit der ersten Ausgabe fest.",
    unsaved = "Wird noch gespeichert. Versuche es gleich noch einmal.",
    offline = "Ohne Datenbank gesperrt. Nichts geändert.", exhausted = "Alle Nummern sind vergeben.",
}

function Menu.new(hud, view)
    local self = setmetatable({hud = hud, packs = view.packages, tab = 1, index = 1, amount = ""}, Menu)
    self:send(view, "view")
    return self
end

function Menu:send(view, command)
    if not command or self.pending then return end
    if command == "copy" then self.clipboard = require("games.linden.admin.diagnostics").copy(view) end
    self.pending, self.started = view.inbox.admin, clock.now()
    self.note = nil
    self.hud:send("admin " .. command)
end

-- New articles move the list. What somebody has chosen stays chosen.
local function follow(self, chosen)
    if not (chosen and chosen.id) or self.list[self.index] == chosen then return end
    for i, entry in ipairs(self.list) do
        if entry.id == chosen.id then self.index = i return end
    end
end

-- Don't retry a grant on timeout. A fresh view fetches the committed balance and revision.
function Menu:sync(view)
    local a = view.inbox.admin
    if self.pending and self.pending ~= a then
        self.note = messages[a.status]
        if a.status == "paid" then self.amount = "" end
        if a.status == "copy" and self.clipboard then window.copy(self.clipboard) end
        self.pending, self.clipboard = nil, nil
    end
    if self.pending and clock.now() - self.started > 4 then self.note = "Keine Antwort. Menü erneut öffnen." end
    local chosen = self.tab == 2 and self.list and self.list[self.index]
    self.list = self.tab == 1 and Catalog.session(a) or self.tab == 2 and Catalog.inventory(view.inbox)
        or self.tab == 3 and Catalog.presets or Catalog.garage(view)
    follow(self, chosen)
    if self.tab ~= 3 then self.index = math.min(self.index, math.max(1, #self.list)) end
end

function Menu:select(tab)
    if self.packs then self.packs.confirm = nil end
    self.tab, self.index, self.note = (tab-1) % #Catalog.tabs + 1, 1, nil
    if self.tab == 3 then self.index = 0 end
end

function Menu:move(delta)
    if self.index == 0 and delta < 0 then self.index = 1 end
    self.index, self.note = (self.index-1+delta) % #self.list + 1, nil
    if self.tab == 3 then self.amount = self.list[self.index] end
end

local function click(self, view, layout)
    local x, y = input.position()
    local function hit(area) return Panel.hit(area, x, y) end
    if hit(layout.back) then return true end
    if hit(layout.next) then return self:send(view, layout.command) end
    if self.tab == 3 and hit(layout.rows[2]) then
        self.amount, self.index, self.note = "", 0, nil
        return
    end
    for i, area in ipairs(layout.tabs) do
        if hit(area) then return self:select(i) end
    end
    if layout.previous and (hit(layout.previous) or hit(layout.more)) then
        local delta = hit(layout.previous) and -1 or 1
        self.index, self.note = (layout.page-1+delta) % layout.pages * 5 + 1, nil
        return
    end
    for i = 1, 5 do
        local n = layout.first + i - 1
        if self.tab == 3 then n = i-2 end
        if hit(layout.rows[i]) and self.list[n] then
            self.index, self.note = n, nil
            if self.tab == 1 then self:send(view, self.list[n].command) end
            if self.tab == 3 then self.amount = self.list[n] end
            return
        end
    end
end

function Menu:control(view)
    local a = view.inbox.admin
    self:sync(view)
    if not window.focused() then return end
    local part = parts[self.tab]
    if part and part.back and input.pressed(key.escape) and part.back(self) then return end
    if input.pressed(key.escape) or input.pressed(key.f5) then
        if self.packs then self.packs.confirm = nil end
        return true
    end
    if self.pending then return input.clicked(0) and Panel.hit(Draw.layout(self, a).back, input.position()) end
    if not (part and part.keeps and part.keeps(self)) then
        if input.pressed(key.tab) or input.pressed(key.right) then return self:select(self.tab+1) end
        if input.pressed(key.left) then return self:select(self.tab-1) end
    end
    if part then return part.control(self, Draw.layout(self, a), view) end
    if self.tab == 3 then Bank.type(self) end
    local wheel = input.wheel()
    if input.pressed(key.up) or wheel > 0 then return self:move(-1) end
    if input.pressed(key.down) or wheel < 0 then return self:move(1) end
    if input.pressed(key.enter) then self:send(view, Draw.layout(self, a).command) end
    if input.clicked(0) then return click(self, view, Draw.layout(self, a)) end
end

function Menu:draw(view)
    self:sync(view)
    local part = parts[self.tab]
    if part then return part.draw(self, Draw.layout(self, view.inbox.admin), Catalog.tabs, self.tab, view) end
    Draw.menu(self, view.inbox.admin)
end

return Menu
