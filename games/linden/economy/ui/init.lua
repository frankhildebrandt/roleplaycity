local Carried = require("games.linden.economy.carried")
local Closure = require("games.linden.editor.coat_closure")
local Goods = require("games.linden.economy.goods")
local Panel = require("games.linden.ui.panel")
local Bank = require("games.linden.economy.ui.bank")
local Grid = require("games.linden.economy.ui.grid")
local Items = require("games.linden.economy.ui.items")
local Layout = require("games.linden.economy.ui.layout")
local Market = require("games.linden.economy.ui.market")
local Menu = require("games.linden.economy.ui.menu")
local Offer = require("games.linden.trade.offer")
local Pointer = require("games.linden.economy.ui.pointer")
local Shop = require("games.linden.economy.ui.shop")
local Inventory = require("games.linden.economy.ui.session")
Inventory.__index = Inventory
Inventory.draw = require("games.linden.economy.ui.draw")
Inventory.tabs = {"Taschen", "Geld", "Schlüssel", "Vor Ort"}
local pages = {"bags", "wallet", "keys", "locality"}

function Inventory.new(editor, bag)
    local self = setmetatable({
        editor = editor, request = bag and "view " .. bag or "view", wanted = bag, cart = {}, near = {}, shelves = {},
        container = "pocket",
    }, Inventory)
    self:select(1)
    return self
end

function Inventory:select(tab)
    self.drag, self.menu = nil, nil
    self.tab = (tab-1) % #pages + 1
    self.page, self.note = {kind = pages[self.tab], row = 1}, nil
end

function Inventory:open(kind, value)
    self.drag, self.menu = nil, nil
    self.page, self.note = {kind = kind, value = value, parent = self.page, row = 1}, nil
end

-- Show what is inside a row or a bag. One on the ground has to be asked for.
function Inventory:look(r)
    if not r.key or (Goods[r.id] or {}).sealed then return end
    if r.kind == "ground" and not (self.state.ground and self.state.ground.key == r.key) then
        self.request, self.wanted = "view " .. r.key, r.key
        return
    end
    self.container = r.key
end

-- Where a thing of the list or the grid belongs: to the person, the locker or the ground.
function Inventory:root(r)
    local _, root = Carried.container(self.state, r.kind)
    return root
end

function Inventory:foreign(r)
    local root = self:root(r)
    return root == "locker" or root == "ground" or r.kind == "ground"
end

function Inventory:back()
    if not self.page.parent then return self.editor:cancel() end
    self.page, self.note = self.page.parent, nil
end

function Inventory:add(name, detail, value, action, icon)
    self.rows[#self.rows+1] = {name = name, detail = detail, value = value, action = action, icon = icon}
end

-- Derive geometry and actions from the last confirmed state and the local, unpaid basket.
function Inventory:layout()
    local page = self.page
    self.rows, self.confirm, self.primary, self.hint = {}, nil, nil, nil
    local l = Layout.new(#self.tabs, self.state and Shop.active(self), page.kind == "bags")
    if self.state then
        self.elapsed = math.max(0, math.floor(clock.now() - self.at))
        if l.market then
            Shop.layout(self, l)
        elseif page.kind == "bags" then
            Grid.layout(self, l)
        else
            local build = Items[page.kind] or Bank[page.kind] or Market[page.kind]
            build(self, page.value)
        end
    else
        self.title = "Inventar"
        self:add("Bestand abrufen", "Geld und Besitz werden vom Server geladen.", nil, function() self.request = "view" end)
    end
    if #l.cells > 0 then page.row = math.min(#l.cells, page.row) else l:list(page, #self.rows) end
    return l
end

function Inventory:activate()
    local row = self.rows[self.page.row]
    local action = self.confirm or row and row.action
    if action then
        self.note = nil
        return action()
    end
end

local function list(ui, l, x, y)
    local page, wheel, pressed = ui.page, input.wheel(), input.pressed
    if pressed(key.up) or wheel > 0 then page.row = (page.row-2) % #ui.rows + 1 end
    if pressed(key.down) or wheel < 0 then page.row = page.row % #ui.rows + 1 end
    if pressed(key.enter) or pressed(key.space) then return ui:activate() end
    if not input.clicked(0) then return end
    if Panel.hit(l.back, x, y) then return ui:back() end
    if Panel.hit(l.next, x, y) then return ui:activate() end
    for i, area in ipairs(l.rows) do
        if Panel.hit(area, x, y) then
            page.row = page.first + i - 1
            if ui.rows[page.row].action then return ui:activate() end
        end
    end
end

-- A menu or a drag still names the old field once somebody else has changed the open bag, so both end.
local function follow(ui)
    if ui.menu and ui.menu.valid and not ui.menu.valid() then ui.menu = nil end
    local ground = ui.state and ui.state.ground
    local seen = ground and ground.key .. "." .. tostring(ui.state.groundRevision)
    if seen ~= ui.seen then ui.drag, ui.menu, ui.seen = nil, nil, seen end
end

function Inventory:control()
    local pressed, click = input.pressed, input.clicked(0)
    local x, y = input.position()
    follow(self)
    if pressed(key.tab) then return self.editor:cancel() end
    if pressed(string.byte("P")) then self.editor.inventory = nil return end
    if not self.pending and not self.request and self.page.kind == "amount" then Bank.type(self) end
    local l = self:layout()
    if self.menu then return Menu.control(self, l, x, y) end
    if self.drag then return Pointer.drag(self, l, x, y) end
    if click and Panel.hit(l.close, x, y) then return self.editor:cancel() end
    if click and Panel.hit(l.switch, x, y) then self.editor.inventory = nil return end
    if self.pending or self.request then return end
    if pressed(key.escape) then
        if self.page.kind == "locality" and next(self.cart) then self.cart, self.note = {}, nil return end
        return self:back()
    end
    if self.state then
        if pressed(string.byte("E")) then return self:select(self.tab+1) end
        if pressed(string.byte("Q")) then return self:select(self.tab-1) end
        if click then
            for i, area in ipairs(l.tabs) do if Panel.hit(area, x, y) then return self:select(i) end end
        end
    end
    if l.jacket and l.jacket.label and (pressed(string.byte("V")) or click and Panel.hit(l.jacket, x, y)) then
        Closure.toggle(self.editor)
        self.note = "Jacke geändert · P zur Garderobe, Eingabe zum Anziehen"
        return
    end
    if l.deal and (pressed(string.byte("H")) or click and Panel.hit(l.deal, x, y)) then
        self.menuX, self.menuY, self.note = l.deal.x, l.deal.y, nil
        return Offer.ask(self, self.partners)
    end
    if #l.cells == 0 then return list(self, l, x, y) end
    local cell = l:focus(self.page)
    if pressed(key.enter) or pressed(key.space) then return Pointer.choose(self, l, cell) end
    if click or input.clicked(1) then Pointer.press(self, l, x, y) end
end

return Inventory
