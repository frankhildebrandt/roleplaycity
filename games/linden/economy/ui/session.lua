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

-- The store in front with this value in one of its fields, like the "key" it was asked for by.
local function shelf(ui, field, value)
    for _, row in ipairs(ui.stores or {}) do if row[field] == value then return row end end
end

-- Take over an answer. "wanted" is the store that its request asked for, and nothing if it came without one.
local function apply(ui, answer, wanted)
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
        if ground and not ui.shelves[ground.key] then ui.shelves[ground.key] = shelf(ui, "key", wanted) end
        ui.shelf = ground and ui.shelves[ground.key]
        if wanted and ground then ui.container = ground.key
        elseif first and ui.here ~= "-" then ui:select(4) end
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

-- The bags at the feet, the cupboards in front, the people around and the weapon in the own hand, as far as the client knows
-- the world. An open cupboard closes as soon as somebody stands at another one.
local function surroundings(ui, session)
    local world, player = session.world, session.players[session.id]
    ui.near = world and player and Reach.all(world, player, session.inbox.ground) or {}
    ui.players, ui.drawn = session.players, player and player.state.weapon
    ui.partners, ui.targets = People.near(session, Handover.to), People.near(session, Handover.slip)
    ui.stores = world and player and session.inbox.homes:stores(world, player) or {}
    local open = ui.state and ui.state.ground
    if not open or open.id == "cupboard" and ui.shelf and shelf(ui, "id", ui.shelf.id) then return end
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
            local wanted = self.wanted
            self.pending, self.wanted, self.reply = nil, nil, inbox.economy
            apply(self, inbox.economy, wanted)
        elseif clock.now() - self.pending > 3 then
            self.pending, self.wanted, self.state, self.cart = nil, nil, nil, {}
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
