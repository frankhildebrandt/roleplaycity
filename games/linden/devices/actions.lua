local Phonebook = require("games.linden.social.phonebook")
local Text = require("games.linden.social.text")
local Thread = require("games.linden.devices.thread")
local Apps = require("games.linden.devices.apps")
local Field = require("games.linden.devices.field")
local Garages = require("games.linden.ownership.garages")
local Board = require("games.linden.errands.board")
local Package = require("games.linden.packages.menu")
local Actions = require("games.linden.devices.alerts")

function Actions:send(message)
    self.dispatch("app " .. message)
end

local function submit(self, contact)
    local value = Text.trim(contact.draft or "")
    if Phonebook.writable(contact) and not contact.pending and Text.valid(value) then
        contact.pending, contact.sentAt, self.scroll = value, clock.now(), 0
        if self.banner and self.banner.failed then self.banner = nil end
        self:send("text " .. contact.number .. " " .. value)
    end
end

-- The screen behind the present one.
local function behind(self, view)
    local screen = Apps.screens[self.app]
    if self.app == "thread" then return "messages" end
    if screen and screen.back then return screen.back(self, view) end
    return "home"
end

function Actions:press(keyName, view)
    if Package.press(self, view, keyName) then return end
    if keyName:sub(1, 1) == "@" then
        local screen = Apps.screens[self.app]
        if screen and screen.press then screen.press(keyName:sub(2), view, self) end
        return
    end
    local page = tonumber(keyName:match("^page (%d+)$"))
    if page then self.page = page return end
    local inbox = view.inbox
    local target, number = keyName:match("^(%a+) (%d%d%d%d%d%d)$")
    local mark = tonumber(keyName:match("^mark (%d+)$"))
    local contact = inbox.contacts[self.number]
    if target == "thread" or target == "contact" then return self:show(target, view, number) end
    if keyName == "next" then return Apps.screens[self.app].next(view, self) end
    if keyName == "close" or (keyName == "home" and self.app == "home") then return self:dismiss() end
    if keyName == "back" then
        local app, about = behind(self, view)
        return self:show(app, view, about)
    end
    if keyName == "banner" then
        local alert = self.banner
        if alert then self:show(alert.app, view, alert.number) end
    elseif keyName == "notifications" then
        self.notifications = not self.notifications
        self.alert, self.peekBox = nil, nil
    elseif keyName == "editor" or keyName == "mute" or keyName == "voice" or keyName == "settings" then
        self.dispatch(keyName)
    elseif keyName == "speaker" and inbox.line then
        self:send("speaker " .. (inbox.call.speaker and 0 or 1))
    elseif keyName == "latest" then
        self.scroll = 0
    elseif keyName == "clear" then
        self.meeting = nil
        self:show("map", view, nil, false)
    elseif keyName == "send" and contact then
        submit(self, contact)
    elseif keyName == "pin" and contact then
        self.scroll = 0
        self:send("pin " .. contact.number)
    elseif keyName == "dial" and contact then
        if inbox.call then self:show("call", view)
        else self:send("call " .. contact.number) end
    elseif mark and contact then
        local point = contact.history[mark]
        if point and point.x then
            local pin = {x = point.x, z = point.z, name = point.me and view.name or contact.name}
            self:show("map", view, nil, pin)
        end
    elseif keyName:match("^offer ") then
        self:send(keyName)
        self:show("airshare", view)
    elseif keyName:match("^agree ") then
        self:send(keyName)
        self:show("contacts", view)
    elseif keyName == "cancel" or keyName:find(" ", 1, true) then
        self:send(keyName)
    else
        self:show(keyName, view)
    end
end

local function field(self, view)
    local screen = Apps.screens[self.app]
    return screen and screen.field and screen.field(self, view) or nil
end

local function shortcut(self, typing)
    if input.pressed(key.escape) then return "close" end
    local screen = Apps.screens[self.app]
    local function pressed(letter) return not typing and input.pressed(string.byte(letter)) end
    if input.pressed(key.f2) or pressed("I") then return self.device == "phone" and "close" or "phone" end
    if input.pressed(key.f4) or pressed("T") then return self.device == "tablet" and "close" or "tablet" end
    if input.pressed(key.tab) and typing and screen and screen.next then return "next" end
    if pressed("M") and self.app ~= "map" then return "map" end
    if pressed("H") or input.pressed(key.f1) then return self.app == "help" and "close" or "help" end
    if input.clicked(0) and self.frame then return self.frame:hit() end
end

-- F5 opens the tools of the server team. Whoever also has the menu of the game masters and the team opens it with Shift.
local function tools(self, view)
    local admin = view.inbox.admin
    if (view.inbox.direction or view.inbox.cast) and (not admin or input.down(key.shift)) then
        self.device, self.app = "gamemaster", "gamemaster"
        self.counter = require("games.linden.gamemaster.menu").open(self, view)
    elseif admin then
        self.device, self.app = "admin", "admin"
        self.admin = require("games.linden.admin.menu").new(self, view)
    end
    return self.device ~= nil
end

function Actions:control(view, dt)
    if not view.me or not view.inbox then return false end
    if self.device and not self.counter and not self.admin and view.me.state.cuffs and self.app ~= "map" and self.app ~= "help" then
        self:dismiss(true)
    end
    if self.counter then
        self.counter:control(view)
        return true
    end
    if self.admin then
        if not view.inbox.admin or self.admin:control(view) then self:dismiss(true) end
        return true
    end
    if not self.device and window.focused() and input.pressed(key.f5) and tools(self, view) then return true end
    if self.preview then
        self.preview:control(view, dt)
        return true
    end
    self:sync(view)
    if not window.focused() then return true end
    if not self.device then
        local station = require("games.linden.klint.rental.locations").pressed(view.me)
        if station then
            self.device,self.app = "conway","conway"
            self.counter = require("games.linden.klint.rental.menu").open(self,view,station)
            return true
        end
        if view.inbox.findings then
            self.device, self.app = "aid", "aid"
            self.counter, view.inbox.findings = require("games.linden.aid.panel").open(self, view.inbox.findings), nil
            return true
        end
        local place = input.pressed(string.byte("E")) and Garages.at(view.me)
        if place then
            self.device, self.app = "garage", "garage"
            if place.stock then self.preview = require("games.linden.ownership.showroom").open(self, view, place)
            else self.counter = require("games.linden.ownership.kiosk").open(self, view, place) end
            return true
        end
        if input.pressed(string.byte("E")) and Board.at(view.me) then
            self.device, self.app = "errands", "errands"
            self.counter = require("games.linden.errands.panel").open(self, view)
            return true
        end
        if Package.open(self, view) then return true end
        if not self:clicked() then return false end
        self:launch("phone", view)
        return true
    end
    if self.app == "commands" and Package.type(self, view) then return true end
    if self.app == "call" and input.pressed(string.byte("B")) then
        self.dispatch("microphone")
        return true
    end
    local screen, text = Apps.screens[self.app], field(self, view)
    local typing = self.app == "thread" or self.app == "commands" or text ~= nil or screen and screen.type ~= nil
    local action = shortcut(self, typing)
    if action then
        if self.screens[action] then self:launch(action, view) else self:press(action, view) end
        return true
    end
    if self.app == "map" then
        self.map:control(dt, view.me, self.dispatch)
        if self.map.active and not self.map.pin then self.meeting = nil end
        if not self.map.active then self:dismiss() end
    elseif self.app == "home" then
        local wheel = input.wheel()
        if wheel ~= 0 then self.page = (self.page or 1) + (wheel > 0 and -1 or 1) end
    else
        if text then
            if Field.type(text) and screen.submit then screen.submit(view, self) end
        elseif screen and screen.type then screen.type(self) end
        local wheel = input.wheel()
        local direction = self.app == "thread" and 54 or -1
        if wheel ~= 0 then self.scroll = self.scroll + (wheel > 0 and direction or -direction) end
        if self.app == "thread" then
            local contact = view.inbox.contacts[self.number]
            Thread.type(contact)
            if input.pressed(key.enter) then submit(self, contact) end
        end
    end
    return true, self.app == "call" and view.inbox.line and input.down(string.byte("V"))
end

return Actions
