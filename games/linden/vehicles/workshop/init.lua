-- The drawing board for one car. Everything is tried on a copy, and the server builds it into the real car at once.
local Tuning = require("games.linden.vehicles.tuning")
local Setting = require("games.linden.vehicles.tuning.setting")
local Reach = require("games.linden.garage.reach")
local Stage = require("games.linden.vehicles.workshop.stage")
local Menu = require("games.linden.vehicles.workshop.menu")
local Tabs = require("games.linden.vehicles.workshop.tabs")
local Workshop = {}
Workshop.__index = Workshop

function Workshop.new(car, hud, inbox)
    return setmetatable({
        hud = hud, source = car, stage = Stage.new(car), base = car.fit, original = car.code, reply = inbox.garage.reply,
        tabs = Tabs.list(car.spec), tab = 1, page = 1,
    }, Workshop)
end

-- Whether this person may still work on this car.
local function open(self, view)
    local garage, car = view.inbox.garage, self.source
    return garage.role and view.world.vehicles.list[car.id] == car and Reach.still(car) and Reach.near(view.world, view.me, car)
end

-- The new code arrives with the car itself. Whoever has not changed anything yet follows it.
local function follow(self)
    local code = self.source.code
    if code == self.original then return end
    if self.stage.car.code == self.original then Tuning.apply(self.stage.car, code) end
    self.original, self.base, self.review = code, self.source.fit, nil
end

function Workshop:sync(inbox)
    follow(self)
    local reply = inbox.garage.reply
    if reply == self.reply then return end
    self.reply, self.waiting, self.review = reply, nil, nil
    self.note = reply.reason or "Eingebaut und protokolliert."
end

-- A guide for the bill that the mechanic writes. The game itself charges nothing.
function Workshop:price()
    return Tuning.price(self.base, self.stage.car.fit)
end

function Workshop:choose(field, value)
    if self.waiting or self.review then return end
    local car = self.stage.car
    local fit = Tuning.decode(car.spec, car.code)
    fit[field] = value
    if field == "glow" and fit.pulse == 0 then fit.pulse = 1 end
    local code = Tuning.encode(fit)
    if code ~= car.code then Tuning.apply(car, code) end
    self.note = nil
end

-- Move a slider by steps, never beyond its ends.
function Workshop:nudge(key, steps)
    local field = Setting.field(key)
    self:choose(key, math.max(field.low, math.min(field.high, self.stage.car.fit[key] + steps)))
end

local function save(self)
    local car = self.stage.car
    if self.original == car.code then return self.hud:dismiss() end
    if not self.review then
        self.review, self.note = true, nil
        return
    end
    self.waiting, self.note = true, nil
    self.hud:send(("garage fit %d %s %s"):format(self.source.id, self.original, car.code))
end

function Workshop:press(id)
    local car = self.stage.car
    if id == "back" then
        if self.review and not self.waiting then self.review = nil else self.hud:dismiss() end
        return
    end
    if self.waiting or not id then return end
    if id == "next" then return save(self) end
    if self.review then return end
    if id == "undo" then
        Tuning.apply(car, self.original)
        self.note = nil
    elseif id == "roof" and car.spec.roof then
        if self.stage.open == nil then self.stage.open = car.roof >= 0.5 end
        self.stage.open = not self.stage.open
    elseif id == "page" then
        self.page = 3-self.page
    elseif id.tab then self.tab, self.note = id.tab, nil
    elseif id.steps then self:nudge(id.field, id.steps)
    elseif id.slide then self.slide = id
    else self:choose(id.field, id.value) end
end

-- The mouse holds a slider until the button is released.
local function slide(self, x)
    if not input.mouse(0) then self.slide = nil end
    local held = self.slide
    if not held then return end
    local field = Setting.field(held.field)
    local share = math.max(0, math.min(1, (x - held.x) / held.w))
    local value = field.low + share * (field.high - field.low)
    self:choose(held.field, math.max(field.low, 5 * math.floor(value / 5 + 0.5)))
end

function Workshop:control(view, dt)
    if not open(self, view) then return self.hud:dismiss() end
    self:sync(view.inbox)
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("K")) then return self:press("back") end
    local stage = self.stage
    if stage.open ~= nil then
        stage.car.roof = math.min(1, math.max(0, stage.car.roof + (stage.open and dt or -dt)/3))
    end
    local x, y = input.position()
    local l = self.layout
    if not l then return end
    if input.clicked(0) then
        local id = Menu.hit(self, x, y)
        if id then self:press(id) else self.drag = x < l.stage end
    end
    slide(self, x)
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
