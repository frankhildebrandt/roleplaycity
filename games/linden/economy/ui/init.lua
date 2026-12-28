local Panel = require("games.linden.ui.panel")
local Bank = require("games.linden.economy.ui.bank")
local Items = require("games.linden.economy.ui.items")
local Market = require("games.linden.economy.ui.market")
local Inventory = require("games.linden.economy.ui.session")
Inventory.__index = Inventory
Inventory.draw = require("games.linden.economy.ui.draw")
Inventory.tabs = {"Taschen", "Geld", "Schlüssel", "Vor Ort"}
local pages = {"bags", "wallet", "keys", "locality"}

function Inventory.new(editor)
    local self = setmetatable({editor = editor, request = "view"}, Inventory)
    self:select(1)
    return self
end

function Inventory:select(tab)
    self.tab = (tab-1) % #pages + 1
    self.page, self.note = {kind = pages[self.tab], row = 1}, nil
end

function Inventory:open(kind, value)
    self.page, self.note = {kind = kind, value = value, parent = self.page, row = 1}, nil
end

function Inventory:back()
    if not self.page.parent then
        self.editor.inventory = nil
        return
    end
    self.page, self.note = self.page.parent, nil
end

function Inventory:add(name, detail, value, action)
    self.rows[#self.rows+1] = {name = name, detail = detail, value = value, action = action}
end

-- Derive the visible rows from the last confirmed state. The local clock is only a display aid.
function Inventory:layout()
    local page = self.page
    self.rows, self.confirm, self.primary, self.hint = {}, nil, nil, nil
    if self.state then
        self.elapsed = math.max(0, math.floor(clock.now() - self.at))
        local build = Items[page.kind] or Bank[page.kind] or Market[page.kind]
        build(self, page.value)
    else
        self.title = "Inventar"
        self:add("Bestand abrufen", "Geld und Besitz werden vom Server geladen.", nil, function() self.request = "view" end)
    end
    local count = #self.rows
    page.row = math.min(count, page.row)
    local layout = Panel.layout(#self.tabs, math.min(6, count))
    local visible = #layout.rows
    self.first = math.max(1, math.min(page.first or 1, page.row, count - visible + 1), page.row-visible+1)
    page.first = self.first
    return layout
end

function Inventory:activate()
    local row = self.rows[self.page.row]
    local action = self.confirm or row and row.action
    if action then
        self.note = nil
        return action()
    end
end

function Inventory:control()
    local pressed = input.pressed
    if pressed(string.byte("I")) then return self.editor:cancel() end
    local x, y = input.position()
    local click = input.clicked(0)
    if pressed(string.byte("B")) or click and Panel.hit(self.editor.sheet:switch(), x, y) then
        self.editor.inventory = nil
        return
    end
    if self.pending or self.request then return end
    if pressed(key.escape) then return self:back() end
    if self.page.kind == "amount" then Bank.type(self) end
    local layout = self:layout()
    if self.state then
        if pressed(key.tab) or pressed(string.byte("E")) then return self:select(self.tab+1) end
        if pressed(string.byte("Q")) then return self:select(self.tab-1) end
        if click then
            for i, area in ipairs(layout.tabs) do if Panel.hit(area, x, y) then return self:select(i) end end
        end
    end
    local page, wheel = self.page, input.wheel()
    if pressed(key.up) or wheel > 0 then page.row = (page.row-2) % #self.rows + 1 end
    if pressed(key.down) or wheel < 0 then page.row = page.row % #self.rows + 1 end
    if pressed(key.enter) or pressed(key.space) then return self:activate() end
    if not click then return end
    if Panel.hit(layout.back, x, y) then return self:back() end
    if Panel.hit(layout.next, x, y) then return self:activate() end
    for i, area in ipairs(layout.rows) do
        if Panel.hit(area, x, y) then
            page.row = self.first + i - 1
            if self.rows[page.row].action then return self:activate() end
        end
    end
end

return Inventory
