-- The pages beside the stage of a dealer: the models on sale, the paint and the own cars in this garage.
local Money = require("games.linden.economy.money")
local Palette = require("games.linden.palette")
local Panel = require("games.linden.ui.panel")
local Sheet = require("games.linden.vehicles.workshop.sheet")
local Dealers = require("games.linden.ownership.dealers")
local Power = require("games.linden.vehicles.power")
local Seating = require("games.linden.vehicles.seating")
local models = require("games.linden.vehicles.catalog")
local Menu = {}
local paper, mint, soft = 0xfff9ee, 0x91e2c6, 0xaac0c2
local tabs = {"Modelle", "Lack", "Abholen"}
local drives = {petrol = "Benziner", diesel = "Diesel", electric = "Elektrisch", pedal = "Muskelkraft"}

function Menu.layout()
    return Sheet.layout(#tabs)
end

function Menu.hit(self, x, y)
    return Sheet.hit(self.layout, x, y)
end

-- Two lines on a button: what it is, and what it costs or where it came from.
local function entry(l, fonts, r, action, title, detail, value, chosen)
    Panel.row(Sheet.area(l, r, action), chosen)
    local size, lift = l.small and 15 or 18, r.h * 0.19
    Panel.label(fonts.bold, title, r.x + 14, r.cy - lift, size, paper, r.w * 0.64)
    Panel.label(fonts.body, detail, r.x + 14, r.cy + lift, size - 3, soft, r.w * 0.64)
    Panel.label(fonts.bold, value, r.x + r.w - 12, r.cy, size, chosen and mint or paper, r.w * 0.31, "right")
end

local function facts(kind)
    local spec = models[kind]
    local seats, drive = #Seating.of(spec), drives[Power.spec({kind = kind}).kind]
    return ("%s  ·  %s  ·  %s"):format(spec.category, drive, seats == 1 and "1 Platz" or seats .. " Plätze")
end

local function offers(self, l, fonts)
    for i, kind in ipairs(self.dealer.stock) do
        local price = Dealers.price(self.dealer, kind)
        entry(l, fonts, l.rows[i], {kind = kind}, models[kind].name, facts(kind), Money.format(price),
            kind == self.kind)
    end
    if self.dealer.used then
        Panel.label(fonts.body, "Gebraucht, mit Viertel Tank und kleinen Schäden.", l.x, l.rows[7].cy, l.small and 13 or 16, soft, l.size)
    end
end

local function paint(self, l, fonts)
    Sheet.palette(self, l, fonts, self.paint, function(index) return {paint = index} end)
    Sheet.turn(self, l, fonts, l.rows[9])
    Panel.label(fonts.bold, "Lack  ·  " .. Palette.colors[self.paint], l.x, l.rows[10].cy, l.small and 13 or 16, paper, l.size)
end

local function garage(self, l, fonts)
    local list, size = self:waiting(), l.small and 13 or 16
    if #list == 0 then
        Panel.label(fonts.bold, "Hier steht kein Wagen von dir", l.x, l.rows[1].cy, size + 2, paper, l.size)
        Panel.label(fonts.body, "Die App Berth zeigt, wo deine Wagen stehen.", l.x, l.rows[2].cy, size, soft, l.size)
        return
    end
    for i = 1, math.min(#list, 9) do
        local own = list[i]
        entry(l, fonts, l.rows[i], {fetch = own.plate}, own.plate, own.spec.name .. (own.mine and "" or "  ·  geliehen"), "Holen")
    end
    if #list > 9 then Panel.label(fonts.body, "und " .. #list - 9 .. " weitere", l.x, l.rows[10].cy, size, soft, l.size) end
end

local function review(self, l, fonts)
    local size = l.small and 15 or 18
    local bank, price = self.account.bank, self:price()
    for i, line in ipairs({
        {"Wagen", models[self.kind].name}, {"Lack", Palette.colors[self.paint]},
        {"Zustand", self.dealer.used and "Gebraucht" or "Neu"},
        {"Kaufpreis", Money.format(price)}, {"Danach auf dem Konto", Money.format(bank - price)},
    }) do
        Panel.label(fonts.body, line[1], l.x, l.rows[i].cy, size, soft, l.size * 0.48)
        Panel.label(fonts.bold, line[2], l.x + l.size, l.rows[i].cy, size, i == 4 and mint or paper, l.size * 0.5, "right")
    end
end

local pages = {offers, paint, garage}

local function notice(self)
    if self.note then return self.note end
    if self.busy then return self.account and "Einen Moment" or "Verbinde mit der Bank" end
    if self.review then return "Der Betrag geht von deinem Konto ab." end
    return self.account and "Kontostand  ·  " .. Money.format(self.account.bank) or ""
end

function Menu.draw(self, fonts)
    local l, size = self.layout, self.layout.small and 13 or 16
    local spec = models[self.kind]
    Panel.draw(l, fonts, self.dealer.name, self.dealer.place, tabs, self.review and 0 or self.tab)
    if self.review then review(self, l, fonts)
    else
        for i, tab in ipairs(l.tabs) do Sheet.area(l, tab, {tab = i}) end
        pages[self.tab](self, l, fonts)
    end
    Panel.label(fonts.body, notice(self), l.x, l.note, size, self.done and mint or soft, l.size)
    if self.done then Sheet.button(l, fonts, l.next, "close", "Zum Wagen", true)
    else
        Sheet.button(l, fonts, l.back, "back", self.review and "Zurück" or "Schließen")
        if self.tab < 3 then Sheet.button(l, fonts, l.next, "next", self.review and "Jetzt kaufen" or "Kaufen", not self.busy) end
    end
    Panel.label(fonts.bold, spec.name .. "  ·  " .. Money.format(self:price()), 18, l.titleY, l.small and 16 or 21, paper, l.stage - 36)
    Panel.label(fonts.body, "Ziehen dreht   ·   Mausrad zoomt", l.stage/2, l.note, size, paper, l.stage - 14, "center")
end

return Menu
