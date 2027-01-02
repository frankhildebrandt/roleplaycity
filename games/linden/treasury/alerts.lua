-- What the project lead should look at: money without a source, sources that suddenly bring or take far more than on the
-- days before, and a city that owes wages.
local Book = require("games.linden.treasury.book")
-- A source jumps with "factor" times the mean of up to "week" earlier days and at least "least" cents above it. Before
-- there are "days" of them nobody knows what is usual.
local Alerts = {factor = 3, least = 50000, week = 7, days = 3}

local function unknown(list, book)
    for i = #book.days, 1, -1 do
        local flow = book.days[i].flows.unknown
        if flow then list[#list + 1] = {kind = "unknown", day = book.days[i].day, came = flow[1], went = flow[2]} end
    end
end

-- The mean per day before today. Days without any money count as well.
local function usual(past, source, side)
    local sum = 0
    for _, entry in ipairs(past) do sum = sum + (entry.flows[source] and entry.flows[source][side] or 0) end
    return sum / #past
end

local function jumps(list, book, today)
    local now, past = nil, {}
    for i = #book.days, 1, -1 do
        local entry = book.days[i]
        if entry.day == today then now = entry elseif #past < Alerts.week then past[#past + 1] = entry end
    end
    if not now or #past < Alerts.days then return end
    for source, flow in pairs(now.flows) do
        for side, kind in ipairs({"came", "went"}) do
            local mean = usual(past, source, side)
            if source ~= "unknown" and flow[side] >= mean * Alerts.factor and flow[side] >= mean + Alerts.least then
                list[#list + 1] = {kind = kind, source = source, cents = flow[side], usual = math.floor(mean)}
            end
        end
    end
end

-- The most important first. Jumps come in the order of their size.
function Alerts.list(book, unix, missing)
    local list, found = {}, {}
    unknown(list, book)
    if missing > 0 then list[#list + 1] = {kind = "city", cents = missing} end
    jumps(found, book, Book.day(unix))
    table.sort(found, function(a, b)
        if a.cents ~= b.cents then return a.cents > b.cents end
        return a.source .. a.kind < b.source .. b.kind
    end)
    for _, alert in ipairs(found) do list[#list + 1] = alert end
    return list
end

return Alerts
