local Catalog = require("games.linden.partners.catalog")
local Text = require("games.linden.social.text")
local Inbox = {}
Inbox.__index = Inbox
local notices = {
    far = "Bleibt in Sichtweite und höchstens 1,15 m auseinander.",
    room = "Bleibt nah beieinander und lasst seitlich Platz zum Tanzen.",
    busy = "Beide müssen stillstehen und die Hände frei haben.",
    declined = "Anfrage abgelehnt.", timeout = "Anfrage abgelaufen.",
    cancelled = "Abgebrochen.", offline = "Die Person ist nicht mehr da.",
    wait = "Warte kurz vor der nächsten Anfrage.",
    changed = "Bestand geändert. Bitte prüfe deine Tasche.",
    full = "Zu wenig Platz in den Taschen. Nichts übergeben.",
    error = "Speichern fehlgeschlagen. Nichts übergeben.",
    unavailable = "Die Übergabe braucht zwei gespeicherte Figuren.",
    invalid = "Dieser Gegenstand lässt sich nicht übergeben.",
}

function Inbox.new()
    return setmetatable({}, Inbox)
end

local function notice(self, message)
    if message then self.notice = {text = message, untilTime = clock.now() + 2.8} end
end

-- Only matching private events can change the prompt or invalidate an open inventory.
function Inbox:receive(data)
    local event, key, action, name = data:match("^(%a+) (%d+) (%a+) (.+)$")
    if event == "invite" or event == "sent" then
        if not Catalog.label(action) or #name > 64 or not Text.valid(name) then return end
        self.current = {key = key, action = action, name = name, incoming = event == "invite", at = clock.now()}
        self.notice = nil
        return
    end
    local p = self.current
    if not p then return notice(self, notices[data:match("^error (%a+)$")]) end
    if data == "begin " .. p.key then
        p.running, p.at = true, clock.now()
    elseif data == "passed " .. p.key and p.running and not p.passed then
        p.passed, self.receipt = true, p.key
        notice(self, Catalog.label(p.action) .. (p.incoming and " erhalten." or " übergeben."))
    else
        local id, reason = data:match("^end (%d+) (%a+)$")
        if id ~= p.key then return end
        self.current = nil
        notice(self, notices[reason])
    end
end

return Inbox
