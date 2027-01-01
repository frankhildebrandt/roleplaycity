-- What the server told the job app, and the own job of the figure.
local Money = require("games.linden.economy.money")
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

-- After a change everything on screen is asked for again.
function actions.done(jobs)
    jobs.reply, jobs.answers = {done = true, at = clock.now()}, {}
end

function actions.refused(jobs, reason)
    jobs.reply, jobs.answers = {reason = Jobs.reasons[reason] or Jobs.reasons.invalid, at = clock.now()}, {}
end

function Jobs.actions.jobs(inbox, detail)
    local verb, rest = detail:match("^(%l+) ?(.*)$")
    if actions[verb] then actions[verb](inbox.jobs, rest) end
end

local function read(detail)
    local news, id, job, base, pay, grade, rights, name, title, doors = unpack(Wire.split(detail, "\t"))
    if not doors then return news == "1" end
    local list = {}
    for number in doors:gmatch("%d+") do list[tonumber(number)] = true end
    base = tonumber(base)
    return news == "1", {rank = tonumber(id), id = tonumber(job), base = base, pay = tonumber(pay), grade = tonumber(grade),
                         rights = Rights.read(rights, base) or {}, name = name, title = title, doors = list}
end

local function welcome(job)
    local parts = {job.title}
    if job.pay > 0 then parts[2] = Money.format(job.pay) .. " Zuschlag" end
    if job.rights.duty then parts[#parts + 1] = job.base > 0 and "Dienst mit E in der Umkleide" or "Dienst über die App Jobs" end
    return table.concat(parts, "  ·  ")
end

function Jobs.actions.job(inbox, detail)
    local before, news = inbox.job, nil
    news, inbox.job = read(detail)
    if not news then return end
    if inbox.job then inbox:notify(inbox.job.name, welcome(inbox.job), "jobs")
    else inbox:notify(before and before.name or "Job", "Du arbeitest hier nicht mehr.", "home") end
end

return Jobs
