-- A job that runs as a business: its money, who still waits for a wage, and the ways to store, bills and cash book. The
-- rank decides what of that is there. The server team sees everything and opens or closes the business here.
local Business = require("games.linden.business.inbox")
local Money = require("games.linden.economy.money")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Company = {confirm = {close = true, waive = true}}
local sections = {{name = "stock", label = "Lager", right = "stock"}, {name = "bills", label = "Rechnungen", right = "bill"},
                  {name = "book", label = "Kassenbuch", right = "ledger"}}
local moves = {{verb = "deposit", label = "Einzahlen"}, {verb = "withdraw", label = "Auszahlen"},
               {verb = "transfer", label = "Überweisen"}, {verb = "reward", label = "Auftrag bezahlen", right = "transfer"}}

local function chips(c, job)
    local list = {}
    for _, section in ipairs(sections) do
        if Rows.may(c, job.id, section.right) or c.jobs.role == "admin" then
            list[#list + 1] = {id = "go " .. section.name .. " " .. section.right, label = section.label}
        end
    end
    if c.jobs.role == "admin" then list[#list + 1] = {id = "go shops", label = "Läden"} end
    return list
end

local function buttons(ui, c, job, x, y, w)
    local column = 0
    for _, move in ipairs(moves) do
        local right = move.right or move.verb
        if Rows.may(c, job.id, right) then
            Widgets.quiet(ui, ("@money %s %s"):format(move.verb, right), move.label, x + column * (w / 2 + 4), y, w / 2 - 4, 42)
            column = column + 1
            if column == 2 then column, y = 0, y + 50 end
        end
    end
    return column > 0 and y + 50 or y
end

local function wages(ui, c, answer, a)
    Parts.title(ui, "Offener Lohn", a.x, a.y + 8, a.w)
    local list = {x = a.x, y = a.y + 24, w = a.w, h = a.h - 24}
    if not answer then return Rows.loading(ui, list) end
    if #answer.rows == 0 then return Parts.empty(ui, list, "Alles bezahlt", "Hier steht, wer noch Lohn bekommt.") end
    ui:text(Money.format(tonumber(answer.head[3])), a.x + a.w, a.y + 8, 16, ui.theme.accent, a.w / 2, "right", "bold")
    Widgets.list(ui, c.hud, answer.rows, list.y, a.y + a.h, 42, function(row, x, y, w)
        local room = row[3] ~= "" and 118 or 8
        Widgets.row(ui, nil, x, y, w, 42)
        ui:text(Business.name(c.view.inbox, row[2]), x + 8, y + 20, 17, ui.theme.ink, w - room - 120, nil, "bold")
        ui:text(Money.format(tonumber(row[1])), x + w - room, y + 20, 17, ui.theme.ink, 110, "right")
        if row[3] == "" then return end
        Parts.confirm(ui, c, ("waive %s %s"):format(row[3], row[1]), "Streichen", x + w - 108, y + 5, 104, 31)
    end, list.x, list.w)
end

local function closed(ui, a, job)
    local body = Rows.head(ui, a, job.name, "Noch kein Betrieb")
    local y = Parts.wrapped(ui, "Ein Betrieb hat ein eigenes Konto, ein Lager und Rechnungen. Den Lohn zahlt dann er und nicht mehr die Stadt.",
        body.x, body.y, math.min(body.w, 560), 17) + 14
    ui:button("@open", "Als Betrieb führen", body.x, y, 260, 44)
end

function Company.draw(ui, a, c)
    local job = Rows.job(c, c.page.job)
    if not job then return Rows.loading(ui, a) end
    if not job.business then return closed(ui, a, job) end
    local sees = Rows.may(c, job.id, "ledger") or c.jobs.role == "admin"
    local answer = sees and Stack.fetch(c, "company " .. job.id)
    local side = math.floor(a.w * 0.42)
    local w = sees and a.w - side - 30 or math.min(a.w, 560)
    local left = Rows.head(ui, {x = a.x, y = a.y, w = w, h = a.h}, job.name, sees and "Firmenkonto" or "Deine Aufgaben im Betrieb")
    local y = left.y
    if sees then
        ui:text(answer and Money.format(tonumber(answer.head[2])) or "...", a.x, y + 16, 32, ui.theme.ink, w, nil, "bold")
        y = y + 48
    end
    y = buttons(ui, c, job, a.x, Parts.chips(ui, chips(c, job), a.x, y, w) + 8, w)
    if c.jobs.role == "admin" then Parts.confirm(ui, c, "close", "Betrieb schließen", a.x, math.max(y, a.y + a.h - 40), w, 38) end
    if sees then wages(ui, c, answer, {x = a.x + a.w - side, y = a.y + 2, w = side, h = a.h - 2}) end
end

function Company.press(verb, value, c)
    local name, right = value:match("^(%l+) ?(%l*)$")
    if verb == "go" then Stack.go(c, {name = name, job = c.page.job, right = right ~= "" and right or nil})
    elseif verb == "money" then Stack.go(c, {name = "money", job = c.page.job, right = right, verb = name})
    elseif verb == "waive" then c.hud:send(("jobs waive %d %s"):format(c.page.job, value))
    elseif verb == "open" then c.hud:send(("jobs firm %d 1"):format(c.page.job))
    elseif verb == "close" then c.hud:send(("jobs firm %d 0"):format(c.page.job)) end
end

return Company
