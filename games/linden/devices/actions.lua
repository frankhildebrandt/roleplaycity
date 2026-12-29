local Text = require("games.linden.social.text")
local Thread = require("games.linden.devices.thread")
local Groups = require("games.linden.devices.groups")
local Apps = require("games.linden.devices.apps")
local Actions = require("games.linden.devices.alerts")
local Partners = require("games.linden.partners.prompt")

function Actions:send(message)
    self.dispatch("app " .. message)
end

local function text(self, contact)
    local value = Text.trim(contact.draft or "")
    if (contact.slot or contact.saved) and not contact.pending and Text.valid(value) then
        contact.pending, self.scroll = value, 0
        if self.banner and self.banner.failed then self.banner = nil end
        self:send("text " .. contact.number .. " " .. value)
    end
end

function Actions:press(keyName, view)
    if keyName:sub(1, 1) == "@" then
        local screen = Apps.screens[self.app]
        if screen and screen.press then screen.press(keyName:sub(2), view, self) end
        return
    end
    local page = tonumber(keyName:match("^page (%d+)$"))
    if page then self.page = page return end
    local inbox = view.inbox
    local thread = keyName:match("^thread (g?%d+)$")
    local invitation = keyName:match("^invitation (g%d+)$")
    local mark = tonumber(keyName:match("^mark (%d+)$"))
    local contact = inbox:thread(self.number)
    if thread then return self:show("thread", view, thread) end
    if invitation then return self:show("invitation", view, invitation) end
    if keyName == "members" or keyName == "invitees" or keyName == "leavegroup" or keyName == "block" then
        return self:show(keyName, view, self.number)
    end
    if keyName == "close" or (keyName == "home" and self.app == "home") then return self:dismiss() end
    if keyName == "back" then
        if self.app == "invitees" or self.app == "leavegroup" then return self:show("members", view, self.number) end
        if self.app == "members" or self.app == "block" then return self:show("thread", view, self.number) end
        local back = {thread = contact and contact.group and "groups" or "messages", near = "contacts",
            newgroup = "groups", invitation = "groups", blocked = "contacts"}
        return self:show(back[self.app] or "home", view)
    end
    if keyName == "banner" then
        local alert = self.banner
        if alert then self:show(alert.app, view, alert.number) end
    elseif keyName == "notifications" then
        self.notifications = not self.notifications
        self.alert, self.peekBox = nil, nil
    elseif keyName == "editor" or keyName == "mute" or keyName == "voice" or keyName == "settings" then
        self.dispatch(keyName)
    elseif keyName == "latest" then
        self.scroll = 0
    elseif keyName == "clear" then
        self.meeting = nil
        self:show("map", view)
    elseif keyName == "send" then
        if contact then text(self, contact) end
    elseif keyName == "pin" then
        if contact and contact.slot then
            self.scroll = 0
            self:send("pin " .. contact.number)
        end
    elseif keyName == "dial" then
        if not contact or not contact.slot then return end
        if inbox.call then self:show("call", view)
        else self:send("call " .. contact.number) end
    elseif mark and contact then
        local point = contact.history[mark]
        if point and point.x then
            local owner = point.me and (inbox.ownerName or view.me.name) or contact.name
            local pin = {x = point.x, z = point.z, name = owner}
            self:show("map", view, nil, pin)
        end
    elseif keyName:match("^offer ") then
        self:send(keyName)
        self:show("contacts", view)
    elseif keyName == "cancel" or keyName:find(" ", 1, true) then
        self:send(keyName)
    else
        self:show(keyName, view)
    end
end

local function shortcut(self, typing)
    if input.pressed(key.escape) then return "close" end
    local function pressed(letter) return not typing and input.pressed(string.byte(letter)) end
    if input.pressed(key.f2) or pressed("P") then return self.device == "phone" and "close" or "phone" end
    if input.pressed(key.f4) or pressed("T") then return self.device == "tablet" and "close" or "tablet" end
    if input.pressed(key.tab) and self.app ~= "map" then return "map" end
    if pressed("H") or input.pressed(key.f1) then return self.app == "help" and "close" or "help" end
    if input.clicked(0) and self.frame then return self.frame:hit() end
end

function Actions:control(view, dt)
    if not view.me or not view.inbox then return false end
    if self.preview then
        self.preview:control(view, dt)
        return true
    end
    self:sync(view)
    if not window.focused() then return true end
    if not self.device then
        if Partners.control(self, view.inbox.partners) then return true end
        if not self:clicked() then return false end
        self:launch("phone", view)
        return true
    end
    if self.app == "call" and input.pressed(string.byte("B")) then
        self.dispatch("microphone")
        return true
    end
    local screen = Apps.screens[self.app]
    local typing = self.app == "thread" or self.app == "newgroup"
    if screen and screen.control then typing = screen.control(view, self, dt) or typing end
    local action = shortcut(self, typing)
    if action then
        if self.screens[action] then self:launch(action, view) else self:press(action, view) end
        return true
    end
    if self.app == "map" then
        self.map:control(dt, view.me, self.dispatch)
        if self.map.active and not self.map.pin then self.meeting = nil end
        if not self.map.active then self:dismiss() end
    else
        local wheel = input.wheel()
        local direction = self.app == "thread" and 54 or -1
        if wheel ~= 0 then self.scroll = self.scroll + (wheel > 0 and direction or -direction) end
        if self.app == "thread" then
            local contact = view.inbox:thread(self.number)
            Thread.type(contact)
            if input.pressed(key.enter) then text(self, contact) end
        elseif self.app == "newgroup" then
            Groups.input(view, self)
        end
    end
    return true, self.app == "call" and view.inbox.line and input.down(string.byte("V"))
end

return Actions
