-- What the pages of the jobs share: words, the ranks of a job and the entries of the log.
local Money = require("games.linden.economy.money")
local Own = require("games.linden.jobs.own")
local Rights = require("games.linden.jobs.rights")
local Register = require("games.linden.jobs.register")
local Parts = require("games.linden.devices.files.parts")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Rows = {stations = {[0] = "Ohne Dienststelle", "Polizei", "Klinik", "Werkstatt"}}

function Rows.loading(ui, a) Parts.empty(ui, a, "Einen Moment", "Die Daten werden geladen.") end

function Rows.pay(cents) return cents > 0 and "+ " .. Money.format(cents) or "Kein Lohn" end

function Rows.count(count, one, many) return count == 1 and one or count .. " " .. many end

-- Whether the own rank in a business has a right.
function Rows.may(c, id, right)
    local job = Own.find(c.view.inbox, id)
    return job ~= nil and job.business and job.rights[right] == true
end

-- The buttons below a list that the server sends in parts. Returns their height.
function Rows.foot(ui, a, page, answer, more)
    local y = a.y + a.h - 36
    if page.before then Widgets.quiet(ui, "@newest", "Neueste", a.x, y, 130, 32) end
    if more then Widgets.quiet(ui, "@older " .. answer.rows[#answer.rows][1], "Ältere", a.x + a.w - 130, y, 130, 32) end
    return (more or page.before) and 44 or 0
end

function Rows.turn(verb, value, c)
    if verb == "older" then c.page.before, c.hud.scroll = tonumber(value), 0
    elseif verb == "newest" then c.page.before, c.hud.scroll = nil, 0 end
end

-- A job as the server describes it, with the ranks from the highest to the lowest.
function Rows.job(c, id)
    local answer = Stack.fetch(c, "job " .. id)
    if not answer or answer.job then return answer and answer.job end
    local job = {id = id, revision = tonumber(answer.head[2]), base = tonumber(answer.head[3]), name = answer.head[4],
                 business = answer.head[5] == "1", ranks = {}, byID = {}}
    for i, row in ipairs(answer.rows) do
        local rank = {id = tonumber(row[1]), pay = tonumber(row[2]), grade = tonumber(row[3]),
                      rights = Rights.read(row[4], job.base) or {}, title = row[5], place = #answer.rows - i + 1}
        job.ranks[i], job.byID[rank.id] = rank, rank
    end
    answer.job = job
    return job
end

-- The title of the lowest rank something asks for.
function Rows.lowest(job, id)
    return job.byID[id] and "Ab " .. job.byID[id].title or "Alle Ränge mit dem Recht"
end

-- The next choice for the lowest rank: all, then from the lowest to the highest and around.
function Rows.raise(job, id)
    local place = job.byID[id] and job.byID[id].place or 0
    for _, rank in ipairs(job.ranks) do if rank.place == place + 1 then return rank.id end end
    return 0
end

function Rows.entry(row)
    return Register:read(table.concat(row, "\t"))
end

function Rows.head(ui, a, title, note)
    ui:text(title, a.x, a.y + 14, 22, ui.theme.ink, a.w, nil, "bold")
    if note then ui:text(note, a.x, a.y + 38, 16, ui.theme.soft, a.w) end
    local used = note and 58 or 36
    return {x = a.x, y = a.y + used, w = a.w, h = a.h - used}
end

-- A person in a list, with a dot that tells whether somebody is here or on duty.
function Rows.person(ui, person, id, about, x, y, w)
    Widgets.row(ui, id, x, y, w, 52)
    overlay.circle(x + 16, y + 25, 5.5, person.state == 2 and 0x3f9a6a or person.state == 1 and 0xd08a2e or ui.theme.quiet)
    ui:text(person.name, x + 34, y + 17, 18, ui.theme.ink, w * 0.5, nil, "bold")
    ui:text(person.id .. (person.account ~= "" and "  ·  Konto " .. person.account or ""), x + 34, y + 38, 14, ui.theme.soft, w * 0.5)
    ui:text(about, x + w - 12, y + 26, 16, ui.theme.accent, w * 0.42, "right", "bold")
end

function Rows.people(answer)
    if answer.people then return answer.people end
    answer.people = {}
    for i, row in ipairs(answer.rows) do
        answer.people[i] = {id = row[1], rank = tonumber(row[2]), state = tonumber(row[3]), account = row[4], name = row[5],
                            jobs = tonumber(row[6])}
    end
    return answer.people
end

return Rows
