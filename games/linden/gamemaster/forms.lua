-- The forms of the menu: an announcement, the sky and a guest role. Each lists its rows, says what is still missing and
-- turns into an order. A row holds typed text or a list of choices {value, label}.
local Field = require("games.linden.devices.field")
local Identity = require("games.linden.character.identity")
local Look = require("games.linden.character.look")
local Orders = require("games.linden.gamemaster.orders")
local Registration = require("games.linden.character.registration")
local Scenes = require("games.linden.gamemaster.scenes")
local Templates = require("games.linden.editor.templates")
local Text = require("games.linden.social.text")
local Forms = {}

local function steps(values, label)
    local list = {}
    for i, value in ipairs(values) do list[i] = {value, label(value)} end
    return list
end

local minutes = steps({5, 10, 30, 60, 120, 240}, function(value) return value .. " min" end)
local fades = steps({0, 30, 60, 120, 300, 600}, Orders.fade)
local kinds = {{"weather", "Wetter"}, {"clock", "Uhrzeit"}}
local times, places, looks = {}, {}, {{false, "Gewürfelt, Körper Typ A", 1}, {false, "Gewürfelt, Körper Typ B", 2}}
for time = 0, 1410, 30 do times[#times + 1] = {time, Orders.time(time)} end
for _, place in ipairs(Orders.places) do if place[1] ~= "near" then places[#places + 1] = place end end
for _, radius in ipairs({25, 50, 100, 250, 500, 1000}) do
    places[#places + 1] = {"near", radius .. " m um dich", radius}
end
for i = 2, #Templates.names do looks[i + 1] = {Templates.codes[i], Templates.names[i]} end

local function text(title, limit, options)
    local row = {title = title, field = Field.new(limit)}
    for name, value in pairs(options or {}) do row[name] = value end
    return row
end

local function choice(title, list, at)
    return {title = title, list = list, at = at or 1}
end

local function chosen(row)
    return row.list[row.at][1]
end

local function notice()
    local sender, message = text("Absender", Orders.sender), text("Text", Text.limit, {tall = true})
    local place, time = choice("Ort", places), choice("Dauer", minutes, 3)
    local form, rows = {}, {sender, message, place, time}
    function form.rows() return rows end
    function form.missing()
        return not Text.valid(sender.field.value, Orders.sender) and "Der Absender fehlt."
            or not Text.valid(message.field.value) and "Der Text fehlt." or nil
    end
    function form.order()
        return {verb = "notice", place = chosen(place), radius = place.list[place.at][3] or 0,
                minutes = chosen(time), sender = sender.field.value, text = message.field.value}
    end
    return form
end

local function sky()
    local kind, weather = choice("Ändern", kinds), choice("Wetter", Orders.weather)
    local clock = choice("Uhrzeit", times, 41)
    local fade, time = choice("Übergang", fades, 3), choice("Dauer", minutes, 3)
    local form = {}
    function form.rows() return {kind, chosen(kind) == "clock" and clock or weather, fade, time} end
    function form.missing() end
    function form.order()
        return {verb = chosen(kind), sky = chosen(weather), time = chosen(clock), fade = chosen(fade),
                minutes = chosen(time)}
    end
    return form
end

-- A figure out of the dice looks different every time and about as old as the person is.
local function roll(age, body)
    local look
    repeat look = Identity.generate(math.random) until look.body == body
    look.age = age < 32 and 1 or age < 55 and 2 or 3
    return Look.encode(look)
end

local function role()
    local name, years = text("Name", Registration.limit), text("Alter", 2)
    years.field.only = "%d"
    local look = choice("Aussehen", looks)
    local form, rows = {}, {name, years, look}
    local function person() return Text.trim(name.field.value), tonumber(years.field.value) end
    function form.rows() return rows end
    function form.missing()
        local called, age = person()
        return not Registration.valid(called, 18) and "Ein Name mit 2 bis 32 Buchstaben fehlt."
            or not Registration.valid(called, age) and "Ein Alter von 18 bis 99 fehlt." or nil
    end
    function form.order()
        local called, age = person()
        return {verb = "role", name = called, age = age, look = chosen(look) or roll(age, look.list[look.at][3])}
    end
    return form
end

function Forms.new()
    return {notice = notice(), sky = sky(), role = role(), scene = text("Neue Szene", Scenes.name)}
end

-- Every list starts again behind its end.
function Forms.shift(row, delta)
    row.at = (row.at - 1 + delta) % #row.list + 1
end

return Forms
