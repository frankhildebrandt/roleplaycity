-- What the server told the job app, and the own jobs of the figure.
local Money = require("games.linden.economy.money")
local Own = require("games.linden.jobs.own")
local Rights = require("games.linden.jobs.rights")
local Wire = require("games.linden.records.wire")
local Jobs = {actions = {}}
Jobs.__index = Jobs

Jobs.reasons = {
    rights = "Dafür fehlt dir die Berechtigung.", changed = "Inzwischen hat sich etwas geändert. Bitte erneut prüfen.",
    taken = "Einen Job mit diesem Namen gibt es schon.", full = "Hier ist kein Platz mehr frei.",
    gone = "Das gibt es nicht mehr.", wait = "Bitte kurz warten.", used = "Diesen Rang haben noch Leute.",
    last = "Ein Job braucht mindestens einen Rang.", same = "Das ist schon so eingestellt.",
    door = "Stell dich direkt an die Tür.", owned = "Diese Tür gehört schon einem anderen Job.",
    ground = "Stellplätze gibt es nur im Freien auf dem Boden.", active = "Du hast schon einen Wagen.",
    sold = "Von diesem Modell ist gerade keiner frei.", far = "Fahr dafür zu einem Stellplatz deines Jobs.",
    private = "Dieser Job ist kein Betrieb.", purse = "Dafür reicht dein Guthaben nicht.",
    funds = "Dafür reicht das Firmenkonto nicht.", limit = "Dein Konto oder das Firmenkonto ist voll.",
    stock = "So viel liegt nicht im Lager.", room = "Mehr Stück passen nicht ins Lager.",
    number = "Diese Nummer gibt es nicht.", away = "Diese Person ist gerade nicht erreichbar.",
    target = "Diese Nummer oder diesen Betrieb gibt es nicht.", member = "Diese Person gehört nicht zum Betrieb.",
    blocked = "Das Konto der Person ist voll.", bills = "Es sind schon zu viele Rechnungen offen.",
    occupied = "Diesen Laden führt schon ein anderer Betrieb.", company = "Schließe zuerst den Betrieb.",
    goods = "Im Lager liegt noch Ware.", billed = "Es sind noch Rechnungen offen.",
    unsettled = "Auf dem Firmenkonto darf nur noch der offene Lohn liegen.",
    error = "Speichern fehlgeschlagen. Nichts gebucht.",
    offline = "Die Datenbank ist gerade nicht erreichbar. Versuch es später noch einmal.",
    park = "Der Wagen muss leer sein und stehen.", invalid = "Bitte prüfe die Eingaben.",
}

function Jobs.new()
    return setmetatable({answers = {}}, Jobs)
end

local actions = {}

function actions.role(jobs, role)
    jobs.role = role ~= "-" and role or nil
end

-- An answer is kept under the words it was asked with. Its first line describes the page, the others are rows.
function actions.answer(jobs, detail)
    local lines = Wire.split(detail, "\n")
    local answer = {rows = {}, head = Wire.split(lines[2] or "", "\t")}
    answer.total = tonumber(answer.head[1])
    for i = 3, #lines do if lines[i] ~= "" then answer.rows[#answer.rows + 1] = Wire.split(lines[i], "\t") end end
    jobs.answers[lines[1]] = answer
end

-- Somebody else has changed something. What is on screen stays until the new answer is there.
function actions.stale(jobs)
    jobs.answers = {}
end

-- After a change everything on screen is asked for again.
function actions.done(jobs)
    jobs.reply, jobs.answers = {done = true, at = clock.now()}, {}
end

-- Too many requests say nothing about the answers. Asking for all of them again would only add more.
function actions.refused(jobs, reason)
    jobs.reply = {reason = Jobs.reasons[reason] or Jobs.reasons.invalid, at = clock.now()}
    if reason ~= "wait" then jobs.answers = {} end
end

function Jobs.actions.jobs(inbox, detail)
    local verb, rest = detail:match("^(%l+) ?(.*)$")
    if actions[verb] then actions[verb](inbox.jobs, rest) end
end

local function read(line)
    local id, job, base, pay, grade, duty, rights, business, name, title = unpack(Wire.split(line, "\t"))
    base = tonumber(base)
    return {rank = tonumber(id), id = tonumber(job), base = base, pay = tonumber(pay), grade = tonumber(grade),
            duty = duty == "1", rights = Rights.read(rights, base) or {}, business = business == "1",
            name = name, title = title}
end

-- The doors that any of the jobs opens.
local function doors(text)
    local list = {}
    for number in text:gmatch("%d+") do list[tonumber(number)] = true end
    return list
end

local function welcome(job)
    local parts = {job.title}
    if job.pay > 0 then parts[2] = Money.format(job.pay) .. " je halbe Stunde im Dienst" end
    if job.rights.duty then parts[#parts + 1] = job.base > 0 and "Dienst mit E in der Umkleide" or "Dienst über die App Jobs" end
    return table.concat(parts, "  ·  ")
end

-- `job` is the one somebody works in, off duty the first one, and `others` are all further ones. The rights may have
-- changed, so the pages of the app ask again.
function Jobs.actions.job(inbox, detail)
    local lines = Wire.split(detail, "\n")
    local news, list = unpack(Wire.split(lines[1], "\t"))
    local before = Own.find(inbox, tonumber(news))
    inbox.job, inbox.others, inbox.jobs.answers = nil, {}, {}
    for i = 2, #lines do
        local job = read(lines[i])
        if inbox.job then table.insert(inbox.others, job) else inbox.job, job.doors = job, doors(list) end
    end
    if news == "0" then return end
    local job = Own.find(inbox, tonumber(news))
    if job then inbox:notify(job.name, welcome(job), "jobs")
    else inbox:notify(before and before.name or "Job", "Du gehörst nicht mehr dazu.", "home") end
end

return Jobs
