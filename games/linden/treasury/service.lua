-- The economy page of the project lead on the server: the amounts of the game, the money in circulation and the till of
-- the city. Admin.receive checks the right before each request. The statistics carry no name, only the change log and the
-- cash book say who it was.
local Alerts = require("games.linden.treasury.alerts")
local Book = require("games.linden.treasury.book")
local City = require("games.linden.treasury.city")
local Flows = require("games.linden.treasury.flows")
local Ownership = require("games.linden.ownership.service")
local Payroll = require("games.linden.jobs.payroll")
local Rates = require("games.linden.treasury.rates")
local Settings = require("games.linden.treasury.settings")
local Wire = require("games.linden.records.wire")
-- `spans` are the days that the table of the sources adds up. The cash book shows "lines" entries at once.
local Treasury = {spans = {1, 7, 30}, lines = 50}
Treasury.__index = Treasury

-- Only reads from the database, because a server has to read everything before its first change.
function Treasury.new(exchange, database)
    return setmetatable({exchange = exchange, settings = Settings.new(database)}, Treasury)
end

local function ledger(self)
    local sessions = self.exchange.sim.profiles
    return sessions and sessions.store.books and sessions.store
end

-- All amounts, so a client shows what its server says.
local function amounts()
    local rows = {}
    for i, rate in ipairs(Rates.list) do rows[i] = Wire.row(rate.id, Rates.value(rate)) end
    return "rates\n" .. table.concat(rows, "\n")
end

function Treasury:join(player)
    self.exchange.send(player.id, amounts())
end

-- Everybody gets a new amount at once. The list of the own cars shows what the yard takes, so a fee of the yard sends it
-- again.
local function spread(self)
    local text, log = amounts(), self.settings.log.list
    local yard = log[#log].rate:find("^tow%.")
    for _, player in pairs(self.exchange.sim.players) do
        self.exchange.send(player.id, text)
        if yard and player.phone and self.exchange.sim.world.deeds then Ownership.tell(self.exchange, player) end
    end
end

local function whole(cents)
    return ("%.0f"):format(cents)
end

-- What came in and went out per source within each span, and since the beginning.
local function flows(rows, book, calendar)
    local sums = {}
    local function add(column, list)
        for source, flow in pairs(list) do
            sums[source] = sums[source] or {0, 0, 0, 0, 0, 0, 0, 0}
            sums[source][column], sums[source][column + 1] = sums[source][column] + flow[1], sums[source][column + 1] + flow[2]
        end
    end
    for i, span in ipairs(Treasury.spans) do
        for _, entry in ipairs(book.days) do if entry.day >= calendar[span] then add(2 * i - 1, entry.flows) end end
    end
    add(2 * #Treasury.spans + 1, book.all)
    for _, source in ipairs(Flows) do
        local sum = sums[source.id]
        if sum then
            for i, cents in ipairs(sum) do sum[i] = whole(cents) end
            rows[#rows + 1] = Wire.row("flow", source.id, unpack(sum))
        end
    end
end

-- The sums of each day. A day without money in between has no row.
local function days(rows, book, calendar)
    for _, entry in ipairs(book.days) do
        if entry.day >= calendar[#calendar] then
            local came, went = 0, 0
            for _, flow in pairs(entry.flows) do came, went = came + flow[1], went + flow[2] end
            rows[#rows + 1] = Wire.row("day", entry.day, whole(came), whole(went))
        end
    end
end

-- How the till of the city stands. Nothing while its record cannot be read.
local function city(self)
    local account = self.exchange.accounts:open(City.key)
    return account, account and Payroll.owed(account) or 0
end

local function overview(self)
    local store, now = ledger(self), clock.unix()
    if not store or not store:books() then return end
    local book, calendar = store:books(), Book.calendar(now, 30)
    local sum, complete = store:circulation()
    local account, owed = city(self)
    local difference = sum.cash + sum.bank + sum.till - Book.net(book.all)
    local rows = {Wire.row("now", calendar[1], whole(sum.cash), whole(sum.bank), whole(sum.till),
        complete and whole(difference) or "open")}
    if account then rows[2] = Wire.row("city", City.mark(account), whole(account.balance), whole(owed)) end
    for _, alert in ipairs(Alerts.list(book, now, account and math.max(0, owed - account.balance) or 0)) do
        if alert.kind == "unknown" then rows[#rows + 1] = Wire.row("alert", "unknown", alert.day, whole(alert.came), whole(alert.went))
        else rows[#rows + 1] = Wire.row("alert", alert.kind, alert.source or "", whole(alert.cents), whole(alert.usual or 0)) end
    end
    flows(rows, book, calendar)
    days(rows, book, calendar)
    return rows
end

-- Each request returns the reason if it is refused, and "done" if something changed.
local requests = {}

local function answer(self, player, page, rows)
    self.exchange.send(player.id, "money " .. page .. "\n" .. table.concat(Wire.fit(rows), "\n"))
end

function requests.view(self, player)
    local rows = overview(self)
    if not rows then return "offline" end
    answer(self, player, "view", rows)
end

-- The first row tells whether more follows and, if this part continues a list, the number that it starts below.
local function page(self, player, name, items, more, before, describe)
    local rows = {Wire.row(more and 1 or 0, before:match("^%d+$"))}
    for i, item in ipairs(items) do rows[i + 1] = describe(item) end
    answer(self, player, name, rows)
end

function requests.log(self, player, before)
    local log = self.settings.log
    local items, more = log:page(tonumber(before:match("^%d+$")) or math.huge)
    page(self, player, "log", items, more, before, function(item) return log:row(item) end)
end

-- Calls from public telephones, with both names.
function requests.phones(self, player, before)
    local log = self.exchange.payphones.log
    local items, more = log:page(tonumber(before:match("^%d+$")) or math.huge)
    page(self, player, "phones", items, more, before, function(item) return log:row(item) end)
end

function requests.book(self, player, before)
    local account, items = city(self), {}
    local start = tonumber(before:match("^%d+$")) or math.huge
    for i = #(account and account.entries or {}), 1, -1 do
        local entry = account.entries[i]
        if entry.id < start then
            if #items == Treasury.lines then return page(self, player, "book", items, true, before, self.entry) end
            items[#items + 1] = entry
        end
    end
    page(self, player, "book", items, false, before, self.entry)
end

function Treasury.entry(entry)
    return Wire.row(entry.id, whole(entry.time), whole(entry.cents), whole(entry.balance), entry.name, entry.purpose)
end

local function author(player)
    return {name = player.characterName or player.name, account = player.name}
end

function requests.set(self, player, data)
    local id, before, value, sure = data:match("^([%w.]+) (%d+) (%d+) ?(%a*)$")
    if not id then return "invalid" end
    local reason = self.settings:set(author(player), id, tonumber(before), tonumber(value), sure == "sure")
    if reason then return reason end
    spread(self)
    return "done"
end

function requests.undo(self, player, number)
    local reason = self.settings:undo(author(player), tonumber(number))
    if reason then return reason end
    spread(self)
    return "done"
end

-- Nobody adds the same sum twice, as each grant changes the mark of the till.
function requests.grant(self, player, data)
    local mark, text = data:match("^(%d+) (%-?%d+)$")
    local cents, account = tonumber(text), city(self)
    if not cents or cents == 0 or math.abs(cents) > City.grant then return "invalid" end
    if not account then return "error" end
    if City.mark(account) ~= tonumber(mark) then return "changed" end
    return City.change(self.exchange, player, cents) or "done"
end

function Treasury:receive(player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    if not requests[verb] then return end
    local result = requests[verb](self, player, detail)
    if result then self.exchange.send(player.id, "money result " .. verb .. " " .. result) end
end

-- Tell the project lead once about money that no source explains, also if it turned up before they came.
local function warn(self, store)
    local book = store:books()
    local last = book and book.days[#book.days]
    local flow = last and last.day == Book.day(clock.unix()) and last.flows.unknown
    local mark = flow and last.day .. " " .. whole(flow[1]) .. " " .. whole(flow[2])
    if not mark then return end
    for _, player in pairs(self.exchange.sim.players) do
        if player.admin and player.admin.alarm ~= mark then
            player.admin.alarm = mark
            self.exchange.send(player.id, "money alarm " .. mark)
        end
    end
end

-- Check one record against the disk at a time.
function Treasury:update()
    local store = ledger(self)
    if not store then return end
    store:audit()
    warn(self, store)
end

return Treasury
