local Panel = require("games.linden.ui.panel")
local Palette = require("games.linden.palette")
local Money = require("games.linden.economy.money")
local Custom = require("games.linden.vehicles.custom")
local Menu = {}
local titles = {"Lack", "Akzent", "Details", "Felgen", "Folie", "Dienst", "Technik"}
local fields = {"paint", "accent", "trim", "rim", "wrap", "service", "motor", "brakes"}
local names = {rim = Custom.rims, wrap = Custom.wraps, service = Custom.services,
    motor = {"Serie", "Sport", "Rennsport"}, brakes = {"Serie", "Sport", "Rennsport"}}
local paper, mint, soft, ink = 0xfff9ee, 0x91e2c6, 0xaac0c2, 0x11232a

local function choice(key, index)
    return {field = key, value = index}
end

local function name(field, value)
    local list = names[field]
    if list then return list[value+1] end
    return Palette.colors[value] or "Werksfarbe"
end

function Menu.layout(self)
    local layout = Panel.layout(self.stage.car.spec.cycle and 2 or #titles, 10)
    layout.items = {}
    return layout
end

function Menu.hit(self, x, y)
    for _, button in ipairs(self.layout.items) do
        if Panel.hit(button, x, y) then return button.action end
    end
end

local function area(l, r, id)
    r.action = id
    l.items[#l.items+1] = r
    return r
end

local function split(row, index, count)
    local width = row.w/count
    return {x = row.x+(index-1)*width+2, w = width-4, cx = row.x+(index-0.5)*width,
            y = row.y, h = row.h, cy = row.cy}
end

local function button(l, fonts, r, id, label, active)
    Panel.button(fonts.bold, area(l, r, id), label, active, l.small or r.h < 35)
end

local function palette(self, l, fonts, key, value)
    local rows, size = l.rows, l.small and 13 or 16
    local x = l.x + l.size*0.27
    local width = (l.size+l.x-x)/8
    for i = 1, 8 do
        local family = Palette.families[(self.page-1)*8+i]
        local row = rows[i]
        Panel.label(fonts.body, family.name, l.x, row.cy, size, soft, x-l.x-5)
        for j, index in ipairs(family.ids) do
            local r = area(l, {x = x+(j-1)*width, y = row.y, w = width, h = row.h}, choice(key, index))
            local hot = Panel.hit(r, input.position())
            local pad = value == index and 4 or 2
            if hot or value == index then
                overlay.rect(r.x,r.y,r.w,r.h,6, value == index and mint or paper)
            end
            overlay.rect(r.x+pad, r.y+pad, r.w-2*pad, r.h-2*pad, 4, Palette.palette[index])
            if value == index then
                overlay.circle(r.x+r.w/2,row.cy,4,ink)
                overlay.circle(r.x+r.w/2,row.cy,2,paper)
            end
        end
    end
    button(l, fonts, split(rows[9],1,2), choice(key,0), "Werksfarbe", value == 0)
    button(l, fonts, split(rows[9],2,2), "page", "Palette  " .. self.page .. " / 2   >")
    local label = key == "trim" and "Felgen und Folie" or titles[self.tab]
    Panel.label(fonts.bold, label .. "  ·  " .. name(key,value), l.x, rows[10].cy, size, paper, l.size)
end

local function catalogue(self, l, fonts, key, value)
    local list = names[key]
    local columns = #list > 10 and 2 or 1
    for i, label in ipairs(list) do
        local r = split(l.rows[math.ceil(i/columns)], (i-1)%columns+1, columns)
        button(l, fonts, r, choice(key,i-1), label, i-1 == value)
    end
    if key == "service" then
        local info = {"Alle vier Varianten sind kostenlos.", "Die Dienstoptik verleiht keine Sonderrechte."}
        if not self.source.spec.roofY then info[3] = "Beim Cabrio bleibt das Verdeck frei." end
        for i, text in ipairs(info) do
            Panel.label(fonts.body, text, l.x, l.rows[i+5].cy, 16, soft, l.size)
        end
    elseif key == "wrap" then
        Panel.label(fonts.body, "Die Folienfarbe wählst du unter Details.", l.x, l.rows[10].cy, 16, soft, l.size)
    end
end

local function engineering(self, l, fonts, fit)
    for i, key in ipairs({"motor","brakes"}) do
        local start = (i-1)*4
        local label = i == 1 and "Beschleunigung" or "Bremskraft"
        Panel.label(fonts.bold, label, l.x, l.rows[start+1].cy, 18, paper, l.size)
        for j, title in ipairs(names[key]) do
            button(l, fonts, split(l.rows[start+2],j,3), choice(key,j-1), title, fit[key] == j-1)
        end
        local units = i == 1 and 16 or 14
        local text = "Sport  +" .. units .. " %     ·     Rennsport  +" .. units*2 .. " %"
        Panel.label(fonts.body, text, l.x, l.rows[start+3].cy, 15, soft, l.size)
    end
    Panel.label(fonts.body, "Die Höchstgeschwindigkeit bleibt gleich.", l.x, l.rows[10].cy, 16, soft, l.size)
end

local function review(self, l, fonts, fit)
    local size, row = l.small and 14 or 17, 1
    for i, key in ipairs(fields) do
        if fit[key] ~= self.base[key] then
            local r = l.rows[row]
            local label = i == 7 and "Motor" or i == 8 and "Bremsen" or titles[i]
            Panel.label(fonts.body, label, r.x, r.cy, size, soft, r.w*0.36)
            Panel.label(fonts.bold, name(key,fit[key]), r.x+r.w, r.cy, size, paper, r.w*0.6,"right")
            row = row+1
        end
    end
    if self:price() == 0 then
        Panel.label(fonts.bold, "Kostenloser Umbau", l.x, l.rows[10].cy, size, mint, l.size)
        return
    end
    for i, key in ipairs({"cash","bank"}) do
        local title = i == 1 and "Bar" or "Konto"
        button(l, fonts, l.rows[i+8], key, title .. "   ·   " .. Money.format(self.account[key]), self.payment == key)
    end
end

function Menu.draw(self, fonts)
    local l, car = self.layout, self.stage.car
    local key = fields[self.tab]
    local size = l.small and 13 or 16
    Panel.draw(l, fonts, car.spec.name, car.spec.category, titles, self.review and 0 or self.tab)
    if self.review then
        review(self, l, fonts, car.fit)
    else
        for i, tab in ipairs(l.tabs) do area(l, tab, {tab=i}) end
        if self.tab <= 3 then palette(self, l, fonts, key, car.fit[key])
        elseif self.tab == 7 then engineering(self,l,fonts,car.fit)
        else catalogue(self,l,fonts,key,car.fit[key]) end
    end
    local notice = self.waiting and (self.waiting == "save" and "Umbau wird gespeichert …" or "Konto wird geladen …")
        or self.note or (self.review and "Ersetzt den Ausbau für dieses Modell." or "Vorschau  ·  Änderungen erst nach Bestätigung")
    Panel.label(fonts.body, notice, l.x, l.note, size, soft, l.size)
    local nextLabel = not self.account and "Erneut laden" or car.code == self.original and "Fertig"
        or self.review and (self:price() == 0 and "Übernehmen" or "Zahlen") or "Prüfen"
    if self.account and car.code ~= self.original then
        nextLabel = nextLabel .. "   " .. Money.format(self:price())
    end
    button(l, fonts, l.back, "back", self.review and "Zurück" or "Abbrechen")
    button(l, fonts, l.next, "next", nextLabel, not self.waiting)
    local stage = {x = 10, y = l.back.y, w = l.stage-20, h = l.back.h, cy = l.back.cy}
    if not self.review then
        local n = car.spec.roof and 2 or 1
        button(l, fonts, split(stage,1,n), "undo", "Entwurf zurücksetzen")
        if car.spec.roof then button(l, fonts, split(stage,2,n), "roof", "Verdeck testen") end
    end
    Panel.label(fonts.bold, "WERKSTATT   /   OSTTOR", 18, l.titleY, size, paper, l.stage-36)
    Panel.label(fonts.body, "Ziehen dreht   ·   Mausrad zoomt", l.stage/2, l.note, size, paper, l.stage-14, "center")
end

return Menu
