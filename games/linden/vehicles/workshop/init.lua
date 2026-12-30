local Tuning = require("games.linden.vehicles.tuning")
local Stage = require("games.linden.vehicles.workshop.stage")
local Menu = require("games.linden.vehicles.workshop.menu")
local Tabs = require("games.linden.vehicles.workshop.tabs")
local Workshop = {}
Workshop.__index = Workshop
local notes = {
    error = "Speichern fehlgeschlagen. Nichts bezahlt.", funds = "Guthaben reicht nicht aus.",
    busy = "Bitte anhalten und erneut versuchen.", changed = "Guthaben aktualisiert. Bitte erneut prüfen.",
    space = "Kein Platz für den Aufbau. Bitte umparken.", invalid = "Umbau nicht möglich.",
}

function Workshop.new(car, hud)
    return setmetatable({
        hud = hud, source = car, stage = Stage.new(car), base = car.fit, original = car.code,
        tabs = Tabs.list(car.spec), tab = 1, page = 1, payment = "bank",
    }, Workshop)
end

function Workshop:request(inbox)
    inbox.economy, self.waiting = nil, "view"
    self.hud:send("econ view")
end

function Workshop:sync(inbox)
    local reply = inbox.economy
    if reply == self.reply or not reply then return end
    self.reply, self.waiting = reply, nil
    self.account, self.note = reply.state, notes[reply.status]
    if not self.account then return end
    local pristine = self.stage.car.code == self.original
    local garage = self.account.garage
    local code = garage and garage[self.source.kind] or Tuning.stock
    self.original, self.base = code, Tuning.decode(self.source.spec, code)
    if pristine or reply.status == "tuned" then Tuning.apply(self.stage.car, code) end
    if reply.status == "tuned" then
        self.note = "Umbau für dieses Modell gespeichert."
    end
    self.review = nil
end

function Workshop:price()
    return Tuning.price(self.base, self.stage.car.fit)
end

function Workshop:choose(field, value)
    if self.waiting == "save" or self.review then return end
    local car = self.stage.car
    local fit = Tuning.decode(car.spec, car.code)
    fit[field] = value
    if field == "glow" and fit.pulse == 0 then fit.pulse = 1 end
    local code = Tuning.encode(fit)
    if code ~= car.code then Tuning.apply(car, code) end
    self.note = nil
end

function Workshop:press(id, inbox)
    local car = self.stage.car
    if id == "back" then
        if self.review and not self.waiting then self.review = nil else self.hud:dismiss() end
        return
    end
    if self.waiting or not id then return end
    if id == "next" then
        if not self.account then return self:request(inbox) end
        if self.original == car.code then return self.hud:dismiss() end
        if not self.review then
            self.review, self.note = true, nil
        elseif self:price() > self.account[self.payment] then
            self.note = notes.funds
        else
            self.waiting, self.note, inbox.economy = "save", nil, nil
            self.hud:send(("econ %d tune %d %s %s"):format(self.account.revision, car.id, car.code, self.payment))
        end
    elseif self.review then
        if id == "cash" or id == "bank" then self.payment, self.note = id, nil end
    elseif id == "undo" then
        Tuning.apply(car, self.original)
        self.note = nil
    elseif id == "roof" and car.spec.roof then
        if self.stage.open == nil then self.stage.open = car.roof >= 0.5 end
        self.stage.open = not self.stage.open
    elseif id == "page" then
        self.page = 3-self.page
    elseif type(id) == "table" then
        if id.tab then self.tab, self.note = id.tab, nil
        else self:choose(id.field, id.value) end
    end
end

function Workshop:control(view, dt)
    if view.me.state.car ~= self.source.id or self.source.driver ~= view.me.id or self.source.speed ~= 0 then
        return self.hud:dismiss()
    end
    self:sync(view.inbox)
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("K")) then return self:press("back", view.inbox) end
    local stage = self.stage
    if stage.open ~= nil then
        stage.car.roof = math.min(1, math.max(0, stage.car.roof + (stage.open and dt or -dt)/3))
    end
    local x, y = input.position()
    local l = self.layout
    if not l then return end
    if input.clicked(0) then
        local id = Menu.hit(self, x, y)
        if id then return self:press(id, view.inbox) end
        self.drag = x < l.stage
    end
    if not input.mouse(0) then self.drag = nil end
    local dx, dy = input.delta()
    local turn = (input.down(key.right) and 1 or 0) - (input.down(key.left) and 1 or 0)
    stage:orbit(self.drag and dx * 0.009 or turn * dt * 1.5, self.drag and dy * 0.006 or 0,
        x < l.stage and input.wheel() or 0)
end

function Workshop:render(renderer)
    self.layout = Menu.layout(self)
    self.stage:render(renderer, self.layout)
end

function Workshop:draw()
    Menu.draw(self, self.hud.fonts)
end

return Workshop
