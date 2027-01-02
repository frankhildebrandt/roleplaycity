-- The board up close: a slip for each recipient. Taking a slip hands out the parcel at once.
local Board = require("games.linden.errands.board")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local Terms = require("games.linden.errands.terms")
local away = require("games.linden.errands.prompt").away
local Menu = {}
Menu.__index = Menu
local width, height = 452, 404
local ground, field, hover, rule = 0xf22b1017, 0x4a1c27, 0x6a2a38, 0x56303a
local mustard, paper, soft, dark = 0xd8a032, 0xfff3dc, 0xd9bfb4, 0x2b1017

function Menu.open(hud, view)
    local errands = view.inbox.errands
    errands.offers, errands.reply, errands.seen = nil, nil, clock.now()
    hud:send("errand look")
    return setmetatable({hud = hud, errands = errands, row = 1, buttons = {}}, Menu)
end

-- What the arrow keys go through: the slips, the way back into the store and out.
function Menu:choices()
    local list = {}
    for i, offer in ipairs(self.errands.offers or {}) do list[i] = offer.goal.id end
    if #self.errands.goals > 0 then list[#list + 1] = "BACK" end
    list[#list + 1] = "CLOSE"
    return list
end

function Menu:press(id)
    if id == "CLOSE" then return self.hud:dismiss() end
    if not self.errands.reply then return end
    self.errands.reply = nil
    self.hud:send(id == "BACK" and "errand back" or "errand take " .. id)
end

local function clicked(self)
    if not input.clicked(0) then return end
    for id, box in pairs(self.buttons) do
        if Panel.hit(box, input.position()) then return id end
    end
end

function Menu:control(view)
    self.errands.seen = clock.now()
    if not Board.at(view.me) then return self.hud:dismiss() end
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("E")) then return self.hud:dismiss() end
    local list = self:choices()
    local step = input.pressed(key.up) and -1 or input.pressed(key.down) and 1 or 0
    self.row = (math.min(self.row, #list) - 1 + step) % #list + 1
    local id = clicked(self) or input.pressed(key.enter) and list[self.row]
    if id then self:press(id) end
end

-- Buttons are hit in window coordinates but drawn in those of the board.
local function area(self, id, x, y, w, h)
    local box = Panel.rect(self.left + x*self.scale, self.top + y*self.scale, w*self.scale, h*self.scale)
    self.buttons[id] = box
    return Panel.hit(box, input.position()) or self:choices()[self.row] == id
end

local function slip(self, offer, y)
    local fonts, id = self.hud.fonts, offer.goal.id
    local hot = area(self, id, 16, y, width - 32, 54)
    overlay.rect(16, y, width - 32, 54, 8, hot and hover or field)
    if hot then overlay.rect(16, y + 8, 3, 38, 1, mustard) end
    Panel.label(fonts.bold, offer.goal.name, 32, y + 19, 17, paper, 250)
    local detail = away(Board, offer.goal) .. (offer.crew and "   ·   Gerade besetzt" or "")
    Panel.label(fonts.body, detail, 32, y + 39, 14, soft, 250)
    Panel.label(fonts.bold, "Mitnehmen", width - 32, y + 27, 15, mustard, 110, "right")
end

local function button(self, id, label, x, w)
    local hot = area(self, id, x, height - 50, w, 36)
    overlay.rect(x, height - 50, w, 36, 8, hot and mustard or field)
    Panel.label(self.hud.fonts.bold, label, x + w/2, height - 32, 15, hot and dark or paper, w - 12, "center")
end

-- What is wrong, or else how many parcels there are left.
local function status(self)
    local errands = self.errands
    if errands.reply and errands.reply.reason then return errands.reply.reason, mustard end
    if not errands.offers then return "Einen Moment", soft end
    local left = errands.offers.left
    if left == 0 then return "Mehr Pakete gibt es für dich gerade nicht.", soft end
    return ("Noch %d %s für dich  ·  %d Minuten Zeit, auch zu zweit"):format(left, left == 1 and "Paket" or "Pakete",
        Terms.time / 60), soft
end

function Menu:draw()
    local w, h = window.size()
    local fonts = self.hud.fonts
    self.scale = math.min(1.18, (w - 24)/width, (h - 32)/height)
    self.left, self.top, self.buttons = (w - width*self.scale)/2, (h - height*self.scale)/2, {}
    overlay.push(self.left, self.top, self.scale)
    overlay.rect(0, 0, width, height, 14, ground)
    Panel.label(fonts.bold, Board.name, 20, 31, 23, mustard, 240)
    Panel.label(fonts.bold, Money.format(Terms.pay) .. " bar je Paket", width - 20, 31, 16, paper, 170, "right")
    overlay.rect(16, 56, width - 32, 1, 0, rule)
    for i, offer in ipairs(self.errands.offers or {}) do slip(self, offer, 66 + (i - 1)*62) end
    local text, color = status(self)
    Panel.label(fonts.body, text, width/2, 332, 15, color, width - 40, "center")
    button(self, "CLOSE", "Schließen", 16, 120)
    if #self.errands.goals > 0 then button(self, "BACK", "Pakete zurückgeben", width - 196, 180) end
    overlay.pop()
end

return Menu
