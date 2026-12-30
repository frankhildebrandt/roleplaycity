local Panel = require("games.linden.ui.panel")
local Palette = require("games.linden.palette")
local Parts = require("games.linden.vehicles.tuning.parts")
local Money = require("games.linden.economy.money")
local Names = require("games.linden.vehicles.workshop.names")
local Tabs = require("games.linden.vehicles.workshop.tabs")
local Menu = {}
local paper, mint, soft, ink = 0xfff9ee, 0x91e2c6, 0xaac0c2, 0x11232a

local function choice(key, index)
    return {field = key, value = index}
end

function Menu.layout(self)
    local layout = Panel.layout(#self.tabs, 10)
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
    local label = key == "trim" and "Felgen und Folie" or Names.field(key)
    Panel.label(fonts.bold, label .. "  ·  " .. Names.choice(key,value), l.x, rows[10].cy, size, paper, l.size)
end

local function catalogue(self, l, fonts, key, value)
    local list = Names.list(key)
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

-- One coloured button for each tube light.
local function lights(l, r, key, index, selected)
    area(l, r, choice(key, index))
    if selected or Panel.hit(r, input.position()) then overlay.rect(r.x, r.y, r.w, r.h, 9, selected and mint or paper) end
    overlay.rect(r.x+3, r.y+3, r.w-6, r.h-6, 7, Parts.glow[index+1].color)
end

-- Every part has a line that tells what the chosen one does and its choices below.
local function parts(self, l, fonts, fields, fit)
    local size, row = l.small and 13 or 16, 1
    for _, key in ipairs(fields) do
        local value, list, r = fit[key], Names.list(key), l.rows[row]
        local price = Parts[key][value+1].price
        local text = Names.effect(key, value)
        if price then text = (text == "" and "" or text .. "  ·  ") .. Money.format(price) end
        if key == "glow" then text = list[value+1] end
        Panel.label(fonts.bold, Names.field(key), l.x, r.cy, size+2, paper, l.size*0.3)
        Panel.label(fonts.body, text, l.x+l.size, r.cy, size-1, soft, l.size*0.68, "right")
        local columns = #list > 6 and 4 or #list > 4 and 3 or #list
        for i, title in ipairs(list) do
            local cell = split(l.rows[row+math.ceil(i/columns)], (i-1)%columns+1, columns)
            if key == "glow" then lights(l, cell, key, i-1, value == i-1)
            else button(l, fonts, cell, choice(key,i-1), title, value == i-1) end
        end
        row = row + 1 + math.ceil(#list/columns)
    end
end

-- A long list of changes takes two columns.
local function review(self, l, fonts, fit)
    local size, changes = l.small and 14 or 17, {}
    for _, key in ipairs(Tabs.fields) do
        if fit[key] ~= self.base[key] then changes[#changes+1] = key end
    end
    local columns = #changes > 8 and 2 or 1
    local lines = math.max(8, math.ceil(#changes/columns))
    local top, height = l.rows[1].y, (l.rows[9].y - l.rows[1].y)/lines
    for i, key in ipairs(changes) do
        local r = split(l.rows[1], math.ceil(i/lines), columns)
        local y = top + ((i-1)%lines + 0.5)*height
        Panel.label(fonts.body, Names.field(key), r.x, y, size, soft, r.w*0.4)
        Panel.label(fonts.bold, Names.choice(key,fit[key]), r.x+r.w-6, y, size, paper, r.w*0.55, "right")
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

local pages = {palette = palette, catalogue = catalogue}

function Menu.draw(self, fonts)
    local l, car = self.layout, self.stage.car
    local tab = self.tabs[self.tab]
    local size = l.small and 13 or 16
    Panel.draw(l, fonts, car.spec.name, car.spec.category, Tabs.titles(self.tabs), self.review and 0 or self.tab)
    if self.review then
        review(self, l, fonts, car.fit)
    else
        for i, tab in ipairs(l.tabs) do area(l, tab, {tab=i}) end
        if tab.page == "parts" then parts(self, l, fonts, tab.fields, car.fit)
        else pages[tab.page](self, l, fonts, tab.fields[1], car.fit[tab.fields[1]]) end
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
