-- Everybody in a job, the highest rank first.
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local People = {}

function People.draw(ui, a, c)
    local job, answer = Rows.job(c, c.page.job), Stack.fetch(c, "people " .. c.page.job)
    if not job or not answer then return Rows.loading(ui, a) end
    local people = Rows.people(answer)
    local body = Rows.head(ui, a, job.name, Rows.count(answer.total, "Eine Person", "Leute"))
    if c.jobs.role == "admin" then ui:button("@hire", "Einstellen", a.x + a.w - 150, a.y + 4, 150, 38) end
    if #people == 0 then return Parts.empty(ui, body, "Noch niemand", "Unter Einstellen findest du Leute mit Namen oder Nummer.") end
    Widgets.list(ui, c.hud, people, body.y, a.y + a.h, 52, function(person, x, y, w)
        Rows.person(ui, person, "@person " .. person.id, job.byID[person.rank] and job.byID[person.rank].title or "", x, y, w)
    end, a.x, a.w)
end

function People.press(verb, value, c)
    if verb == "hire" then return Stack.go(c, {name = "find", job = c.page.job}) end
    local answer = Stack.fetch(c, "people " .. c.page.job)
    for _, person in ipairs(verb == "person" and answer and Rows.people(answer) or {}) do
        if person.id == value then return Stack.go(c, {name = "person", person = person, job = c.page.job}) end
    end
end

return People
