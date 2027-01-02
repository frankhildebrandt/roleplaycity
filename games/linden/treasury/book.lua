-- What came in and went out per source, since the beginning and for each of the last days. It names no figure and no
-- account. All sums together are the money in circulation, so a count of all records has to find exactly that.
local limit = require("engine.profiles").limit
local Wire = require("games.linden.records.wire")
local Book = {kept = 31}

function Book.new()
    return {revision = 0, all = {}, days = {}}
end

-- The day on the clock of the server, like 20270102.
function Book.day(unix)
    return tonumber(os.date("%Y%m%d", math.floor(unix)))
end

-- The last days up to today, the latest first. Noon keeps the change of the clocks out of it.
function Book.calendar(unix, count)
    local noon, list = os.date("*t", math.floor(unix)), {}
    for i = 1, count do
        list[i] = Book.day(os.time({year = noon.year, month = noon.month, day = noon.day - i + 1, hour = 12}))
    end
    return list
end

local function copied(flows)
    local copy = {}
    for source, flow in pairs(flows) do copy[source] = {flow[1], flow[2]} end
    return copy
end

-- Past days never change, so both share them.
function Book.copy(book)
    local copy = {revision = book.revision, all = copied(book.all), days = {unpack(book.days)}}
    local last = copy.days[#copy.days]
    if last then copy.days[#copy.days] = {day = last.day, flows = copied(last.flows)} end
    return copy
end

local function add(flows, source, cents)
    local flow = flows[source] or {0, 0}
    local side = cents < 0 and 2 or 1
    flow[side], flows[source] = flow[side] + math.abs(cents), flow
end

-- Count cents that came in or, as a negative sum, went out. A clock that was set back stays with the latest day.
function Book.add(book, source, cents, unix)
    if cents == 0 then return end
    local today, last = Book.day(unix), book.days[#book.days]
    if not last or last.day < today then
        last = {day = today, flows = {}}
        table.insert(book.days, last)
        if #book.days > Book.kept then table.remove(book.days, 1) end
    end
    add(book.all, source, cents)
    add(last.flows, source, cents)
end

function Book.net(flows)
    local sum = 0
    for _, flow in pairs(flows) do sum = sum + flow[1] - flow[2] end
    return sum
end

local function write(lines, label, flows)
    local sources = {}
    for source in pairs(flows) do sources[#sources + 1] = source end
    table.sort(sources)
    for _, source in ipairs(sources) do
        local flow = flows[source]
        lines[#lines + 1] = Wire.row(label, source, ("%.0f"):format(flow[1]), ("%.0f"):format(flow[2]))
    end
end

function Book.encode(book)
    local lines = {"flows1 " .. book.revision}
    write(lines, "all", book.all)
    for _, entry in ipairs(book.days) do write(lines, entry.day, entry.flows) end
    lines[#lines + 1] = ""
    return table.concat(lines, "\n")
end

-- Nothing for a record that does not read exactly as it would be written. Sources of a newer server stay.
function Book.decode(data)
    local revision, start = data:match("^flows1 (%d+)\n()")
    if not revision or #data > limit then return end
    local book = Book.new()
    book.revision = tonumber(revision)
    for line in data:sub(start):gmatch("([^\n]*)\n") do
        local label, source, came, went = line:match("^(%w+)\t(%l+)\t(%d+)\t(%d+)$")
        local day, last = tonumber(label), book.days[#book.days]
        if not label or not day and label ~= "all" then return end
        if day and (not last or last.day ~= day) then
            last = {day = day, flows = {}}
            table.insert(book.days, last)
        end
        local flows = day and last.flows or book.all
        flows[source] = {tonumber(came), tonumber(went)}
    end
    return Book.encode(book) == data and book or nil
end

return Book
