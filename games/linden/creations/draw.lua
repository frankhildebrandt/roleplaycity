-- How the tab for articles of the project leadership looks, and where its rows and fields lie.
local Fields = require("games.linden.creations.fields")
local Goods = require("games.linden.economy.goods")
local Numbers = require("games.linden.creations.numbers")
local Log = require("games.linden.creations.log")
local Panel = require("games.linden.ui.panel")
local Signs = require("games.linden.creations.signs")
local Text = require("games.linden.social.text")
-- "shown" is how many articles or entries stand on the screen at once. A new article starts as "blank".
local Draw = {shown = 4, blank = {name = "", text = "", grams = 100, w = 1, h = 1, stack = false, sign = "box",
                                  color = "brown", state = "open", note = ""}}
local paper, soft, mint, amber = 0xfff9ee, 0xaac0c2, 0x91e2c6, 0xffc399
local written = {name = true, text = true, note = true}

local function date(at) return os.date("%d.%m.%Y, %H:%M", at) end

-- A field as the form writes it.
function Draw.value(name, item)
    if name == "stack" then return item.stack and "1" or "0" end
    return tostring(item[name])
end

-- Everything that can be chosen on the first page, in the order of the arrow keys.
function Draw.entries(self)
    local entries, data = {}, self.list
    for i, item in ipairs(data and data.rows or {}) do entries[i] = {kind = "item", item = item} end
    if data and data.more then entries[#entries + 1] = {kind = "older", before = data.rows[#data.rows].index} end
    entries[#entries + 1] = {kind = "new"}
    entries[#entries + 1] = {kind = "log"}
    return entries
end

-- The first entry on the screen, so that the chosen one is always visible.
function Draw.first(self, count)
    return math.max(1, math.min(self.index, count) - Draw.shown + 1)
end

-- Divide a row into cells of these shares.
local function split(area, shares)
    local cells, x, gap = {}, area.x, 6
    local room = area.w - gap * (#shares - 1)
    for i, share in ipairs(shares) do
        cells[i] = Panel.rect(x, area.y, room * share, area.h)
        x = x + room * share + gap
    end
    return cells
end

-- Where each of so many entries of the first page lies. Those outside the window have no place.
function Draw.places(self, l, count)
    local places = {}
    local first = Draw.first(self, count - 2)
    for i = first, math.min(count - 2, first + Draw.shown - 1) do places[i] = l.rows[i - first + 2] end
    local foot = split(l.rows[6], {0.5, 0.5})
    places[count - 1], places[count] = foot[1], foot[2]
    return places
end

-- What can be done with an article.
function Draw.actions(item)
    return {{kind = "issue", name = "Ein Stück ins eigene Inventar", button = "Hinzufügen"},
            {kind = "edit", name = "Bearbeiten", button = "Bearbeiten"},
            {kind = item.retired and "restore" or "retire", name = item.retired and "Freigeben" or "Zurückziehen",
             button = item.retired and "Freigeben" or "Zurückziehen"},
            {kind = "log", name = "Protokoll", button = "Ansehen"}}
end

function Draw.buttons(l)
    local foot = split(l.rows[6], {0.5, 0.5})
    return {l.rows[4], l.rows[5], foot[1], foot[2]}
end

-- The fields of the form in the order of the arrow keys. Every new article starts with the same state.
function Draw.names(self)
    local names = {}
    for _, name in ipairs(Fields.order) do
        if name ~= "state" or self.item then names[#names + 1] = name end
    end
    return names
end

function Draw.final(self, name)
    return self.item ~= nil and self.item.issued > 0 and Fields.fixed[name] == true
end

function Draw.cells(self, l)
    local sizes = split(l.rows[3], {0.28, 0.21, 0.21, 0.30})
    local looks = split(l.rows[4], self.item and {0.32, 0.27, 0.41} or {0.5, 0.5})
    local head, last = l.rows[5], l.rows[6]
    local cells = {l.rows[1], l.rows[2], unpack(sizes)}
    for _, cell in ipairs(looks) do cells[#cells + 1] = cell end
    cells[#cells + 1] = Panel.rect(head.x, head.y, head.w, last.y + last.h - head.y)
    return cells
end

-- The largest letters with which a text fits into an area. What is still too long loses its beginning or its end.
local function fitted(font, parts, width, height, size, least, tail)
    local lines
    for letters = size, least, -1 do
        lines = {}
        for _, part in ipairs(parts) do
            for _, line in ipairs(Text.wrap(part[1], font, letters, width)) do lines[#lines + 1] = {line, part[2]} end
        end
        size = letters
        if #lines * (size + 3) <= height then return lines, size end
    end
    local room = math.max(1, math.floor(height / (size + 3)))
    if tail then return {unpack(lines, #lines - room + 1)}, size end
    lines = {unpack(lines, 1, room)}
    lines[room] = {lines[room][1]:gsub("%s+$", "") .. " ...", lines[room][2]}
    return lines, size
end

local function paragraph(ui, l, from, to, ...)
    local head, last = l.rows[from], l.rows[to]
    local lines, size = fitted(ui.hud.fonts.body, {...}, l.size, last.y + last.h - head.y, l.small and 14 or 17, 10)
    for i, line in ipairs(lines) do
        Panel.label(ui.hud.fonts.body, line[1], l.x, head.y + (i - 0.5) * (size + 3), size, line[2], l.size)
    end
end

-- A field that takes letters. Without any it shows what belongs there.
local function entry(ui, l, area, text, hint, active)
    local font, pad = ui.hud.fonts.body, l.small and 10 or 16
    local x, room = area.x + pad, area.w - 2 * pad
    Panel.row(area, active)
    local lines, size = fitted(font, {{text, paper}}, room, area.h - 4, l.small and 14 or 17, 10, true)
    local step = size + 3
    local top = area.cy - (math.max(1, #lines) - 1) * step / 2
    for i, line in ipairs(lines) do Panel.label(font, line[1], x, top + (i - 1) * step, size, line[2], room) end
    if #lines == 0 then Panel.label(font, hint, x + 5, top, size, soft, room - 5) end
    if active and clock.now() % 1 < 0.6 then
        local line = lines[#lines] and lines[#lines][1] or ""
        overlay.rect(x + math.min(room, font:width(line, size, 0)) + 1, top + (math.max(1, #lines) - 1) * step - size / 2, 1.5, size, 0, mint)
    end
end

-- A number or a choice with its title above.
local function cell(ui, l, area, title, value, active, final)
    local fonts, pad, size = ui.hud.fonts, l.small and 8 or 12, l.small and 13 or 17
    local dy = l.small and 7 or 10
    Panel.row(area, active)
    Panel.label(fonts.body, title, area.x + pad, area.cy - dy, size - 3, soft, area.w - 2 * pad)
    Panel.label(fonts.bold, value, area.x + pad, area.cy + dy - 1, size, final and soft or paper, area.w - 2 * pad)
end

local function picture(item, x, y, size)
    overlay.push(x, y, size / 48)
    Signs.draw(item)
    overlay.pop()
end

local function row(ui, l, area, title, detail, value, color, selected, item)
    local fonts, small = ui.hud.fonts, l.small
    local pad, size = small and 10 or 16, small and 14 or 17
    local dy = detail and area.h >= 30 and (small and 8 or 11) or 0
    Panel.row(area, selected)
    local x = area.x + pad
    if item then
        local art = math.min(area.h - 4, 44)
        picture(item, x + art / 2 - 2, area.cy, art)
        x = x + art + 4
    end
    local room = area.x + area.w - pad - x
    Panel.label(fonts.bold, title, x, area.cy - dy, size, paper, room * (value and 0.66 or 1))
    if dy > 0 then Panel.label(fonts.body, detail, x, area.cy + dy, size - 2, soft, room) end
    if value then Panel.label(fonts.bold, value, x + room, area.cy - dy, size - 1, color, room * 0.32, "right") end
end

local function measures(item)
    return ("%d × %d  ·  %d g%s"):format(item.w, item.h, item.grams, item.stack and "  ·  stapelbar" or "")
end

local function standing(item)
    if item.retired then return "Zurückgezogen", soft end
    return Fields.say("state", item.state), item.state == "open" and amber or mint
end

local pages = {}

-- Every page returns its hint, the name of the button and whether that works right now.
function pages.list(ui, self, l)
    entry(ui, l, l.rows[1], self.search.value, "Name oder Kennung suchen", true)
    local entries = Draw.entries(self)
    local places = Draw.places(self, l, #entries)
    for i, one in ipairs(entries) do
        local area, selected = places[i], i == self.index
        if area and one.kind == "item" then
            local item = one.item
            local value, color = standing(item)
            row(ui, l, area, item.name, ("%s  ·  %d ausgegeben"):format(Numbers.id(item.index), item.issued), value, color,
                selected, item)
        elseif area then
            local name = one.kind == "older" and "Ältere anzeigen" or one.kind == "new" and "Neuer Gegenstand" or "Protokoll"
            row(ui, l, area, name, nil, nil, nil, selected)
        end
    end
    if not self.list or self.due then return "Liste wird geladen ...", "Auswählen", false end
    if #self.list.rows == 0 then
        paragraph(ui, l, 2, 3, {Text.trim(self.search.value) == "" and "Noch keine eigenen Gegenstände." or "Nichts gefunden.", soft})
    end
    local kind = entries[math.min(self.index, #entries)].kind
    return "Pfeile wählen, Enter öffnet", kind == "new" and "Anlegen" or kind == "item" and "Öffnen" or "Ansehen", true
end

function pages.item(ui, self, l)
    local item = self.item
    local value, color = standing(item)
    row(ui, l, l.rows[1], item.name, Numbers.id(item.index) .. "  ·  " .. measures(item), value, color, false, item)
    paragraph(ui, l, 2, 3, {item.text == "" and "Ohne Beschreibung" or item.text, paper},
        {("%d ausgegeben  ·  Angelegt von %s, %s Uhr"):format(item.issued, item.author, date(item.at)), soft},
        item.note ~= "" and {"Notiz: " .. item.note, soft} or nil)
    local actions = Draw.actions(item)
    for i, area in ipairs(Draw.buttons(l)) do row(ui, l, area, actions[i].name, nil, nil, nil, i == self.index) end
    local chosen = actions[self.index]
    if self.confirm then
        return item.retired and "Wieder ausgeben lassen?" or "Keine neuen Stücke mehr? Vorhandene bleiben.",
            "Ja, " .. chosen.name, true
    end
    if chosen.kind == "issue" and item.retired then return "Zurückgezogen. Es gibt keine neuen Stücke.", chosen.button, false end
    return "Pfeile wählen, Enter bestätigt", chosen.button, true
end

function pages.form(ui, self, l)
    local names, cells = Draw.names(self), Draw.cells(self, l)
    for i, name in ipairs(names) do
        local value, active = self.form[name].value, i == self.index
        if written[name] then
            entry(ui, l, cells[i], value, name == "note" and "Notiz: Was soll daraus werden?" or Fields.titles[name], active)
        else
            local final = Draw.final(self, name)
            if name == "stack" then value = Fields.say("stack", value == "1")
            elseif Fields.choices[name] then value = Fields.say(name, value)
            elseif active and not final and clock.now() % 1 < 0.6 then value = value .. "|" end
            cell(ui, l, cells[i], name == "grams" and "Gewicht in g" or Fields.titles[name], value, active, final)
        end
    end
    -- The sign as everybody will see it.
    local look = cells[7]
    local art = math.min(look.h - 6, 40)
    picture({sign = self.form.sign.value, color = self.form.color.value}, look.x + look.w - art / 2 - 6, look.cy, art)
    local name = names[self.index]
    local hint = "Pfeile links und rechts ändern den Wert"
    if Draw.final(self, name) then hint = "Steht fest, weil es schon Stücke gibt."
    elseif written[name] then
        hint = ("%s  ·  noch %d Zeichen"):format(Fields.titles[name], Fields[name] - Text.length(self.form[name].value))
    elseif name == "grams" or name == "w" or name == "h" then
        hint = ("%s  ·  1 bis %d"):format(Fields.titles[name], Fields[name])
    end
    return hint, self.item and "Speichern" or "Für alle anlegen", true
end

-- Below the entries stands all about the chosen one.
function pages.log(ui, self, l)
    local data = self.log
    if not data then return "Protokoll wird geladen ...", "", false end
    if #data.rows == 0 then
        paragraph(ui, l, 1, 1, {"Noch keine Einträge.", soft})
        return "", "", false
    end
    local first = Draw.first(self, #data.rows)
    for i = 1, Draw.shown do
        local item = data.rows[first + i - 1]
        if item then
            row(ui, l, l.rows[i], ("%s  ·  %s"):format(Log.deeds[item.deed] or item.deed, Goods[item.good].name),
                ("%s  ·  %s"):format(date(item.at), item.author), item.amount > 0 and item.amount .. " Stück" or nil, mint,
                first + i - 1 == self.index)
        end
    end
    local chosen = data.rows[math.min(self.index, #data.rows)]
    paragraph(ui, l, 5, 6, {("%s  ·  Von %s, Konto %s:"):format(Numbers.id(chosen.good), chosen.author, chosen.account), soft}, {chosen.detail, paper})
    if self.question then return "Protokoll wird geladen ...", "Ältere", false end
    return data.more and "Pfeile wählen, Enter zeigt ältere" or "Pfeile wählen", data.more and "Ältere" or "", data.more
end

function Draw.panel(ui, self, l, tabs, page)
    local fonts = ui.hud.fonts
    Panel.draw(l, fonts, "Gegenstände", "F5  ·  Leitung", tabs, page)
    local hint, action, ready = pages[self.page](ui, self, l)
    local note = ui.note or ui.pending and "Warte auf den Server ..."
    Panel.label(fonts.body, note or hint, l.x, l.note, l.small and 13 or 16,
        ui.note and (self.success and mint or amber) or self.confirm and amber or soft, l.size)
    Panel.button(fonts.bold, l.back, (self.page == "list" and self.before == 0) and "Schließen" or "Zurück", false, l.small)
    if action ~= "" then Panel.button(fonts.bold, l.next, action, ready and not ui.pending, l.small) end
end

return Draw
