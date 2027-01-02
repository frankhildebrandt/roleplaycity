-- The economy page in the admin menu with the real server behind it: every section opens, a change goes out once, a great
-- one asks again, and the page shows what the server says.
local Input = require("tests.admin.input")
local Money = require("games.linden.economy.money")
local Rates = require("games.linden.treasury.rates")
local Style = require("games.linden.treasury.ui.style")

local function page(width, height)
    local ui = Input.new()
    ui.width, ui.height = width, height
    local sections = {"Übersicht", "Quellen", "Beträge", "Stadtkasse", "Protokoll", "Telefonzellen"}
    local treasury = ui.f.sim.service.treasury

    -- Time passes between two steps, so the page asks again when it wants to.
    local now, clocked = clock.now(), clock.now
    clock.now = function() return now end
    local function step(event)
        now = now + 6
        ui:step(event)
        ui:step()
    end
    local function click(area) step({x = area.cx, y = area.cy}) end
    local function open(index)
        click(Style.layout(#ui.layout.tabs, #sections).sections[index])
        assert(ui.hud.admin.economy.section == index, sections[index])
    end
    local function confirm() click(ui.layout.next) end
    local function write(text)
        ui:type(text)
        ui:step()
    end

    ui:key(key.f5)
    ui:tab(7)
    step()
    assert(ui.labels["Wirtschaft"] and ui.labels["Geld im Umlauf"] and ui.labels["Stimmt"] and ui.labels["Keine Auffälligkeiten."])
    open(2)
    assert(ui.labels["Startgeld"] and ui.labels["Zusammen"])
    local flows = ui.inbox.money.pages.view.flows
    for i = 1, 14 do flows[i] = {source = require("games.linden.treasury.flows")[i].id, sums = {i, 0, i, 0, i, 0, i, 0}} end
    for _ = 1, 3 do ui:key(key.down) end
    ui:key(key.up)
    assert(height > 600 or ui.hud.admin.economy.scroll == 2)

    -- The first row is the head of a group. A change within the double needs no second question.
    open(3)
    step({key = key.down})
    assert(ui.labels["Grundgehalt je halbe Stunde"])
    write("150")
    confirm()
    assert(Money.salary == 15000 and ui.labels["Geändert. Der neue Wert gilt sofort."] and ui.labels["150,00 EUR"])
    write("500")
    confirm()
    assert(Money.salary == 15000 and ui.labels["Ja, wirklich"])
    ui:key(key.escape)
    assert(ui.menu and not ui.labels["Ja, wirklich"])
    confirm()
    confirm()
    assert(Money.salary == 50000)
    write("0,5")
    ui:step({key = key.enter})
    assert(Money.salary == 50000 and not ui.last:find("set basic 50000 50", 1, true), "A value below the limit never goes out")
    ui:key(key.escape)

    -- Another lead changes the same amount meanwhile.
    treasury.settings:set({name = "Ada", account = "Ada"}, "basic", 50000, 55000)
    step()
    assert(ui.labels["550,00 EUR"])

    open(5)
    assert(ui.labels["Protokoll"] and ui.labels["vorher 500,00 EUR"])
    step({key = key.down})
    confirm()
    assert(Money.salary == 55000 and ui.labels["Ja, wirklich"])
    confirm()
    assert(Money.salary == 50000 and ui.labels["Zurückgenommen."])

    -- Older entries come below the ones before, also with the keyboard, twice at once or after another answer.
    local number = Rates.value(Rates.byID.parcel)
    for i = 1, 117 do treasury.settings:set({name = "Ada", account = "Ada"}, "parcel", number + (i - 1) % 2, number + i % 2) end
    open(5)
    local log, server = ui.inbox.money.pages, ui.f.sim.service
    step()
    local latest = log.log.items[1].id
    assert(#log.log.items == 50 and log.log.more)
    for _ = 1, 51 do ui:key(key.down) end
    ui.hold = true
    ui:key(key.enter)
    assert(ui.last == "app admin money log " .. latest - 49, ui.last)
    ui.hold = nil
    server.treasury:receive(ui.me, "view")
    server.treasury:receive(ui.me, "log " .. latest - 49)
    server.treasury:receive(ui.me, "log " .. latest - 49)
    assert(#log.log.items == 100)
    for i, item in ipairs(log.log.items) do assert(item.id == latest - i + 1) end
    Rates.apply("parcel", number)

    open(4)
    assert(ui.labels["Guthaben"] and ui.labels["Noch keine Einträge."])
    write("-5")
    confirm()
    assert(ui.f.sim.service.accounts:open("$city").balance == 0)
    ui:key(key.escape)
    write("1000")
    confirm()
    assert(ui.labels["Ja, wirklich"] and ui.f.sim.service.accounts:open("$city").balance == 0)
    confirm()
    assert(ui.f.sim.service.accounts:open("$city").balance == 100000 and ui.labels["Gebucht."])
    step()
    assert(ui.labels["Zuschuss"] and ui.labels["+ 1.000,00 EUR"])

    -- Without the right the page closes, and a new one starts at the overview.
    ui.f:roles(ui.me, {moderation = true})
    ui:step()
    assert(not ui.menu)
    clock.now = clocked
    ui:close()
    Rates.reset()
end

page(560, 420)
page(1280, 800)
print("PASS treasury.ui | sections, change, second question, undo, grant and rights at two sizes")
