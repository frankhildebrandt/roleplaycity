-- The window of a trade. It shows the own bags like the inventory, next to them both sides of the table. Clicks only ask the
-- server, and everything on the table is what the server answered.
local Bank = require("games.linden.economy.ui.bank")
local Carried = require("games.linden.economy.carried")
local Inventory = require("games.linden.economy.ui")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local Menu = require("games.linden.economy.ui.menu")
local layout = require("games.linden.trade.layout")
local Pointer = require("games.linden.trade.pointer")
-- "rest" is how many seconds the keys of the quick bar wait.
local Window = setmetatable({rest = 1, layout = layout, draw = require("games.linden.trade.view")}, {__index = Inventory})
Window.__index = Window

-- "alone" closes the wardrobe with the table, otherwise whatever was open before comes back.
function Window.enter(editor, trade, alone)
    local before = editor.inventory
    editor.inventory = setmetatable({
        editor = editor, trade = trade, before = before, alone = alone, cart = {}, near = {}, shelves = {}, container = "pocket",
        page = {kind = "trade", row = 4},
    }, Window)
end

-- The rest of an amount that somebody was typing must not reach the quick bar.
function Window.leave(editor)
    local window = editor.inventory
    if window.amount then editor.session.inbox.keysRest = clock.now() + Window.rest end
    if window.alone then return editor:finish() end
    editor.inventory = window.before
    if window.before then
        window.before.drag, window.before.menu, window.before.pending = nil, nil, nil
        window.before:refresh()
    end
end

-- The answer with the own things changes nothing about the page.
function Window:select()
    self.drag, self.menu = nil, nil
end

function Window:ask(message)
    self:tell("trade " .. message)
end

-- The thing somebody chose before they asked for the trade lies on the table first.
local function begin(ui, inbox)
    local thing = inbox.bait
    inbox.bait = nil
    local bag = thing and thing.peer == ui.trade.id and Carried.container(ui.state, thing.kind)
    local there = bag and bag.slots[thing.slot]
    if there and there.id == thing.id then ui:ask(("put %s %d 0"):format(thing.kind, thing.slot)) end
end

function Window:sync(session)
    if not (self.state or self.request or self.pending) then self.request = "view" end
    Inventory.sync(self, session)
    if self.state then begin(self, session.inbox) end
end

-- Take the typed amount over. Nothing typed takes the cash back.
function Window:pay()
    local text, cash = self.amount, self.trade.mine.cash
    local cents = text:find("[1-9]") and Money.parse(text) or not text:find("[^0,]") and 0
    self.amount = nil
    if not cents then self.note = "Gib einen Betrag ein, z. B. 12,50." return end
    if cents > self.state.cash then self.note = "So viel Bargeld hast du nicht dabei." return end
    if cents ~= cash then self:ask("cash " .. cents) end
end

-- A digit starts an amount wherever the cursor is. Returns whether the keys belong to the amount.
local function typing(ui, l, x, y)
    local active = ui.amount ~= nil
    ui.amount = ui.amount or ""
    Bank.type(ui)
    if not active and not ui.amount:find("^%d") then ui.amount = nil end
    if not ui.amount then return end
    if input.pressed(key.escape) or input.clicked(1) then ui.amount = nil
    elseif input.pressed(key.enter) or input.clicked(0) and not Panel.hit(l.cash, x, y) then ui:pay() end
    return true
end

function Window:control()
    local x, y = input.position()
    local l = self:layout()
    if self.menu then return Menu.control(self, l, x, y) end
    if self.drag then return Pointer.drag(self, l, x, y) end
    if self.state and typing(self, l, x, y) then return end
    if input.pressed(key.escape) or input.pressed(key.tab) then return self:ask("close") end
    local cell = l:focus(self.page)
    if input.pressed(key.enter) or input.pressed(key.space) then return Pointer.choose(self, cell) end
    if input.clicked(0) or input.clicked(1) then Pointer.press(self, l, x, y) end
end

return Window
