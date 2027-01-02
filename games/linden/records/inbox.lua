-- The duty files as a tablet sees them. Everything in here ends together with the shift.
local Wire = require("games.linden.records.wire")
local Units = require("games.linden.records.units")
local Money = require("games.linden.economy.money")
local Files = {talk = 64}
Files.__index = Files

function Files.new()
    return setmetatable({pages = {}, answers = {}}, Files)
end

Files.reasons = {
    rights = "Dafür reicht dein Dienstgrad nicht.", changed = "Jemand hat den Eintrag inzwischen geändert.",
    gone = "Diesen Eintrag gibt es nicht mehr.", invalid = "Prüfe deine Eingaben.", paid = "Der Bescheid ist schon bezahlt.",
    self = "Dir selbst kannst du nichts ausstellen.", wait = "Bitte kurz warten.",
    owner = "Die Person muss vor dir stehen.", full = "In den Taschen ist kein Platz.",
    error = "Speichern fehlgeschlagen. Nichts geändert.",
    away = "Der Wagen steht nicht mehr in deiner Nähe.", occupied = "Erst müssen alle aussteigen.",
}

local function since(age)
    return clock.now() - (tonumber(age) or 0)
end

-- Keep an answer under its place, together with the request it belongs to.
local function answer(files, place, request, data)
    data.request = request
    files.answers[place] = data
end

local function record(line)
    local id, kind, form, state, private, age, author, subject, title, text = unpack(Wire.split(line, "\t"))
    return {id = tonumber(id), kind = kind, form = form, state = tonumber(state), private = private == "1", changed = since(age),
            author = author, subject = subject, title = title, text = text}
end

local function ticket(line)
    local id, person, age, cents, minutes, paid, left, offences, officer, name = unpack(Wire.split(line, "\t"))
    return {id = tonumber(id), person = person, at = since(age), cents = tonumber(cents), minutes = tonumber(minutes),
            paid = paid == "1", ends = clock.now() + tonumber(left), offences = offences, officer = officer, name = name}
end

local function rows(lines, read)
    local list = {}
    for i, line in ipairs(lines) do list[i] = read(line) end
    return list
end

-- Read "123456:Mira" parts, which name a person or a record.
local function named(line)
    local list = {}
    for id, name in line:gmatch("(%d+):([^\t]*)") do list[#list + 1] = {id = id, name = name} end
    return list
end

local actions = {}

function actions.units(files, lines)
    files.units = rows(lines, function(line)
        local number, state, title, phone, name = unpack(Wire.split(line, "\t"))
        return {sign = tonumber(number), state = tonumber(state), title = title, number = phone, name = name}
    end)
end

local function said(line)
    local age, name, text = unpack(Wire.split(line, "\t"))
    return {at = since(age), name = name, text = text}
end

function actions.chat(files, lines)
    local talk = {}
    for i = #lines, 1, -1 do talk[#talk + 1] = said(lines[i]) end
    answer(files, "chat", "open", talk)
end

function actions.say(files, lines)
    files.unread = math.min(99, (files.unread or 0) + 1)
    local talk = files.answers.chat
    if not talk then return end
    talk[#talk + 1] = said(lines[1])
    if #talk > Files.talk then table.remove(talk, 1) end
end

function actions.list(files, lines)
    local kind, total, query = unpack(Wire.split(table.remove(lines, 1), "\t"))
    answer(files, "list " .. kind, "list " .. kind .. " " .. query, {rows = rows(lines, record), total = tonumber(total)})
end

function actions.record(files, lines)
    local head = Wire.split(lines[1], "\t")
    local id, kind, form, state, private, revision, created, changed, change, author, editor, subject, plate, tags = unpack(head)
    answer(files, "record", "read " .. id, {
        id = tonumber(id), kind = kind, form = form, state = tonumber(state), private = private == "1",
        revision = tonumber(revision), at = since(created), changed = since(changed), mine = change == "1", author = author,
        editor = editor, subject = named(subject)[1], plate = plate, tags = tags, title = lines[2], people = named(lines[3]),
        links = named(lines[4]), back = named(lines[5]), values = {unpack(lines, 6)},
    })
end

function actions.people(files, lines)
    local total, query = unpack(Wire.split(table.remove(lines, 1), "\t"))
    answer(files, "people", "people " .. query, {total = tonumber(total), rows = rows(lines, function(line)
        local number, wanted, marks, name, dead = unpack(Wire.split(line, "\t"))
        return {number = number, wanted = wanted == "1", marks = marks, name = name, dead = dead == "1"}
    end)})
end

-- The page of a person mixes papers, weapons, tickets and records.
local sorts = {}

function sorts.ticket(rest) return {ticket = ticket(rest)} end
function sorts.record(rest) return {record = record(rest)} end

function sorts.licence(rest)
    local key, valid, age, officer = unpack(Wire.split(rest, "\t"))
    return {licence = {key = key, valid = valid == "1", at = age ~= "" and since(age) or nil, officer = officer}}
end

function sorts.monitor(rest)
    local radius, state, age, officer, place = unpack(Wire.split(rest, "\t"))
    return {monitor = {radius = tonumber(radius), state = tonumber(state), at = since(age), officer = officer, place = place}}
end

function sorts.arm(rest)
    local serial, name = unpack(Wire.split(rest, "\t"))
    return {arm = {serial = serial, name = name}}
end

function actions.person(files, lines)
    local number, wanted, marks, name, died = unpack(Wire.split(table.remove(lines, 1), "\t"))
    local notes = table.remove(lines, 1)
    answer(files, "person", "person " .. number, {number = number, wanted = wanted == "1", marks = marks, name = name, notes = notes,
        died = tonumber(died) and since(died),
        rows = rows(lines, function(line)
            local sort, rest = line:match("^(%l+)\t(.*)$")
            return sorts[sort](rest)
        end)})
end

-- The registers and the evidence room answer with the total and the words of the search in front of their rows.
local function register(name, read)
    actions[name] = function(files, lines)
        local total, query = unpack(Wire.split(table.remove(lines, 1), "\t"))
        answer(files, name, name .. " " .. query, {total = tonumber(total), rows = rows(lines, function(line)
            return read(unpack(Wire.split(line, "\t")))
        end)})
    end
end

register("cars", function(plate, wanted, number, role, yard, model, name, sales)
    return {plate = plate, wanted = wanted == "1", number = number, role = role, yard = yard ~= "" and yard or nil, model = model,
            name = name, sales = tonumber(sales) or 0}
end)

function actions.keepers(files, lines)
    local plate = table.remove(lines, 1)
    answer(files, "keepers", "keepers " .. plate, {rows = rows(lines, function(line)
        local at, from, to = unpack(Wire.split(line, "\t"))
        return {at = tonumber(at), from = from, to = to}
    end)})
end

register("arms", function(serial, owner, state, age, licensed, model, name)
    return {serial = serial, owner = owner, state = tonumber(state), at = since(age), licensed = licensed == "1", model = model,
            name = name}
end)

register("exhibits", function(id, kind, age, person, serial, title, name, origin, officer, label)
    return {id = tonumber(id), kind = kind, at = since(age), person = person ~= "" and person or nil, serial = serial,
            title = title, name = name, origin = origin, officer = officer, label = label}
end)

function actions.jail(files, lines)
    answer(files, "jail", "jail", {rows = rows(lines, ticket)})
end

function actions.yard(files, lines)
    local data = {near = {}, held = {}, at = clock.now()}
    for _, line in ipairs(lines) do
        local plate, kind, meters, reason, locked, number, owner = unpack(Wire.split(line, "\t"))
        local car = {plate = plate, kind = tonumber(kind), meters = meters, reason = reason, locked = locked == "1",
                     number = number, owner = owner}
        table.insert(reason == "" and data.near or data.held, car)
    end
    answer(files, "yard", "yard", data)
end

function actions.calls(files, lines)
    local number = table.remove(lines, 1)
    answer(files, "calls", "calls " .. number, {rows = rows(lines, function(line)
        local peer, out, missed, seconds, age, name = line:match("^(%d+) ([01]) ([01]) (%-?%d+) (%d+) (.+)$")
        seconds = tonumber(seconds)
        return {number = peer, out = out == "1", missed = missed == "1", seconds = seconds >= 0 and seconds or nil,
                at = since(age), name = name}
    end)})
end

function actions.log(files, lines)
    answer(files, "log", "log", {rows = rows(lines, function(line)
        local age, name, action, subject = unpack(Wire.split(line, "\t"))
        return {at = since(age), name = name, action = action, subject = subject}
    end)})
end

-- Everything on screen that a change could concern is asked for again. The chat grows by itself, and each look at a list
-- of calls is logged.
function actions.changed(files)
    for place, data in pairs(files.answers) do data.stale = place ~= "chat" and place ~= "calls" or nil end
end

-- These answers move the tablet to another page. The app picks them up when it draws.
function actions.saved(files, lines) files.outcome = {saved = tonumber(lines[1])} end
function actions.deleted(files, lines) files.outcome = {deleted = tonumber(lines[1])} end
function actions.towed(files, lines) files.outcome = {towed = lines[1]} end
function actions.issued(files, lines) files.outcome = {issued = lines[1]} end

function actions.refused(files, lines)
    files.outcome = {refused = lines[1]}
    files.note = {text = Files.reasons[lines[1]] or "Nicht verfügbar", at = clock.now()}
end

local receive = {}

function receive.file(inbox, data)
    local lines = Wire.split(data, "\n")
    local verb = table.remove(lines, 1)
    if verb == "off" then inbox.files = Files.new() return end
    if verb == "news" then
        local kind, title = unpack(Wire.split(lines[1], "\t"))
        return inbox:notify(kind == "notice" and "Neuer Aushang" or "Neue Fahndung", title, "files")
    end
    if actions[verb] then actions[verb](inbox.files, lines) end
end

function receive.bills(inbox, data)
    inbox.bills = {}
    for line in data:gmatch("[^\n]+") do
        local id, age, cents, offences, officer = unpack(Wire.split(line, "\t"))
        table.insert(inbox.bills, {id = tonumber(id), at = since(age), cents = tonumber(cents), offences = offences, officer = officer})
    end
end

function receive.billed(inbox, data)
    local cents, minutes = data:match("^(%d+) (%d+)$")
    if not cents then return end
    local parts = {}
    if cents ~= "0" then parts[1] = Money.format(tonumber(cents)) end
    if minutes ~= "0" then parts[#parts + 1] = minutes .. " Minuten Haft" end
    inbox:notify("Bescheid der Polizei", #parts > 0 and table.concat(parts, "   ·   ") or "Verwarnung ohne Bußgeld", "bank")
end

Files.actions = receive

-- The call sign of a unit, such as "Linde 3".
function Files.sign(unit, department)
    return Units.signs[department] .. " " .. unit.sign
end

return Files
