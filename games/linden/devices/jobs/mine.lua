-- The own job: begin the duty, sign on to the hotline and take a car from the pool.
local Rooms = require("games.linden.duty.rooms")
local Rights = require("games.linden.jobs.rights")
local models = require("games.linden.vehicles.catalog")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Registration = require("games.linden.vehicles.registration")
local Mine = {}

local function duty(ui, c, x, y, w)
    local on = c.view.me.state.duty ~= nil
    Parts.title(ui, on and "Du bist im Dienst" or "Du bist privat unterwegs", x, y + 8, w)
    if not c.job.rights.duty then return y + 30 end
    if c.job.base > 0 and Rooms.at(c.view.me) ~= c.job.base then
        ui:text("In der Umkleide der Dienststelle wechselst du mit K.", x, y + 34, 16, ui.theme.ink, w)
        return y + 56
    end
    ui:button("@duty", on and "Dienst beenden" or "Dienst beginnen", x, y + 24, w, 42, on and ui.theme.quiet or nil,
        on and ui.theme.ink or nil)
    return y + 82
end

local function hotline(ui, c, x, y, w)
    if not c.job.rights.hotline then return y end
    local on, working = c.view.inbox.hotline, c.view.me.state.duty ~= nil
    Parts.title(ui, on and "Du sitzt an der Hotline" or "Hotline", x, y + 8, w)
    if not working then
        ui:text("Anmelden kannst du dich im Dienst.", x, y + 34, 16, ui.theme.ink, w)
        return y + 56
    end
    ui:button("@hotline", on and "Abmelden" or "Anmelden", x, y + 24, w, 42, on and ui.theme.quiet or nil, on and ui.theme.ink or nil)
    return y + 82
end

local function rights(ui, c, x, y, w)
    Parts.title(ui, "Das darf dein Rang", x, y + 8, w)
    local chips = {}
    for _, right in ipairs(Rights) do if c.job.rights[right.key] then chips[#chips + 1] = {label = right.title} end end
    if #chips == 0 then chips[1] = {label = "Nichts Besonderes"} end
    return Parts.chips(ui, chips, x, y + 24, w)
end

local function pool(ui, c, a)
    Parts.title(ui, "Fuhrpark", a.x, a.y + 8, a.w)
    local list = {x = a.x, y = a.y + 26, w = a.w, h = a.h - 26}
    if not c.job.rights.cars then return Parts.empty(ui, list, "Kein Zugriff", "Dein Rang nutzt den Fuhrpark nicht.") end
    local answer = Stack.fetch(c, "pool")
    if not answer then return Rows.loading(ui, list) end
    local own, bay = tonumber(answer.head[2]), answer.head[4]
    if own > 0 then
        local car = c.view.world.vehicles.list[own]
        local name = Registration.of(own) .. (car and "  ·  " .. car.spec.name or "")
        ui:text(name, list.x, list.y + 16, 18, ui.theme.ink, list.w, nil, "bold")
        ui:text("Alle mit diesem Recht aus deinem Job dürfen ihn fahren.", list.x, list.y + 40, 15, ui.theme.soft, list.w)
        return ui:button("@back", "Am Stellplatz zurückgeben", list.x, list.y + 58, list.w, 42)
    end
    if #answer.rows == 0 then return Parts.empty(ui, list, "Noch leer", "Die Serverleitung stellt die Wagen bereit.") end
    ui:text(bay ~= "" and "Stellplatz: " .. bay or "Noch kein Stellplatz eingerichtet", list.x, list.y + 10, 15, ui.theme.soft, list.w)
    Widgets.list(ui, c.hud, answer.rows, list.y + 26, a.y + a.h, 50, function(row, x, y, w)
        Widgets.row(ui, nil, x, y, w, 50)
        ui:text(models[tonumber(row[1])].name, x + 8, y + 24, 17, ui.theme.ink, w - 120, nil, "bold")
        ui:button("@take " .. row[1], "Holen", x + w - 100, y + 8, 96, 33)
    end, list.x, list.w)
end

function Mine.draw(ui, a, c)
    local job, side = c.job, math.floor(a.w * 0.42)
    local rank = job.title .. "  ·  " .. (job.pay > 0 and Rows.pay(job.pay) .. " je halbe Stunde" or Rows.pay(0))
    local left = Rows.head(ui, {x = a.x, y = a.y, w = a.w - side - 30, h = a.h}, job.name, rank)
    Parts.scroll(ui, left, c, function(y)
        y = hotline(ui, c, left.x, duty(ui, c, left.x, y + 4, left.w), left.w)
        return rights(ui, c, left.x, y, left.w)
    end)
    pool(ui, c, {x = a.x + a.w - side, y = a.y + 2, w = side, h = a.h - 2})
end

function Mine.press(verb, value, c)
    if verb == "duty" then c.hud.dispatch("duty")
    elseif verb == "hotline" then c.hud:send("desk " .. (c.view.inbox.hotline and 0 or 1))
    elseif verb == "take" then c.hud:send("jobs take " .. value)
    elseif verb == "back" then c.hud:send("jobs back") end
end

return Mine
