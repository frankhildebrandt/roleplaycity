local notices = require("games.linden.economy.notices")
local Ledger = require("games.linden.economy.ledger")
local Session = {}

function Session:send(action)
    if self.pending or self.request then return end
    self.drag, self.menu = nil, nil
    self.request = self.state.revision .. " " .. action
    self.note = nil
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
        if first and ui.here ~= "-" then ui:select(4) end
    end
    if status == "bought" then ui.cart = {} end
    if status == "bought" or status == "paid" or status == "danger" or status == "changed" then
        ui:select(ui.tab)
    elseif ui.page.kind == "checkout" or ui.page.kind == "risk" then
        ui:back()
    end
    ui.note = notices[status]
end

-- A lost answer may trigger a fresh read, never another payment. Only one request can be pending.
function Session:sync(session)
    local inbox = session.inbox
    self.inbox = inbox
    if self.request then
        self.reading = self.request == "view"
        self.pending, self.reply, self.credit = clock.now(), inbox.economy, inbox.credit
        Ledger.expect(inbox, self.request)
        session:action("app econ " .. self.request)
        self.request = nil
    end
    if self.pending then
        if inbox.economy and inbox.economy ~= self.reply and not inbox.economy.key
            and (not self.reading or inbox.economy.status == "ready"
            or inbox.economy.status == "busy") then
            self.pending = nil
            apply(self, inbox.economy)
        elseif clock.now() - self.pending > 3 then
            self.pending, self.state, self.cart = nil, nil, {}
            self:select(1)
            self.note = "Keine Antwort. Bestand neu laden."
        end
    end
    if not self.pending and inbox.credit ~= self.credit then
        self:select(self.tab)
        self.request = "view"
    end
end

return Session
