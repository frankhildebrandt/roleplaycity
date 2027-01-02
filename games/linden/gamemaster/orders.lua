-- What a game master can set off, as one line of text. The menu writes it, the server checks and runs it, and a prepared
-- scene keeps exactly the same line.
local Look = require("games.linden.character.look")
local Registration = require("games.linden.character.registration")
local Text = require("games.linden.social.text")
local Orders = {
    limit = 1200, sender = 32,
    weather = {{"sun", "Sonne"}, {"clouds", "Wolken"}, {"rain", "Regen"}, {"fog", "Nebel"}, {"storm", "Gewitter"}},
    places = {{"all", "Alle Inseln"}, {"lindenholm", "Lindenholm"}, {"klint", "Klint"}, {"near", "Umkreis"}},
}

local function names(list)
    local index = {}
    for _, entry in ipairs(list) do index[entry[1]] = entry[2] end
    return index
end
local skies, places = names(Orders.weather), names(Orders.places)

local function whole(text, low, high)
    local n = tonumber(text)
    return n and n >= low and n <= high and n or nil
end

-- How long a change takes in seconds and how long it lasts in minutes.
local function span(order, fade, minutes)
    order.fade, order.minutes = whole(fade, 0, 600), whole(minutes, 1, 240)
    return order.fade and order.minutes and order or nil
end

local readers = {}

function readers.notice(data)
    local place, radius, minutes, sender, text = data:match("^(%l+) (%d+) (%d+) ([^\t]+)\t([^\t]+)$")
    if not places[place] or not Text.valid(sender, Orders.sender) or not Text.valid(text) then return end
    local order = {place = place, radius = whole(radius, place == "near" and 10 or 0, 5000),
                   minutes = whole(minutes, 1, 240), sender = Text.trim(sender), text = Text.trim(text)}
    return order.radius and order.minutes and order or nil
end

function readers.weather(data)
    local sky, fade, minutes = data:match("^(%l+) (%d+) (%d+)$")
    return skies[sky] and span({sky = sky}, fade, minutes) or nil
end

-- The time of day in minutes since midnight.
function readers.clock(data)
    local time, fade, minutes = data:match("^(%d+) (%d+) (%d+)$")
    time = time and whole(time, 0, 1439)
    return time and span({time = time}, fade, minutes) or nil
end

function readers.role(data)
    local age, look, name = data:match("^(%d%d) (%S+) (.+)$")
    age = tonumber(age)
    if not Registration.valid(name, age) or not Look.valid(look) then return end
    return {age = age, look = look, name = name}
end

function readers.hide(data)
    return data == "" and {} or nil
end

function Orders.read(line)
    if #line > Orders.limit then return end
    local verb, data = line:match("^(%l+) ?(.*)$")
    local order = readers[verb] and readers[verb](data)
    if order then order.verb = verb end
    return order
end

local writers = {
    notice = function(o) return ("%s %d %d %s\t%s"):format(o.place, o.radius, o.minutes, o.sender, o.text) end,
    weather = function(o) return ("%s %d %d"):format(o.sky, o.fade, o.minutes) end,
    clock = function(o) return ("%d %d %d"):format(o.time, o.fade, o.minutes) end,
    role = function(o) return ("%d %s %s"):format(o.age, o.look, o.name) end,
    hide = function() return "" end,
}

function Orders.write(order)
    return order.verb .. " " .. writers[order.verb](order)
end

function Orders.time(minutes)
    return ("%02d:%02d"):format(math.floor(minutes / 60), minutes % 60)
end

function Orders.place(order)
    return order.place == "near" and ("Umkreis %d m"):format(order.radius) or places[order.place]
end

-- How long a change takes.
function Orders.fade(seconds)
    return seconds == 0 and "Sofort" or seconds < 60 and seconds .. " s" or ("%g min"):format(seconds / 60)
end

local function course(order)
    return Orders.fade(order.fade) .. (order.fade > 0 and " Übergang" or "") .. " · " .. order.minutes .. " min"
end

local titles = {
    notice = function(o) return "Durchsage · " .. o.sender, ("%s · %d min: %s"):format(Orders.place(o), o.minutes, o.text) end,
    weather = function(o) return "Wetter · " .. skies[o.sky], course(o) end,
    clock = function(o) return "Uhrzeit · " .. Orders.time(o.time), course(o) end,
    role = function(o) return "Gastrolle · " .. o.name, o.age .. " Jahre" end,
    hide = function() return "Unsichtbar", "Niemand sieht oder hört die Figur" end,
}

-- A title and a line of detail for the menu and the log.
function Orders.describe(order)
    return titles[order.verb](order)
end

return Orders
