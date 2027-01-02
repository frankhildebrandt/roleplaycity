-- One rank: its title, pay, uniform and everything it may do.
local Money = require("games.linden.economy.money")
local Rights = require("games.linden.jobs.rights")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Rank = {confirm = {cut = true}}
local most = 1000000

-- Fill the fields once. A new rank begins with the rights of the highest one below it. The page keeps the revision that it
-- shows, so an old form never brings back a right that somebody else took away meanwhile.
local function prepare(c)
    local page, job = c.page, Rows.job(c, c.page.job)
    if page.title or not job then return job end
    local rank, model = job.byID[page.rank], job.byID[page.rank] or job.ranks[1]
    page.title, page.pay, page.rights = Field.new(32), Field.new(8, {only = "[%d,]"}), {}
    page.title.value = rank and rank.title or ""
    page.pay.value = ("%d,%02d"):format(math.floor(model.pay / 100), model.pay % 100)
    page.grade, page.revision = model.grade, job.revision
    for key in pairs(model.rights) do page.rights[key] = rank ~= nil or key ~= "lead" end
    page.focus = page.title
    return job
end

-- Cents, or nil if this is no amount. An empty field is no pay.
local function cents(text)
    if text:match("^0*,?0*$") then return 0 end
    local value = Money.parse(text)
    return value and value <= most and value or nil
end

local function toggles(ui, page, job, x, y, w)
    for _, right in ipairs(Rights) do
        if Rights.shown(right, job) then
            local on = page.rights[right.key]
            local hot = ui:area("@right " .. right.key, x, y, w, 32)
            if hot then overlay.rect(x, y, w, 32, 9, ui.theme.hover) end
            overlay.rect(x + 6, y + 7, 34, 18, 9, on and ui.theme.primary or ui.theme.quiet)
            overlay.circle(x + (on and 31 or 15), y + 16, 6.5, 0xffffff)
            ui:text(right.title, x + 52, y + 16, 16, on and ui.theme.ink or ui.theme.soft, w - 60, nil, on and "bold" or nil)
            y = y + 34
        end
    end
    return y
end

local function basics(ui, c, job, x, y, w)
    local page = c.page
    Parts.title(ui, "Bezeichnung", x, y + 8, w)
    y = Parts.field(ui, c, "title", page.title, x, y + 22, w, 1, "Zum Beispiel Schichtleitung") + 12
    Parts.title(ui, "Lohn je halbe Stunde im Dienst in Euro", x, y + 8, w)
    y = Parts.field(ui, c, "pay", page.pay, x, y + 22, w, 1, "0") + 12
    if job.base == 1 or job.base == 2 then
        Parts.title(ui, "Uniform", x, y + 8, w)
        local chips = {}
        for grade = 1, 5 do chips[grade] = {id = "grade " .. grade, label = "Stufe " .. grade, on = page.grade == grade} end
        y = Parts.chips(ui, chips, x, y + 24, w) + 6
    end
    return y
end

function Rank.draw(ui, a, c)
    local job, page = prepare(c), c.page
    if not job then return Rows.loading(ui, a) end
    local side = math.floor(a.w * 0.52)
    local left = {x = a.x, y = a.y, w = a.w - side - 28, h = a.h}
    left = Rows.head(ui, left, page.rank == 0 and "Neuer Rang" or "Rang bearbeiten", job.name)
    local y = basics(ui, c, job, left.x, left.y, left.w)
    local valid = Text.valid(page.title.value, 32) and cents(page.pay.value)
    ui:button("@save", "Speichern", left.x, a.y + a.h - 44, left.w, 44, not valid and ui.theme.quiet or nil,
        not valid and ui.theme.soft or nil)
    if page.rank > 0 and y + 40 < a.y + a.h - 52 then
        Parts.confirm(ui, c, "cut", "Rang löschen", left.x, a.y + a.h - 92, left.w, 38)
    end
    Parts.title(ui, "Rechte", a.x + a.w - side, a.y + 10, side)
    Parts.scroll(ui, {x = a.x + a.w - side, y = a.y + 26, w = side, h = a.h - 26}, c, function(top)
        return toggles(ui, page, job, a.x + a.w - side, top, side - 14)
    end)
end

function Rank.submit(c)
    local page, job = c.page, Rows.job(c, c.page.job)
    local pay = page.title and cents(page.pay.value)
    if not job or not pay or not Text.valid(page.title.value, 32) then return end
    c.hud:send(("jobs rank %d %d %d\t%s\t%d\t%d\t%s"):format(job.id, page.revision, page.rank, Text.trim(page.title.value), pay,
        page.grade, Rights.write(page.rights)))
    Stack.back(c)
end

function Rank.press(verb, value, c)
    local page, job = c.page, Rows.job(c, c.page.job)
    if verb == "title" or verb == "pay" then page.focus = page[verb]
    elseif verb == "grade" then page.grade = tonumber(value)
    elseif verb == "right" then page.rights[value] = not page.rights[value]
    elseif verb == "save" then Rank.submit(c)
    elseif verb == "cut" and job then
        c.hud:send(("jobs cut %d %d %d"):format(job.id, page.revision, page.rank))
        Stack.back(c)
    end
end

return Rank
