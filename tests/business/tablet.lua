local App = require("games.linden.business.app")
local Fixture = require("tests.business.fixture")
local Actions = require("games.linden.economy.actions")
local Money = require("games.linden.economy.money")
local Tablet = {}
Tablet.__index = Tablet

function Tablet.new(f, p, render)
    local inbox = {order = {}, business = p.mail}
    for _, peer in pairs(p.contacts) do
        table.insert(inbox.order, {name = peer.characterName, number = peer.number, slot = peer.id})
    end
    local hud = {scroll = 0}
    function hud:send(data)
        assert(data:sub(1, 9) == "business ")
        self.sent = (self.sent or 0) + 1
        if self.hold then return end
        f.sim.tick = f.sim.tick + 30
        f.service:receive(p, data:sub(10))
    end
    return setmetatable({view = {me = p, inbox = inbox}, hud = hud, draw = render}, Tablet)
end

function Tablet:press(id, capture)
    local frame = self:draw()
    for _, area in ipairs(frame.areas) do
        if area.id == "@" .. id then
            App.press(id, self.view, self.hud)
            return self:draw(capture)
        end
    end
    error("Missing button " .. id .. " on " .. self.view.me.mail.desk.page.id)
end

function Tablet:type(value, enter)
    local previous, keys = input, key
    key = {enter = 1, backspace = 2}
    local codes = type(value) == "table" and value or {value:byte(1, -1)}
    input = {
        pressed = function(code) return code == key.enter and enter end, repeated = function() return false end,
        codepoint = function() return table.remove(codes, 1) or 0 end, command = function() return false end,
    }
    assert(App.control(self.view, self.hud, 1/60))
    input, key = previous, keys
    self:draw()
end

-- Drive the same public button and keyboard hooks at both tablet sizes.
function Tablet.exercise(render)
    local f = Fixture.new()
    local a, b, c, seller = f:join(1, "Mira"), f:join(2, "Emil"), f:join(3, "Lea"), f:join(4, "Jan")
    f:connect(a, b)
    f:connect(a, c)
    f:connect(a, seller)
    assert(Actions.apply(seller.economy, "cafe", "buy pastry bank") == "bought")
    local boss, courier, customer = Tablet.new(f, a, render), Tablet.new(f, b, render), Tablet.new(f, c, render)
    local supplier = Tablet.new(f, seller, render)
    boss:press("found")
    boss:type("Miras K")
    boss:type({252})
    boss:type("stenkorb", true)
    assert(not a.mail.state.firm)
    boss:press("commit", "betrieb")
    assert(a.mail.state.firm.name == "Miras Küstenkorb")
    boss:press("tab bank")
    boss:press("deposit")
    boss:type("5,00", true)
    assert(a.economy.bank == Money.bank)
    boss:press("commit", "konto")
    assert(a.economy.bank == Money.bank - 500)
    boss:press("tab team")
    boss:press("hire")
    boss:press("contact " .. b.number)
    boss:type("1,50")
    boss:press("next")
    boss:press("commit")
    courier:press("order 1", "vertrag")
    assert(not b.mail.state.job)
    courier:press("accept")
    assert(b.mail.state.job.wage == 150)
    boss:press("tab goods", "lager")
    boss:press("later")
    boss:press("earlier")
    boss:press("good bread")
    boss:press("store")
    boss:press("plus")
    boss:press("minus")
    boss:press("next")
    boss:press("commit")
    assert(not a.economy.pocket.bread)
    boss:press("good bread")
    boss:press("take")
    boss:press("next")
    boss:press("commit")
    assert(a.economy.pocket.bread == 1)
    boss:press("tab overview")
    boss:press("buy")
    boss:press("good pastry")
    boss:press("contact " .. seller.number)
    boss:type("2,70", true)
    boss:press("commit")
    supplier:press("order 2", "einkauf")
    supplier:press("accept")
    boss:press("order 2")
    boss:press("deliver")
    assert(not seller.economy.pocket.pastry and a.mail.state.firm.stock.pastry.count == 1)
    boss:press("tab overview")
    boss:press("sell")
    boss:press("good pastry")
    boss:press("contact " .. c.number)
    boss:press("worker")
    boss:press("worker 1")
    boss:type("6,20")
    boss:press("next", "angebot")
    boss:press("commit")
    customer:press("order 3", "bestellung")
    customer:press("accept")
    courier:press("order 3", "lieferung")
    courier:press("deliver")
    assert(b.economy.bank == Money.bank + 150 and c.economy.pocket.pastry == 1)
    assert(a.mail.state.firm.bank == 700 and seller.economy.bank == Money.bank + 60)
    boss:press("tab overview")
    boss:press("bill")
    boss:press("contact " .. c.number)
    boss:type("Tisch decken", true)
    boss:type("4,50", true)
    boss:press("commit")
    customer:press("order 4", "rechnung")
    customer:press("accept")
    assert(c.economy.bank == Money.bank - 1070 and a.mail.state.firm.bank == 1150)
    boss:press("tab bank")
    boss:press("withdraw")
    boss:type("2,")
    f:act(c, "found Leas Betrieb", "founded")
    f:act(c, "bill " .. a.number .. " 600 Lieferung", "sent")
    boss:type("50")
    boss:press("next")
    assert(a.mail.desk.page.value.command == "withdraw 250")
    f:act(c, "cancel 5", "cancelled")
    App.press("commit", boss.view, boss.hud)
    assert(a.mail.state.firm.bank == 1150)
    return boss
end

return Tablet
