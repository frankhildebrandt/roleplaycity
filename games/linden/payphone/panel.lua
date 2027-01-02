-- A public telephone up close: the keys and the hotlines. As soon as it rings, the panel makes room for the street, and
-- the same key hangs up.
local Inbox = require("games.linden.payphone.inbox")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local Sites = require("games.linden.payphone.sites")
local Terms = require("games.linden.payphone.terms")
local Menu = {}
Menu.__index = Menu
local width, height, rows = 560, 396, 6
local body, plate, cap, hover, rule = 0xf2262b2e, 0x1a1e20, 0x3a4246, 0x566168, 0x454e53
local display, lit, paper, soft, green = 0x1c2a1f, 0xb9dca0, 0xf1f3ee, 0xa9b3b4, 0x2f7d57
local keys = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "ERASE", "0", "DIAL"}

-- E at a telephone lifts the receiver or puts it back. Returns whether it did.
function Menu.press(hud, view)
    local call = view.inbox.call
    if call then
        if call.booth then hud:send("hang " .. call.key) end
        return call.booth
    end
    if not view.inbox.number or not Sites.at(view.world, view.me) then return false end
    view.inbox.payphone = nil
    hud:send("cases")
    hud.device, hud.app = "payphone", "payphone"
    hud.counter = setmetatable({hud = hud, inbox = view.inbox, number = "", scroll = 0, buttons = {}}, Menu)
    return true
end

function Menu:dial(number)
    if number == "" then return end
    self.inbox.payphone = nil
    self.hud:send("booth dial " .. number)
end

function Menu:use(id)
    local line = id:match("^LINE (%d+)$")
    if id == "CLOSE" then self.hud:dismiss()
    elseif id == "DIAL" then self:dial(self.number)
    elseif id == "ERASE" then self.number = self.number:sub(1, -2)
    elseif line then self:dial(line)
    elseif #self.number < 6 then self.number = self.number .. id end
end

local function type(self)
    while true do
        local code = input.codepoint()
        if code == 0 then return end
        if code >= 48 and code <= 57 then self:use(string.char(code)) end
    end
end

function Menu:control(view)
    if view.inbox.call or not Sites.at(view.world, view.me) then return self.hud:dismiss() end
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("E")) then return self.hud:dismiss() end
    type(self)
    if input.pressed(key.backspace) or input.repeated(key.backspace) then self:use("ERASE") end
    if input.pressed(key.enter) then return self:use("DIAL") end
    local wheel = input.wheel()
    if wheel ~= 0 then self.scroll = self.scroll + (wheel > 0 and -1 or 1) end
    if not input.clicked(0) then return end
    for id, box in pairs(self.buttons) do
        if Panel.hit(box, input.position()) then return self:use(id) end
    end
end

-- Buttons are hit in window coordinates but drawn in those of the telephone.
local function button(self, id, x, y, w, h, color)
    local box = Panel.rect(self.left + x*self.scale, self.top + y*self.scale, w*self.scale, h*self.scale)
    self.buttons[id] = box
    local hot = Panel.hit(box, input.position())
    overlay.rect(x, y, w, h, 8, hot and hover or color or cap)
end

local function price(number)
    local cents = Terms.cost(number)
    return cents == 0 and "frei" or Money.format(cents)
end

local function keypad(self, fonts)
    overlay.rect(20, 20, 236, 50, 8, display)
    Panel.label(fonts.bold, self.number == "" and "Nummer wählen" or self.number, 138, 45, self.number == "" and 17 or 29, lit, 210,
        "center")
    for i, id in ipairs(keys) do
        local x, y = 20 + (i - 1) % 3 * 80, 82 + math.floor((i - 1) / 3) * 62
        button(self, id, x, y, 76, 56, id == "DIAL" and self.number ~= "" and green or nil)
        local text = id == "DIAL" and "Wählen" or id == "ERASE" and "Löschen" or id
        Panel.label(fonts.bold, text, x + 38, y + 28, #id > 1 and 15 or 25, paper, 68, "center")
    end
end

local function hotlines(self, fonts)
    local lines = self.inbox.lines or {}
    self.scroll = math.max(0, math.min(self.scroll, #lines - rows))
    for i = 1, math.min(rows, #lines) do
        local line, y = lines[self.scroll + i], 20 + (i - 1) * 51
        button(self, "LINE " .. line.number, 276, y, width - 296, 46, plate)
        Panel.label(fonts.bold, line.name, 290, y + (line.count > 0 and 23 or 16), 16, paper, 170)
        if line.count == 0 then Panel.label(fonts.body, "Gerade nicht besetzt", 290, y + 33, 13, soft, 170) end
        Panel.label(fonts.bold, price(tostring(line.number)), width - 34, y + 23, 15, soft, 70, "right")
    end
end

function Menu:draw()
    local w, h = window.size()
    local fonts = self.hud.fonts
    self.scale = math.min(1.18, (w - 24)/width, (h - 32)/height)
    self.left, self.top, self.buttons = (w - width*self.scale)/2, (h - height*self.scale)/2, {}
    overlay.push(self.left, self.top, self.scale)
    overlay.rect(0, 0, width, height, 14, body)
    keypad(self, fonts)
    hotlines(self, fonts)
    overlay.rect(20, 338, width - 40, 1, 0, rule)
    Panel.label(fonts.body, Inbox.said(self.inbox) or "Ein Anruf kostet " .. Money.format(Terms.price) .. " in bar, Notrufe sind frei.",
        20, 364, 15, soft, width - 160)
    button(self, "CLOSE", width - 124, 348, 104, 34)
    Panel.label(fonts.bold, "Schließen", width - 72, 365, 15, paper, 92, "center")
    overlay.pop()
end

return Menu
