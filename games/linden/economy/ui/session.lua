local notices = require("games.linden.economy.notices")
local Handover = require("games.linden.handover.reach")
local Ledger = require("games.linden.economy.ledger")
local Opened = require("games.linden.ground.opened")
local People = require("games.linden.trade.people")
local Reach = require("games.linden.ground.reach")
local Session = {}
-- The end of a meal arrives without a request and never answers one.
local finished = {used = true, danger = true, tended = true, eased = true, cleared = true}

function Session:send(action)
    if self.pending or self.request then return end
    self.drag, self.menu = nil, nil
    self.request = Opened.revision(self.state) .. " " .. action
    self.note = nil
end

-- Ask the server for something between two people, which needs no revision and no answer about the own bags.
function Session:tell(message)
    self.letters = self.letters or {}
    self.letters[#self.letters+1] = "app " .. message
end

-- A warning or a remark that comes before everything else the last line says.
function Session:alert()
    local inbox, now = self.inbox, clock.now()
    for _, note in ipairs({inbox and inbox.warning or false, inbox and inbox.aidNote or false}) do
        if note and note.untilTime > now then return note.text end
    end
end

local function apply(ui, answer)
    local status = answer.status
    ui.drag, ui.menu = nil, nil
    if answer.state then
        local first = not ui.state
        if ui.here ~= answer.here then
            ui.cart = {}
            ui:select(ui.tab)
        end
        ui.state, ui.here, ui.at = answer.state, answer.here, answer.at
        local ground = answer.state.ground
        if ui.wanted and ground then ui.container = ground.key
        elseif first and ui.here ~= "-" then ui:select(4) end
        ui.wanted = nil
    end
    if status == "bought" then ui.cart = {} end
    if status == "bought" or status == "paid" or status == "danger" or status == "changed" then
        ui:select(ui.tab)
    elseif ui.page.kind == "checkout" or ui.page.kind == "risk" then
        ui:back()
    end
    ui.note = notices[status]
end

-- Read everything again without closing the bag on the ground.
function Session:refresh()
    self.request = "view" .. (self.state and self.state.ground and " " .. self.state.ground.key or "")
end

-- The bags at the feet, the cupboard in front and the people in reach, as far as the client knows the world around it.
local function surroundings(ui, session)
    local world, player = session.world, session.players[session.id]
    ui.near = world and player and Reach.all(world, player, session.inbox.ground) or {}
    ui.partners, ui.targets = People.near(session, Handover.to), People.near(session, Handover.slip)
    ui.cupboard = world and player and session.inbox.homes:cupboard(world, player) ~= nil
    local open = ui.state and ui.state.ground
    if not open or ui.cupboard and open.id == "cupboard" then return end
    for _, item in ipairs(ui.near) do
        if item.key == open.key then return end
    end
    ui.state.ground = nil
end

-- A lost answer may trigger a fresh read, never another payment. Only one request can be pending.
function Session:sync(session)
    local inbox = session.inbox
    if not self.inbox then self.reply, self.slipped = inbox.economy, inbox.slipped end
    self.inbox = inbox
    if session.world then surroundings(self, session) end
    for _, letter in ipairs(self.letters or {}) do session:action(letter) end
    self.letters = nil
    if self.request then
        self.reading = self.request:find("^view") ~= nil
        self.pending, self.reply, self.credit = clock.now(), inbox.economy, inbox.credit
        Ledger.expect(inbox, self.request)
        session:action("app econ " .. self.request)
        self.request = nil
    end
    if finished[inbox.economy and inbox.economy.status] and inbox.economy ~= self.reply then
        self.reply = inbox.economy
        apply(self, inbox.economy)
    end
    if self.pending then
        if inbox.economy and inbox.economy ~= self.reply and not inbox.economy.key
            and (not self.reading or inbox.economy.status == "ready"
            or inbox.economy.status == "busy" or inbox.economy.status == "gone") then
            self.pending, self.reply = nil, inbox.economy
            apply(self, inbox.economy)
        elseif clock.now() - self.pending > 3 then
            self.pending, self.state, self.cart = nil, nil, {}
            self:select(1)
            self.note = "Keine Antwort. Bestand neu laden."
        end
    end
    if not self.pending and inbox.credit ~= self.credit then
        self:select(self.tab)
        self:refresh()
    end
    if not self.pending and inbox.slipped ~= self.slipped then
        self.slipped = inbox.slipped
        self:refresh()
    end
end

return Session
