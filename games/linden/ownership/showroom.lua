-- The counter of a dealer: choose a model and its paint on the stage, pay from the account, or have an own car brought
-- to the door.
local Dealers = require("games.linden.ownership.dealers")
local Garages = require("games.linden.ownership.garages")
local Menu = require("games.linden.ownership.menu")
local Ledger = require("games.linden.economy.ledger")
local Stage = require("games.linden.vehicles.workshop.stage")
local Tuning = require("games.linden.vehicles.tuning")
local models = require("games.linden.vehicles.catalog")
local Showroom = {}
Showroom.__index = Showroom

local notes = {
    delivered = "Gekauft. Der Wagen steht draußen bereit.", error = "Speichern fehlgeschlagen. Nichts bezahlt.",
    funds = "Das Guthaben auf dem Konto reicht nicht.", changed = "Preis oder Guthaben geändert. Bitte erneut prüfen.",
    far = "Bitte näher an den Schalter gehen.", full = "Alle Übergabeplätze sind belegt. Nichts bezahlt.",
    sold = "Gerade ist kein Kennzeichen dieser Bauart frei.", busy = "Gerade nicht möglich. Bitte kurz warten.",
    invalid = "Dieses Angebot gibt es nicht mehr.",
}
local first = 17                                      -- the paint a model is shown in at first

function Showroom.open(hud, view, dealer)
    local self = setmetatable({hud = hud, inbox = view.inbox, dealer = dealer, tab = 1, page = 1, paint = first}, Showroom)
    self:show(dealer.stock[1])
    self:send("view")
    return self
end

-- Keep the angle of the stage while somebody looks through the models.
function Showroom:show(kind)
    local yaw, fit = self.stage and self.stage.car.yaw, Tuning.decode(models[kind], Tuning.stock)
    fit.paint, self.kind = self.paint, kind
    self.stage = Stage.new({spec = models[kind], id = 0, kind = kind, model = 1, plate = "", roof = 0, code = Tuning.encode(fit)})
    self.stage.car.yaw = yaw or self.stage.car.yaw
end

function Showroom:price()
    return Dealers.price(self.dealer, self.kind)
end

-- The own and the borrowed cars that wait in this garage.
function Showroom:waiting()
    local list = {}
    for _, entry in ipairs(self.inbox.cars.list) do
        if entry.garage == self.dealer.id and not entry.car then list[#list + 1] = entry end
    end
    return list
end

function Showroom:send(action)
    self.busy, self.last = true, self.inbox.economy
    Ledger.expect(self.inbox, action)
    self.hud:send("econ " .. action)
end

function Showroom:sync()
    local answer, reply = self.inbox.economy, self.inbox.cars.reply
    if answer and answer ~= self.last and not answer.key then
        self.last, self.busy, self.review = answer, nil, nil
        self.account, self.note = answer.state or self.account, notes[answer.status]
        self.done = answer.status == "delivered"
    end
    if self.fetching and reply ~= self.fetching.last then
        self.fetching, self.busy = nil, nil
        self.note, self.done = reply.reason or "Der Wagen steht draußen bereit.", reply.done ~= nil
    end
end

local function buy(self)
    if not self.account then return end
    if self.account.bank < self:price() then self.note = notes.funds return end
    if not self.review then self.review, self.note = true, nil return end
    self:send(("%d car %s %d %d %d"):format(self.account.revision, self.dealer.id, self.kind, self.paint, self:price()))
end

function Showroom:press(action)
    if not action then return end
    if action == "back" and self.review and not self.busy then self.review = nil return end
    if action == "back" or self.done then return self.hud:dismiss() end
    if self.busy then return end
    if action == "next" then return buy(self) end
    if self.review then return end
    self.note = nil
    if action == "page" then self.page = 3 - self.page
    elseif action.tab then self.tab = action.tab
    elseif action.kind then self:show(action.kind)
    elseif action.paint then
        self.paint = action.paint
        self:show(self.kind)
    elseif action.fetch then
        self.busy, self.fetching = true, {last = self.inbox.cars.reply}
        self.hud:send("cars fetch " .. action.fetch)
    end
end

function Showroom:control(view, dt)
    if Garages.at(view.me) ~= self.dealer then return self.hud:dismiss() end
    self:sync()
    if not window.focused() then return end
    if input.pressed(key.escape) then return self:press("back") end
    if input.pressed(key.enter) and self.tab < 3 then return self:press("next") end
    local l = self.layout
    if not l then return end
    local x, y = input.position()
    if input.clicked(0) then
        local action = Menu.hit(self, x, y)
        if action then return self:press(action) end
        self.drag = x < l.stage
    end
    if not input.mouse(0) then self.drag = nil end
    local dx, dy = input.delta()
    local turn = (input.down(key.right) and 1 or 0) - (input.down(key.left) and 1 or 0)
    self.stage:orbit(self.drag and dx * 0.009 or turn * dt * 1.5, self.drag and dy * 0.006 or 0, x < l.stage and input.wheel() or 0)
end

function Showroom:render(renderer)
    self.layout = Menu.layout()
    self.stage:render(renderer, self.layout)
end

function Showroom:draw()
    Menu.draw(self, self.hud.fonts)
end

return Showroom
