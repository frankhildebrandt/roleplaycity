-- The menu for the work on the street and for robberies. It opens with the Z of a German keyboard and shows what is
-- possible right here.
local Choices = require("games.linden.police.choices")
local Gamepad = require("games.linden.gamepad")
local Marks = require("games.linden.police.marks")
local Own = require("games.linden.jobs.own")
local Panel = require("games.linden.ui.panel")
local Raid = require("games.linden.robbery.inbox")
local Robbery = require("games.linden.robbery.choices")
local Surroundings = require("games.linden.police.surroundings")
local Words = require("games.linden.robbery.words")
local Menu = {row = 36, idle = "Hier ist gerade nichts zu tun."}
Menu.__index = Menu
local paper, soft, gold, mint, danger = 0xf3f2eb, 0xaac0c2, 0xffce79, 0x91e2c6, 0xff9a86
local titles = {tow = "Abschleppwagen ist unterwegs", aid = "Erste Hilfe", pry = "Tür aufbrechen", mend = "Schloss richten",
                pick = "Handschellen knacken"}
for title, text in pairs(Words.titles) do titles[title] = text end

-- Somebody tied up or unable to work still has a way out of a robbery.
function Menu.ready(view)
    return Surroundings.free(view) or view.me ~= nil and Raid.concerns(view.inbox, view.me.state)
end

-- Robbers see what they have for it, which only the server knows.
function Menu.open(hud, view)
    local self = setmetatable({hud = hud, page = "main", at = 1, buttons = {}}, Menu)
    self:look(view)
    if self.person and not Own.may(view, "arrest") then hud:send("econ view") end
    return self
end

-- Keep the person while they stay within reach, and the chosen row while it exists.
function Menu:look(view)
    self.view = view
    self.people = Surroundings.free(view) and Surroundings.people(view) or {}
    local person
    for _, other in ipairs(self.people) do if other.id == self.id then person = other end end
    person = person or Robbery.first(view, self.people) or self.people[1]
    local id = person and person.id
    if id ~= self.id then self.page = "main" end
    self.person, self.id = person, id
    self.rows = Choices[self.page](view, person, self)
    if #self.rows == 0 then self.rows[1] = {text = Menu.idle, caption = true} end
    local list = {}
    for _, row in ipairs(self.rows) do if not row.caption then list[#list + 1] = row end end
    self.list = list
    self.at = math.max(1, math.min(#list, self.at))
end

-- A new search shows nothing until its own result arrives.
function Menu:choose(row)
    local police = self.view.inbox.police
    if not row or police.task and not row.urgent then return end
    if row.file then
        local files = self.view.inbox.files
        files.pages = {{name = "overview"}, row.file}
        self.hud:dismiss()
        self.hud.device = "tablet"
        return self.hud:show("files", self.view)
    end
    if row.switch then self[row.switch] = not self[row.switch] end
    if row.send then
        police.note = nil
        if row.page == "loot" then police.bags = nil end
        self.hud:send((row.app or "police") .. " " .. row.send)
    end
    if row.close then return self.hud:dismiss() end
    if row.page then self.page, self.at = row.page, 1 end
end

-- Turn to the next person within reach.
function Menu:turn()
    for i, other in ipairs(self.people) do
        if other == self.person then
            self.id, self.page, self.at = self.people[i % #self.people + 1].id, "main", 1
            return
        end
    end
end

function Menu:control(view)
    if not Menu.ready(view) then return self.hud:dismiss() end
    self:look(view)
    if not window.focused() then return end
    if input.pressed(string.byte("Y")) then return self.hud:dismiss() end
    if input.pressed(string.byte("F")) and view.inbox.police.task then return self.hud:send("police stop") end
    if input.pressed(key.escape) then
        if self.page == "main" then return self.hud:dismiss() end
        self.page, self.at = "main", 1
        return self:look(view)
    end
    if input.pressed(key.tab) then self:turn() return self:look(view) end
    local step = (input.pressed(key.down) and 1 or 0) - (input.pressed(key.up) and 1 or 0)
    local wheel = input.wheel()
    if wheel ~= 0 then step = wheel > 0 and -1 or 1 end
    if step ~= 0 and #self.list > 0 then self.at = (self.at - 1 + step) % #self.list + 1 end
    if input.pressed(key.enter) then return self:choose(self.list[self.at]) end
    if input.clicked(0) then
        for _, button in ipairs(self.buttons) do
            if Panel.hit(button, input.position()) then
                self.at = button.at
                return self:choose(self.list[button.at])
            end
        end
    end
end

-- The bar of the work that is going on, and the key that ends it.
function Menu.progress(font, task, x, y, w)
    local share = math.min(1, (clock.now() - task.at) / task.seconds)
    Panel.label(font, titles[task.title] or "Einen Moment", x, y, 15, gold, w - 110)
    Panel.label(font, (Gamepad.used() and "B" or "F") .. "   Abbrechen", x + w, y, 13, soft, 110, "right")
    overlay.rect(x, y + 14, w, 6, 3, 0xff263c4a)
    overlay.rect(x, y + 14, math.max(6, w * share), 6, 3, mint)
end

local function papers(font, card, x, y, w)
    Panel.label(font, ("Telefon %s   ·   %d Jahre"):format(card.number, card.age), x, y, 14, soft, w)
    Panel.label(font, (card.drive and "Führerschein" or "Kein Führerschein") .. "   ·   "
        .. (card.arms and "Waffenschein" or "Kein Waffenschein"), x, y + 21, 14, soft, w)
    if card.wanted then Panel.label(font, "Zur Fahndung ausgeschrieben", x, y + 42, 14, danger, w) end
end

-- The rows that fit into the window, with the chosen one among them.
function Menu:part(space)
    local heights, chosen, at = {}, 1, 0
    for i, row in ipairs(self.rows) do
        heights[i] = row.caption and (row.card and (row.card.wanted and 99 or 78) or 30) or Menu.row
        if not row.caption then
            at = at + 1
            row.at = at
            if at == self.at then chosen = i end
        end
    end
    local first, last, total = chosen, chosen, heights[chosen] or 0
    while true do
        if first > 1 and total + heights[first - 1] <= space then first, total = first - 1, total + heights[first - 1]
        elseif last < #self.rows and total + heights[last + 1] <= space then last, total = last + 1, total + heights[last + 1]
        else break end
    end
    return first, last, total, heights
end

function Menu:draw()
    local view, font = self.view, self.hud.fonts.bold
    Marks.draw(view)
    if self.person then Marks.point(view, self.person) end
    local w, h = window.size()
    local police, width = view.inbox.police, 356
    local note = police:current()
    local foot = (police.task or note) and 74 or 40
    local first, last, total, heights = self:part(h - 40 - 46 - foot)
    local height = 46 + total + foot
    local x, y = w - width - 20, (h - height) / 2
    overlay.rect(x, y, width, height, 11, 0xf1112230)
    local title = Surroundings.ready(view) and "POLIZEIARBEIT" or "SZENE"
    Panel.label(font, title, x + 20, y + 24, 16, 0xecc285, width - 40)
    if #self.people > 1 then Panel.label(font, "Tab   Andere Person", x + width - 20, y + 24, 13, soft, 150, "right") end
    self.buttons = {}
    local v = y + 46
    for i = first, last do
        local row = self.rows[i]
        if row.caption then
            Panel.label(font, row.text, x + 20, v + 15, row.card and 17 or 14, row.card and paper or gold, width - 40)
            if row.card then papers(font, row.card, x + 20, v + 38, width - 40) end
        else
            local box = {x = x + 12, y = v, w = width - 24, h = Menu.row - 4, at = row.at}
            self.buttons[#self.buttons + 1] = box
            box.hot = Panel.hit(box, input.position())
            overlay.rect(box.x, box.y, box.w, box.h, 5, row.at == self.at and 0xff36566a or box.hot and 0xff284457 or 0xff192f40)
            local right = row.note and math.min(150, font:width(row.note, 14, 0)) or 0
            Panel.label(font, row.text, box.x + 14, v + 16, 16, police.task and not row.urgent and soft or paper, box.w - 36 - right)
            if row.note then Panel.label(font, row.note, box.x + box.w - 12, v + 16, 14, soft, 150, "right") end
        end
        v = v + heights[i]
    end
    if police.task then Menu.progress(font, police.task, x + 20, v + 14, width - 40)
    elseif note then Panel.label(font, note, x + 20, v + 19, 15, 0xffc399, width - 40) end
    Panel.label(font, "Pfeile   Auswahl     Enter   Ausführen     Esc   Zurück", x + 20, y + height - 19, 13, 0xc0ccd0, width - 40)
end

return Menu
