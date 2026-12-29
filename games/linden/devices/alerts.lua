local Icons = require("games.linden.devices.icons")
local Config = require("games.linden.devices.config")
local Alerts = {}

function Alerts:current()
    local alert = self.alert
    if not alert or not self.notifications then return end
    local age = clock.now() - alert.at
    local duration = alert.app == "call" and 7 or Config.previewSeconds
    if age < duration then return alert, age, duration end
end

-- Show just the top of the handset, and slide it back below the frame.
function Alerts:peek()
    self.peekBox = nil
    local alert, age, duration = self:current()
    if not alert then return end
    local w, h = window.size()
    local rise = 1 - (1 - math.min(1, age/0.24, (duration-age)/0.31))^3
    local x, y = w-309, math.floor(h+11 - 114*rise)
    local call = alert.app == "call"
    self.peekBox = {x = x, y = y, w = 286}
    overlay.rect(x-7, y-7, 300, 225, 33, 0x500d1b1f)
    overlay.rect(x-2, y-2, 290, 223, 28, 0x718189)
    overlay.rect(x, y, 286, 220, 26, 0x0b1216)
    overlay.rect(x+5, y+5, 276, 210, 22, 0x193b45)
    overlay.rect(x+111, y+10, 64, 15, 8, 0x081115)
    overlay.circle(x+39, y+63, 20, call and 0x1b8c63 or 0x327997)
    Icons.draw(alert.icon or (call and "call" or "messages"), x+39, y+63, 24, 0xffffff)
    local font = self.fonts.bold
    local size = math.min(19, 19*202/math.max(1, font:width(alert.title, 19, 0)))
    font:draw(alert.title, x+72, y+40, size, 0xffffff, 0)
    local body = self.fonts.body
    size = math.min(16, 16*201/math.max(1, body:width(alert.detail, 16, 0)))
    body:draw(alert.detail, x+72, y+67, size, 0xd1e4df, 0)
end

function Alerts:clicked()
    local box = self.peekBox
    if not box or not self:current() or not input.clicked(0) then return end
    local x, y = input.position()
    return x >= box.x and x < box.x + box.w and y >= box.y
end

local function audioChange(self, view)
    local mode, muted, issue = view.mode, view.muted, view.issue
    local prev = self.audio
    if prev and prev.mode == mode and prev.muted == muted and prev.issue == issue
       and prev.silenced == view.silenced then return end
    self.audio = {mode = mode, muted = muted, issue = issue, silenced = view.silenced}
    if not prev or self.device or view.inbox.call then return end
    local detail
    if view.silenced ~= prev.silenced then detail = view.silenced and "Mikrofon stumm" or "Mikrofon freigegeben"
    elseif issue then detail = issue
    elseif muted ~= prev.muted then detail = muted and "Wiedergabe aus" or "Wiedergabe an"
    elseif mode and prev.mode ~= mode then detail = mode.name .. "   ·   " .. mode.range .. " m" end
    if detail then
        self.alert = {title = "Ton", detail = detail, icon = "audio", app = "audio", at = clock.now()}
    end
end

function Alerts:read(thread)
    if thread.unread == 0 then return end
    thread.unread = 0
    if thread.latest then self:send("seen " .. thread.number .. " " .. thread.latest) end
end

local function conversation(self, view)
    local inbox = view.inbox
    local id = inbox.openRoom
    if id then
        inbox.openRoom = nil
        if inbox:thread(id) then
            if self.app == "newgroup" then return self:show("members", view, id) end
            if self.app == "invitation" and self.number == id then return self:show("thread", view, id) end
        end
    end
    local app = self.app
    if app == "invitation" then
        local room = inbox.groups[self.number]
        if not room or not room.inviter then self:show("groups", view) end
    elseif app == "members" or app == "invitees" or app == "leavegroup" then
        if not inbox:thread(self.number) then self:show("groups", view) end
    elseif app == "block" then
        if not inbox.contacts[self.number] then self:show("contacts", view) end
    elseif app == "thread" then
        local thread = inbox:thread(self.number)
        if thread then self:read(thread) else self:show("messages", view) end
    end
end

function Alerts:sync(view)
    local inbox = view.inbox
    if not inbox then return end
    audioChange(self, view)
    if self.profileError ~= view.profileError then
        self.profileError = view.profileError
        if self.profileError then
            self.alert = {title = "Speichern fehlgeschlagen", detail = "Figur nur für diese Sitzung",
                icon = "editor", app = "home", at = self.profileError}
        end
    end
    if inbox.call ~= self.lastCall then
        self.lastCall = inbox.call
        if self.device and inbox.call then self:show("call", view) end
    end
    if self.last ~= inbox.alert then
        local alert = inbox.alert
        self.last = alert
        if not self.device then
            if not (self:current() and self.alert.app == "call" and inbox.call) then self.alert = alert end
        elseif alert and alert.app ~= "call" and
            (alert.failed or self.app ~= "thread" or self.number ~= alert.number) then
            self.banner = alert
        end
    end
    if self.app == "call" and not inbox.call then
        self:show("thread", view, self.number)
    end
    conversation(self, view)
end

function Alerts:bannerView(ui)
    local banner = self.banner
    if not banner or clock.now()-banner.at > 2.4 then return end
    local w = math.min(314, ui.w - 24)
    local x, y = (ui.w - w) / 2, self.app == "thread" and 91 or 33
    if self.app == "call" then y = 81 end
    if self.app ~= "thread" and self.app ~= "home" and self.app ~= "call" and self.app ~= "map" then
        w, x = math.min(w, ui.w - 112), math.max(56, x)
    end
    ui:area("banner", x, y, w, 49)
    overlay.rect(x, y, w, 49, 14, 0xfb163542)
    ui:text(banner.title, ui.w/2, y+15, 17, 0xffffff, w-18, "center", "bold")
    ui:text(banner.detail, ui.w/2, y+35, 15, 0xd3e6e3, w-18, "center")
end

return Alerts
