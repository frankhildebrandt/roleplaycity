-- F9 takes a picture at once and opens a short form. Nothing leaves the device before somebody sends it. Afterwards the game
-- goes on while the ticket travels, and a failed one goes out again by itself. Once it has arrived, the next F9 tries to free somebody who is stuck.
local Draw = require("games.linden.tickets.panel")
local Field = require("games.linden.devices.field")
local Panel = require("games.linden.ui.panel")
local Tickets = require("games.linden.tickets")
local Form = {}
Form.__index = Form

local offer = " Steckst du fest? F9 versucht, dich zu befreien. Das Team sieht den Versuch."
local results = {
    sent = "Dein Ticket ist auf Discord angekommen." .. offer,
    kept = "Dein Ticket ist gespeichert und kommt automatisch auf Discord an." .. offer,
    unknown = "Dein Ticket ist unterwegs. Die Bestätigung von Discord fehlt noch.",
    lost = "Ticket nicht gesendet, die Verbindung wurde getrennt. Drücke F9 für ein neues.",
    invalid = "Das Bild wurde abgelehnt. Drücke F9 für ein neues Ticket.",
    refused = "Ticket nicht gesendet. Drücke F9 für ein neues.",
    expired = "Dein Ticket ist zu alt. Drücke F9 für ein neues.",
}
local freed = {
    done = "Du stehst jetzt ein Stück zurück auf deinem Weg.",
    none = "Hier gibt es keinen freien Weg zurück. Das Team hat dein Ticket.",
    fight = "So kurz nach einem Kampf geht das nicht. Das Team hat dein Ticket.",
    busy = "Das geht gerade nicht. Das Team hat dein Ticket.",
    late = "Das Angebot ist abgelaufen. Drücke F9 für ein neues Ticket.",
}
local again = {offline = true, busy = true}

function Form.new(fonts)
    return setmetatable({fonts = fonts}, Form)
end

local function forget(self)
    pictures.dropSnapshot()
    self.mode, self.field, self.shoot, self.failed, self.sending, self.retry = nil, nil, nil, nil, nil, nil
end

-- The game has to show the own figure and its surroundings, not an editor, a fitting or a menu. Lying unconscious is fine.
local function visible(client)
    local session = client.session
    local function active(part) return client[part] and client[part].active end
    return not session.closed and session.players[session.id] and session.profile and session.profile.created
        and not active("editor") and not active("settings") and not active("gestures")
        and not (client.hud and client.hud.preview) and not (client.photos and client.photos.mode) and not (client.pause and (client.pause.page or client.pause.asked))
end

local function start(self, session)
    forget(self)
    self.mode, self.shoot, self.field = true, true, Field.new(Tickets.limit)
    session.tickets:open(session)
end

local function close(self, session)
    session.tickets:drop(session)
    forget(self)
end

-- What still keeps the ticket from being sent, or nothing.
local function hindrance(self, session, now)
    local line = session.tickets
    if line.answer == "wait" and line.wait > now then
        local left = math.ceil(line.wait - now)
        return ("Das nächste Ticket geht in %d:%02d min."):format(math.floor(left / 60), left % 60)
    end
    if line.answer == "wait" then return "Schließe das Fenster und drücke F9 noch einmal." end
    if line.answer == "busy" then return "Dein voriges Ticket ist noch unterwegs." end
    if self.failed then return "Das Bild hat nicht geklappt. Schließe das Fenster und drücke F9 noch einmal." end
    if line.answer ~= "open" then return "Verbindung zum Server ..." end
    local working, picture = pictures.snapshotResult()
    if self.shoot or working then return "Bild wird vorbereitet ..." end
    if picture == "" then return "Das Bild hat nicht geklappt. Schließe das Fenster und drücke F9 noch einmal." end
    return nil, picture
end

local function send(self, session, now)
    local reason, picture = hindrance(self, session, now)
    if reason or not session.tickets:send(session, self.field.value, picture, now) then return end
    self.mode, self.sending = nil, true
end

local function toast(self, text, seconds)
    self.note, self.noteEnds = text, clock.now() + (seconds or 7)
end

-- Nobody has taken the ticket yet. Send it again after a moment.
local function resend(self, session, now)
    self.retry = self.retry or now + 6
    if now < self.retry then return end
    local _, picture = pictures.snapshotResult()
    self.retry = nil
    session.tickets:send(session, self.field.value, picture, now)
end

-- Follow the upload while the game goes on.
function Form:update(session)
    if self.session ~= session then
        if self.sending then toast(self, results.lost) end
        if self.session then forget(self) end
        self.session = session
    end
    if self.note and clock.now() >= self.noteEnds then self.note, self.offer = nil, nil end
    local line = session.tickets
    if line.freed then
        toast(self, freed[line.freed] or freed.busy)
        line.freed = nil
    end
    local upload = line.upload
    if not self.sending or upload.key then return end
    if again[upload.status] then return resend(self, session, clock.now()) end
    self.offer = upload.status == "sent" or upload.status == "kept"
    toast(self, results[upload.status] or results.refused, self.offer and 30)
    forget(self)
end

-- Returns whether the form has the keyboard.
function Form:control(client)
    local session = client.session
    if not session.tickets then return false end
    self:update(session)
    if self.mode and not visible(client) then close(self, session) end
    if not window.focused() then return self.mode end
    local key9 = input.pressed(key.f9)
    if not self.mode then
        if not key9 or self.sending or not visible(client) then return false end
        local offered = self.offer
        self.note, self.offer = nil, nil
        if offered then
            session.tickets:free(session)
            return true
        end
        start(self, session)
        return true
    end
    if key9 or input.pressed(key.escape) then
        close(self, session)
        return true
    end
    local sent = Field.type(self.field)
    if input.clicked(0) then
        local layout, x, y = Draw.layout(), input.position()
        if Panel.hit(layout.back, x, y) then
            close(self, session)
            return true
        end
        sent = sent or Panel.hit(layout.send, x, y)
    end
    if sent then send(self, session, clock.now()) end
    return true
end

-- The world is drawn and nothing lies above it yet.
function Form:expose()
    if not self.shoot then return end
    self.shoot, self.failed = nil, not pictures.snapshot()
end

function Form:render(session)
    if session.closed then return end
    if self.mode then
        local message = hindrance(self, session, clock.now())
        Draw.window(self.fonts, self, message, not message)
    elseif self.sending then
        local upload = session.tickets.upload
        local share = upload.size and math.floor(100 * math.max(upload.acked, 0) / upload.size) or 0
        local text = ("Ticket wird gesendet   %d %%"):format(share)
        if upload.status == "posting" then text = "Ticket wird zugestellt ..." end
        if self.retry then text = "Ticket wird gleich noch einmal gesendet ..." end
        Draw.toast(self.fonts, text)
    elseif self.note then
        Draw.toast(self.fonts, self.note)
    end
end

return Form
