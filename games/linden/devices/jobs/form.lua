-- Name and station of a job, for a new one or an existing one. An existing one can be dissolved here.
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Form = {confirm = {drop = true}}

-- Fill the fields once. A change of somebody else does not touch what was typed, but the page keeps the revision that it shows,
-- so an old form never undoes that change.
local function prepare(c)
    local page, job = c.page, c.page.job and Rows.job(c, c.page.job)
    if page.title or page.job and not job then return page.title ~= nil, job end
    page.title, page.base, page.revision = Field.new(32), job and job.base or 0, job and job.revision
    page.title.value = job and job.name or ""
    page.focus = page.title
    return true, job
end

local notes = {
    [0] = "Dienst und Hotline laufen über die Apps. Türen, Wagen und Rechte vergibst du frei.",
    "Mit Uniform, Umkleide, Akten, Funk und Hotline der Polizei.",
    "Mit Uniform, Umkleide, Akten, Funk und Hotline der Klinik.",
    "Mit Umkleide, Werkstatt-App, Funk und Hotline von Tiefgang 12.",
}

function Form.draw(ui, a, c)
    local ready, job = prepare(c)
    if not ready then return Rows.loading(ui, a) end
    local page, w = c.page, math.min(a.w, 520)
    local x, station = a.x + (a.w - w) / 2, page.job and page.job <= 3
    ui:text(job and "Job bearbeiten" or "Neuer Job", x, a.y + 14, 22, ui.theme.ink, w, nil, "bold")
    local y = Parts.field(ui, c, "title", page.title, x, a.y + 38, w, 1, "Name des Jobs") + 14
    Parts.title(ui, station and "Diese Dienststelle ist fest" or "Dienststelle", x, y + 8, w)
    local chips = {}
    for base = 0, 3 do
        if not station or base == page.base then
            chips[#chips + 1] = {label = Rows.stations[base], id = not station and "base " .. base or nil, on = base == page.base}
        end
    end
    y = Parts.chips(ui, chips, x, y + 24, w)
    y = Parts.wrapped(ui, notes[page.base], x, y + 4, w, 16) + 14
    local valid = Text.valid(page.title.value, 32)
    ui:button("@save", "Speichern", x, y, w, 44, not valid and ui.theme.quiet or nil, not valid and ui.theme.soft or nil)
    if job and not station then Parts.confirm(ui, c, "drop", "Job auflösen und alle entlassen", x, y + 58, w, 40) end
end

-- The page closes at once. A refusal shows above the page below.
function Form.submit(c)
    local page = c.page
    if not page.title or not Text.valid(page.title.value, 32) then return end
    local job, name = page.job and Rows.job(c, page.job), Text.trim(page.title.value)
    c.hud:send(job and ("jobs rename %d %d %d %s"):format(job.id, page.revision, page.base, name)
        or ("jobs create %d %s"):format(page.base, name))
    Stack.back(c)
end

function Form.press(verb, value, c)
    if verb == "title" then c.page.focus = c.page.title
    elseif verb == "base" then c.page.base = tonumber(value)
    elseif verb == "save" then Form.submit(c)
    elseif verb == "drop" then
        local job = Rows.job(c, c.page.job)
        c.hud:send(("jobs drop %d %d"):format(job.id, c.page.revision))
        Stack.back(c)
        Stack.back(c)
    end
end

return Form
