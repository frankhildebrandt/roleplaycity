local Recipe = require("engine.packages.recipe")
local Text = require("games.linden.social.text")
local bounds = require("games.linden.island.atlas").bounds
local models = require("games.linden.packages.models")

local Services = {
    available = {world = true, menu = true, interaction = true, app = true, command = true, timer = true},
    start = {}, stop = {},
}

local function number(v, min, max)
    local n = tonumber(v)
    assert(n and n >= min and n <= max, "Wert außerhalb des Bereichs " .. min .. " bis " .. max)
    return n
end

local function label(v, width)
    assert(Text.valid(v) and Text.length(v) <= width, "Text ungültig oder zu lang (max. " .. width .. ")")
    return v
end

local function set(t, key, value)
    assert(not t[key], "Eintrag doppelt " .. key)
    t[key] = value
end

local function time(s)
    local h, m = s:match("^(%d%d):(%d%d)$")
    assert(h and tonumber(h) < 24 and tonumber(m) < 60, "Uhrzeit als HH:MM angeben")
    return h * 60 + tonumber(m)
end

local function position(x, z, yaw, lift)
    return {x = number(x, bounds.left, bounds.right), z = number(z, bounds.top, bounds.bottom),
            yaw = number(yaw, -360, 360), lift = number(lift, -2, 500)}
end

Services.start.anchor = {count = 4, add = function(s, ...)
    set(s, "anchor", position(...))
    s.objects, s.items = {}, {}
end}

Services.start.object = {needs = "world", count = 5, add = function(s, model, x, z, lift, yaw)
    assert(models[model], "Unbekanntes Modell " .. model)
    assert(#s.objects < 16, "Höchstens 16 Objekte pro Paket")
    s.objects[#s.objects+1] = {
        model = model, x = number(x, -12, 12), z = number(z, -12, 12),
        lift = number(lift, -0.5, 6), yaw = number(yaw, -360, 360),
    }
end}

Services.start.menu = {needs = "menu", count = 3, add = function(s, title, first, last)
    set(s, "title", label(title, 28))
    s.opens, s.closes = time(first), time(last)
    s.hours = first == last and "Rund um die Uhr" or first .. " bis " .. last .. " Uhr"
end}

Services.start.item = {needs = "menu", count = 2, add = function(s, name, value)
    assert(#s.items < 10, "Höchstens 10 Angebote")
    s.items[#s.items+1] = {name = label(name, 38), value = label(value, 16)}
end}

Services.start.interaction = {needs = "interaction", count = 1, add = function(s, radius)
    set(s, "radius", number(radius, 0.5, 3))
end}

Services.start.app = {needs = "app", count = 1, add = function(s, title)
    set(s, "app", label(title, 16))
end}

Services.start.command = {needs = "command", count = 1, add = function(s, name)
    assert(Recipe.identifier(name), "Befehlsname ungültig")
    set(s, "command", name)
end}

Services.start.special = {needs = "timer", count = 1, add = function(s, seconds)
    set(s, "seconds", Recipe.integer(seconds, 86400, "Intervall"))
end}

Services.stop.notice = {count = 1, add = function(s, message)
    set(s, "notice", label(message, 60))
end}

function Services.check(s)
    assert(s.stateVersion == 1, "Inkompatible Zustandsversion " .. s.stateVersion)
    assert(#s.objects > 0 or s.title, "Paket enthält keine Inhalte")
    if s.title then
        assert(#s.items > 0, "Menü ohne Angebote")
        assert(s.radius or s.app or s.command, "Menü benötigt einen Zugang")
    else
        assert(#s.items == 0 and not (s.radius or s.app or s.command or s.seconds), "Menü fehlt")
    end
    assert(not s.seconds or #s.items >= 2, "Wechselangebot benötigt zwei Einträge")
end

return Services
