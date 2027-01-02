-- Look for a person to give it a job. The server team sees everybody, a leader needs a name or the number.
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Find = {}

local function place(c)
    local text = Text.trim(c.page.text or "") or ""
    return "find " .. (c.page.job or 0) .. (text ~= "" and " " .. text or "")
end

-- Without a job of the page only the server team looks, and learns how many jobs somebody has.
local function about(c, person)
    if c.page.job then return person.rank > 0 and "Gehört schon dazu" or "" end
    return person.jobs == 0 and "Ohne Job" or Rows.count(person.jobs, "Ein Job", "Jobs")
end

function Find.draw(ui, a, c)
    local page = c.page
    page.search = page.search or Field.new(32)
    page.focus = page.search
    local top = Field.draw(ui, page.search, a.x, a.y, a.w, 1, "Name oder Nummer, dann Enter", c.time) + 10
    local list, answer = {x = a.x, y = top, w = a.w, h = a.y + a.h - top}, nil
    if c.jobs.role ~= "admin" and Text.length(page.text or "") < 3 then
        return Parts.empty(ui, list, "Wen suchst du?", "Gib die ersten drei Buchstaben des Namens oder die ganze Nummer ein.")
    end
    answer = Stack.fetch(c, place(c))
    if not answer then return Rows.loading(ui, list) end
    local people = Rows.people(answer)
    if #people == 0 then return Parts.empty(ui, list, "Niemand gefunden", "Prüfe die Schreibweise.") end
    Widgets.list(ui, c.hud, people, top, a.y + a.h, 52, function(person, x, y, w)
        Rows.person(ui, person, "@person " .. person.id, about(c, person), x, y, w)
    end, a.x, a.w)
    Parts.more(ui, a, answer)
end

function Find.submit(c)
    c.page.text, c.hud.scroll = c.page.search.value, 0
end

function Find.press(verb, value, c)
    local answer = Stack.fetch(c, place(c))
    for _, person in ipairs(verb == "person" and answer and Rows.people(answer) or {}) do
        if person.id == value then
            return Stack.go(c, {name = "person", person = person, job = c.page.job})
        end
    end
end

return Find
