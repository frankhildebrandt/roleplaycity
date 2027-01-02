-- What an article of the project leadership consists of, on the wire and in the form. The first fields make up the
-- article and are public. The state and the note belong to the leadership.
local Extras = require("games.linden.creations.extras")
local Goods = require("games.linden.economy.goods")
local Numbers = require("games.linden.creations.numbers")
local Signs = require("games.linden.creations.signs")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Fields = {
    -- In letters. Names stay as short as those of the fixed list, a description fits into the menu of a small window.
    name = 24, text = 80, note = 200,
    grams = 30000, w = 8, h = 6,
    public = {"name", "text", "grams", "w", "h", "stack", "sign", "color"},
    order = {"name", "text", "grams", "w", "h", "stack", "sign", "color", "state", "note"},
    -- These decide whether a piece still fits where it lies, so they are final once there is one.
    fixed = {grams = true, w = true, h = true, stack = true},
    titles = {name = "Name", text = "Beschreibung", grams = "Gewicht", w = "Breite", h = "Höhe", stack = "Stapelbar",
              sign = "Zeichen", color = "Farbe", state = "Stand", note = "Notiz"},
    -- What is to become of an article. The names stand in the database.
    states = {{id = "open", name = "Offen"}, {id = "planned", name = "Modell geplant"}, {id = "done", name = "Umgesetzt"},
              {id = "bare", name = "Bleibt ohne Modell"}},
}
for i, state in ipairs(Fields.states) do state.index, Fields.states[state.id] = i, state end
Fields.choices = {sign = Signs.list, color = Signs.colors, state = Fields.states}

local function within(value, most) return value % 1 == 0 and value >= 1 and value <= most end

local function valid(item)
    return Text.valid(item.name, Fields.name) and Wire.optional(item.text, Fields.text) and Wire.optional(item.note, Fields.note)
        and within(item.grams, Fields.grams) and within(item.w, Fields.w) and within(item.h, Fields.h)
        and Signs.list[item.sign] and Signs.colors[item.color] and Fields.states[item.state]
end

-- Read the fields of a request, or nothing if one of them is wrong.
function Fields.read(data)
    local parts, item = Wire.split(data, "\t"), {}
    if #parts ~= #Fields.order then return end
    for i, key in ipairs(Fields.order) do item[key] = parts[i] end
    for _, key in ipairs({"grams", "w", "h"}) do
        if not item[key]:match("^%d%d?%d?%d?%d?$") then return end
        item[key] = tonumber(item[key])
    end
    for _, key in ipairs({"name", "text", "note"}) do
        -- Trimming a long text takes long. A letter of the allowed ones has at most two bytes.
        if #item[key] > 2 * Fields[key] then return end
        item[key] = Text.trim(item[key])
    end
    if item.stack ~= "0" and item.stack ~= "1" then return end
    item.stack = item.stack == "1"
    return valid(item) and item or nil
end

local function values(item, order)
    local list = {}
    for i, key in ipairs(order) do
        local value = item[key]
        if type(value) == "boolean" then value = value and 1 or 0 end
        list[i] = value
    end
    return unpack(list)
end

function Fields.write(item) return Wire.row(values(item, Fields.order)) end

-- The line that every player gets.
function Fields.describe(item)
    return Wire.row(item.index, item.retired and 1 or 0, values(item, Fields.public))
end

-- The other end of that line.
function Fields.parse(line)
    local parts = Wire.split(line, "\t")
    local item = {index = Numbers.index(tonumber(parts[1])), retired = parts[2] == "1"}
    if not item.index or #parts ~= #Fields.public + 2 then return end
    for i, key in ipairs(Fields.public) do item[key] = parts[i + 2] end
    for _, key in ipairs({"grams", "w", "h"}) do item[key] = tonumber(item[key]) end
    if not (item.grams and item.w and item.h) then return end
    item.stack = item.stack == "1"
    return item
end

-- Bring the article in the list of all goods up to date. The entry stays the same, so whoever holds it sees the change.
-- What the code says about it goes first.
function Fields.apply(item)
    local good = Goods[item.index]
    for _, key in ipairs(Fields.public) do good[key] = item[key] end
    for key, value in pairs(Extras[good.id] or {}) do good[key] = value end
    return good
end

-- Forget what is known about all of them, before the next server says what its numbers stand for.
function Fields.forget()
    for index = Numbers.first, Numbers.last do Goods[index], Goods[Numbers.id(index)] = nil, nil end
end

-- A value in words.
function Fields.say(key, value)
    if Fields.choices[key] then return (Fields.choices[key][value] or {name = value}).name end
    if key == "stack" then return value and "ja" or "nein" end
    if key == "grams" then return value .. " g" end
    return value == "" and "leer" or tostring(value)
end

return Fields
