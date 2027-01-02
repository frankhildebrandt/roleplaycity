local Hud = require("games.linden.devices.actions")
local Config = require("games.linden.devices.config")
local display = require("games.linden.devices.display")
local Map = require("games.linden.map")
local Icons = require("games.linden.devices.icons")
local Apps = require("games.linden.devices.apps")
local Own = require("games.linden.jobs.own")
local Memory = require("games.linden.devices.memory")
local Parking = require("games.linden.ownership.parking")
local Phonebook = require("games.linden.social.phonebook")
local Diving = require("games.linden.diving.hud")
local Direction = require("games.linden.gamemaster.inbox")
local Store = require("games.linden.dancing.store")
local DanceBar = require("games.linden.dancing.bar")
local Surroundings = require("games.linden.police.surroundings")
Hud.__index = Hud
Hud.screens = {elevator = true, bus = true, garage = true, service = true, phone = true, tablet = true, computer = true,
               map = true, help = true, police = true}
-- What nobody opens with their hands in cuffs or while the figure is hidden.
local hands = {garage = true, service = true, phone = true, tablet = true, computer = true}

function Hud.new(fonts, dispatch, config)
    return setmetatable({
        fonts = fonts, dispatch = dispatch, map = Map.new(fonts), notifications = Config.notifications,
        memory = Memory.new(config), dances = Store.open(config), sheets = {},
    }, Hud)
end

-- What an app remembers while the phone is put away, such as a running timer or a half typed number.
function Hud:sheet(app)
    self.sheets[app] = self.sheets[app] or {}
    return self.sheets[app]
end

-- Ask the sound system for one short sound.
function Hud:chime(name)
    self.tone = {name = name, at = clock.now()}
end

local function leave(self)
    local screen = Apps.screens[self.app]
    if screen and screen.leave then screen.leave(self) end
end

-- A new connection or another figure starts over. The timer keeps running, and the drafts of a game master stay. So do
-- unsent mails, as long as the address is the same.
function Hud:reset()
    self.metrics = nil
    self.last, self.lastCall, self.meeting, self.audio = nil, nil, nil, nil
    self:dismiss(true)
    local mail = self.sheets.mail
    self.sheets = {clock = self.sheets.clock, gamemaster = self.sheets.gamemaster,
                   mail = mail and {owner = mail.owner, drafts = mail.drafts}}
end

function Hud:dismiss(disconnected)
    leave(self)
    if self.device and not self.preview and not self.admin and not self.counter and not disconnected then self:send("device 0") end
    self.preview, self.counter, self.admin, self.desk = nil, nil, nil, nil
    self.map:cancel()
    self.device, self.app, self.number, self.frame, self.peekBox = nil, nil, nil, nil, nil
    self.banner, self.alert, self.sent, self.scrollAnchor = nil, nil, nil, nil
end

-- The map opens on a pin, else on the last meeting point or the closest recipient of a parcel. With false it shows none.
function Hud:show(app, view, number, pin)
    local screen, from = Apps.screens[app], {app = self.app, number = self.number}
    if screen and screen.launch then return screen.launch(view, self) end
    if not Apps.available(app, view) then app, screen = "home", nil end
    if self.desk and app == "home" then return self:dismiss() end
    leave(self)
    self.map:cancel()
    self.frame, self.alert, self.peekBox, self.banner, self.scroll = nil, nil, nil, nil, 0
    self.scrollAnchor = nil
    local inbox = view.inbox
    if app == "call" and not inbox.call then app = "messages" end
    if app == "thread" and not Phonebook.open(inbox, number) then app = "messages" end
    if app == "call" then number = inbox.call.contact.number end
    local device = self.device
    if screen and screen.device then device = screen.device end
    if app == "call" then device = "phone" end
    if device ~= self.sent then
        self:send(device == "phone" and "device 1" or "device 2")
        self.sent, self.page = device, 1
    end
    self.app, self.device, self.number = app, device, number
    screen = Apps.screens[app]
    if screen and screen.open then screen.open(view, self, from) end
    if app == "map" then
        self.meeting = pin or self.meeting
        local errands = pin ~= false and inbox.errands
        local mark = self.meeting or errands and errands:nearest(view.me)
        self.map.freight = inbox.errands and #inbox.errands.goals > 0
        if mark then self.map:locate(mark, view.me) else self.map:open(view.me) end
    end
end

-- Open the drawing board for a car, from its seat or from the tablet next to it.
function Hud:tune(car, inbox)
    if not inbox.garage.role then return inbox:notify("Tiefgang 12", "Umbauten macht die Werkstatt in der Pilot Avenue auf Klint.") end
    if car.speed ~= 0 then return inbox:notify("Werkstatt", "Halte zuerst an und drücke nochmals K.") end
    self:dismiss()
    self.preview = require("games.linden.vehicles.workshop").new(car, self, inbox)
    self.device, self.app = "garage", "garage"
end

-- A duty computer shows the app of its station and nothing else. Nobody holds a tablet meanwhile.
function Hud:sit(view)
    self.device, self.sent, self.desk = "tablet", "tablet", true
    self:show(Own.base(view) == 3 and "tuning" or "files", view)
end

function Hud:launch(action, view)
    local inbox = view.inbox
    if not inbox then return end
    if view.me.state.cuffs and hands[action] then return inbox.police:say("Mit Handschellen geht das nicht.") end
    if hands[action] and Direction.hidden(inbox) then return inbox.police:say("Unsichtbar geht das nicht.") end
    if action == "police" then
        if not Surroundings.ready(view) then return end
        local menu = require("games.linden.police.menu").open(self, view)
        if #menu.list == 0 then return inbox.police:say("Hier ist gerade nichts zu tun.") end
        self.device, self.app, self.counter = action, action, menu
        return
    end
    if action == "elevator" then
        self.device, self.app = action, action
        self.counter = require("games.linden.klint.kcpd.menu").open(self, view.me)
        return
    end
    if action == "bus" then
        local stop = require("games.linden.klint.transit.routes").near(view.me)
        if stop then
            self.device, self.app = "bus", "bus"
            self.counter = require("games.linden.klint.transit.menu").open(self, stop)
        end
        return
    end
    if action == "garage" then
        local car = view.world.vehicles.list[view.me.state.car]
        return car and self:tune(car, inbox)
    end
    if action == "service" then
        local car = view.world.vehicles.list[view.me.state.car]
        if not car or car.driver ~= view.me.id then return end
        if car.speed ~= 0 then return inbox:notify("Fahrzeugservice", "Halte zuerst an und drücke nochmals E.") end
        if Parking.press(self, view, car) then return end
        self.device, self.app = "service", "service"
        self.counter = require("games.linden.vehicles.counter").open(self, inbox, car)
        return
    end
    if action == "computer" then return self:sit(view) end
    local app, number = "home", nil
    self.device, self.desk = action == "phone" and "phone" or "tablet", nil
    if action == "phone" then
        local alert = self:current()
        if inbox.call then app = "call"
        elseif inbox.invite then app = "airshare"
        elseif alert then app, number = alert.app or app, alert.number end
    elseif action ~= "tablet" then
        app = action
    end
    self:show(app, view, number)
end

local function connecting(fonts, view)
    local w, h = window.size()
    local function center(font, value, y, size)
        font:draw(value, (w - font:width(value, size, 0))/2, y, size, 0xfffcf4, 0)
    end
    overlay.clear(0x152e38)
    center(fonts.bold, view.status, h/2 - 30, 25)
    center(fonts.body, view.retry and "Enter zum erneuten Verbinden" or view.address, h/2 + 9, 18)
end

-- What the keys do at this place. While somebody dances, the bar of the dance mode takes this room. Somebody hidden can
-- still travel, but touches nothing.
local function prompts(self, view, edge, shortcut)
    local admin = view.inbox and view.inbox.admin
    if view.me and view.me.state and view.me.state.car then
        local cars = view.world and view.world.vehicles
        local car = cars and cars.list[view.me.state.car]
        local hint = require("games.linden.vehicles.instruments.hint")
        view.vehicleService = car and car.off and hint(car) or view.vehicleService
            or car and (require("games.linden.vehicles.assistance").prompt(car) or Parking.prompt(view.me, car) or hint(car))
        require("games.linden.vehicles.instruments")(view, self.fonts, self.peekBox)
    else
        if shortcut or admin and admin.debug then edge = 0 end
        Diving.draw(self.fonts, view, edge)
        require("games.linden.klint.transit.menu").prompt(view, self.fonts)
        require("games.linden.klint.kcpd.menu").prompt(view, self.fonts)
        require("games.linden.klint.ferry").prompt(view, self.fonts)
        if view.inbox and Direction.hidden(view.inbox) then return end
        require("games.linden.klint.airport.prompt")(view, self.fonts)
        require("games.linden.klint.hospital.prompt")(view, self.fonts)
        require("games.linden.tattoos.prompt")(view, self.fonts)
        require("games.linden.klint.motors.highside.hoist_prompt")(view, self.fonts)
    end
    local rental = require("games.linden.klint.rental.prompt")(view, self.fonts)
        or require("games.linden.ownership.prompt")(view, self.fonts)
        or require("games.linden.errands.prompt").draw(view, self.fonts)
    local assistance = not rental and require("games.linden.aid.prompt").draw(view, self.fonts)
    local bag = not (rental or assistance) and require("games.linden.ground.prompt")(view, self.fonts)
    local vehicle = not (assistance or bag) and require("games.linden.vehicles.prompt")(view, self.fonts)
    local home = not (rental or assistance or bag) and require("games.linden.tenancy.prompt")(view, self.fonts)
    if view.canShop and not (self.peekBox or shortcut or rental or assistance or vehicle or bag or home) then
        if not require("games.linden.economy.prompt")(view, self.fonts) then
            require("games.linden.doors.prompt")(view, self.fonts)
        end
    end
    if not (shortcut or rental or assistance or vehicle or bag or home) then
        require("games.linden.consume.prompt")(view, self.fonts)
    end
end

function Hud:present(view, time)
    if view.status then return connecting(self.fonts, view) end
    if self.admin then
        self.metrics = nil
        if view.inbox.admin then return self.admin:draw(view) end
        self:dismiss(true)
    end
    if self.preview then return self.preview:draw() end
    if self.counter then return self.counter:draw() end
    self:sync(view)
    require("games.linden.klint.airport.marks").draw(view)
    require("games.linden.police.marks").draw(view)
    if self.device then return display(self, view, time) end
    local admin = view.inbox and view.inbox.admin
    if admin and view.packages and view.packages.labor then
        require("games.linden.labor.badge")(view.packages.labor, self.fonts, view.me)
    end
    if admin and admin.debug then
        require("games.linden.admin.overlay")(self, view, time)
    else
        self.metrics = nil
    end
    self:peek()
    require("games.linden.gamemaster.badge")(view, self.fonts)
    require("games.linden.errands.prompt").guide(view, self.fonts)
    require("games.linden.combat.crosshair")(view.me)
    local edge = require("games.linden.economy.ui.conditions")(view.inbox, self.fonts)
    local shortcut = require("games.linden.economy.ui.hotbar").present(view, self.fonts, edge)
    if DanceBar.draw(view, self.fonts, self.peekBox and self.peekBox.x) then
        require("games.linden.consume.prompt")(view, self.fonts, DanceBar.lift)
    else
        prompts(self, view, edge, shortcut)
    end
    require("games.linden.police.prompt")(view, self.fonts)
    if view.active and (view.automatic or view.radio) then
        local w, h = window.size()
        local x = self.peekBox and self.peekBox.x - 25 or w - 30
        overlay.circle(x, h - 30, 16, 0xdf11232a)
        Icons.draw(view.radio and "speaker" or "audio", x, h - 30, 19, view.radio and 0xf2b45c or 0x91e2c6)
    end
end

-- Keys for somebody unconscious, who can use nothing else. Returns whether an open question took them.
function Hud:revive(inbox)
    if require("games.linden.fate.prompt").control(inbox, self.dispatch) then return true end
    require("games.linden.aid.prompt").revive(inbox, self.dispatch)
end

-- Critical gameplay messages stay readable over menus even when phone banners are disabled.
function Hud:notice(inbox, editor, player)
    if player and not (inbox and inbox.paused) then Diving.warning(self.fonts, player) end
    if not inbox or not inbox.paused and not inbox.warning then return end
    local now, message = clock.now()
    if inbox.paused then
        if require("games.linden.fate.prompt").draw(inbox, self.fonts) then return end
        message = require("games.linden.aid.prompt").asleep(inbox, now)
    elseif inbox.warning.untilTime > now then
        if editor and editor.inventory then return end
        message = inbox.warning.text
    else
        inbox.warning = nil
        return
    end
    local w, h = window.size()
    local width, y = math.min(w-32, 580), inbox.paused and h/2 or h-64
    overlay.rect((w-width)/2, y-24, width, 48, 12, 0xee11232a)
    local Panel = require("games.linden.ui.panel")
    Panel.label(self.fonts.bold, message, w/2, y, 18, 0xffc399, width-24, "center")
end

return Hud
