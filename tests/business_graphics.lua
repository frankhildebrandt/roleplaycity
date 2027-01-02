-- check3d business. The boss runs a café on the tablet: store, bills, cash book and wages. A customer finds the counter
-- open or closed and pays a bill in Langford Pay, and a right that ends closes its page at once.
local Record = require("games.linden.accounts.record")
local Rights = require("games.linden.jobs.rights")
local test = require("tests.device_client")
local client, me, guest, step, click, sim = test.client, test.me, test.guest, test.step, test.button, test.sim
local hud, inbox = client.hud, client.session.inbox
local service = client.world.exchange
local jobs, catalog, companies = service.jobs, client.world.jobs, service.companies
local now, real = clock.now(), clock.now
clock.now = function() return now end

local function settle(capture)
    for i = 1, 4 do
        now = now + 0.6
        step(nil, i == 4 and capture or nil)
    end
end

local function has(id)
    for _, box in ipairs(hud.frame.areas) do if box.id == id then return true end end
    return false
end

local function write(text) step({chars = {text:byte(1, -1)}}) end
local function press(id, capture)
    click(id)
    settle(capture)
end

-- A button that asks once more.
local function confirm(id, capture)
    press(id, capture)
    press(id)
end

me.created, guest.created = true, true
me.characterName, guest.characterName = "Frank Winter", "Mira Albrecht"
me.phone.name, guest.phone.name = me.characterName, guest.characterName
me.economy.bank, guest.economy.bank = 500000, 500000
service:receive(me, "offer 2")
test.remote("agree " .. me.number)
local by = {name = "Ada", account = "Ada"}
local cafe = catalog:create("Café am Kai", 0, by)
local all = "duty,doors,cars,hotline,lead,ledger,deposit,withdraw,transfer,stock,bill"
local boss = catalog:saveRank(cafe, nil, {title = "Inhaberin", pay = 0, grade = 1, rights = Rights.read(all, 0)}, by)
local help = catalog:saveRank(cafe, nil, {title = "Aushilfe", pay = 1800, grade = 1, rights = Rights.read("duty", 0)}, by)
jobs:assign("Frank:0", boss, "Frank Winter", by)
jobs:assign("Mira:0", help, "Mira Albrecht", by)

-- The server team opens the business and hands a shop over.
me.admin = {}
jobs:update()
step({key = string.byte("T")})
click("jobs")
settle()
press("@tab 2")
press("@open 4")
press("@go company", "betrieb-neu")
press("@open", "betrieb-leer")
press("@go shops", "betrieb-laeden")
confirm("@shop cafe 1", "betrieb-laeden-sicher")
assert(companies:at("cafe") == cafe)
press("back")
me.admin = nil
jobs:update()
settle()

-- Money in, goods in. Typing after the first tap asks again.
press("@tab 2", "betrieb-seite")
press("@money deposit deposit")
write("350")
settle("betrieb-einzahlen")
confirm("@pay 4 35000")
assert(companies:of(cafe).balance == 35000 and me.economy.bank == 465000)
press("@go stock stock")
press("@step 10")
press("@order coffee 10")
press("@order pastry 10")
press("@step 1")
press("@order water 1", "betrieb-lager")
press("@order water -1")
assert(companies:of(cafe).stock.coffee == 10 and not companies:of(cafe).stock.water)
press("back")

-- A bill to a contact, and a wage that is more than the account holds.
press("@go bills bill", "betrieb-rechnungen-leer")
press("@new")
write("mir")
settle("betrieb-rechnung-kontakt")
press("@to " .. guest.number)
write("48,50")
step({key = key.enter})
write("Torte fuer die Feier am Samstag")
settle("betrieb-rechnung")
local words = ("@pay 4 4850\t%s\tTorte fuer die Feier am Samstag"):format(guest.number)
press(words, "betrieb-rechnung-sicher")
press(words)
assert(#companies:of(cafe).bills == 1 and #test.peer.invoices == 1)
settle("betrieb-rechnungen")
press("back")
press("@money reward transfer")
write(guest.number)
press("@sum")
write("400")
press("@purpose")
write("Umbau der Theke")
settle("betrieb-auftrag")
confirm(("@pay 4 40000\t%s\tUmbau der Theke"):format(guest.number))
local open = Record.due(companies:of(cafe), "Mira")
assert(open > 0 and companies:of(cafe).balance == 0 and guest.economy.bank == 500000 + 40000 - open)
settle("betrieb-konto")
me.admin = {}
jobs:update()
settle("betrieb-serverleitung")
assert(has("@waive Mira " .. open))
me.admin = nil
jobs:update()
settle()
-- A sale has the share of the city right above it, as the latest entry comes first.
assert(not companies:sell(cafe, {cents = 640, by = companies.person(me.phone), purpose = "Verkauf: 2 × Cappuccino"}, function() end))
press("@go book ledger", "betrieb-kassenbuch")
press("back")

-- More open bills than one page holds. The oldest is two pages away and can still be taken back.
local oldest = companies:of(cafe).bills[1].id
assert(not companies:book(cafe, function(account)
    for i = 1, 90 do
        Record.post(account, 0, {figure = "Gast:0", name = "123456"}, "Rechnung")
        account.bills[#account.bills + 1] = {id = Record.last(account), cents = i * 100, figure = "Gast:0", name = "123456",
                                             by = me.number, purpose = "Monatskarte"}
    end
end))
press("@go bills bill", "betrieb-rechnungen-viele")
for page = 1, 2 do press("@older " .. companies:of(cafe).bills[#companies:of(cafe).bills - 40 * page + 1].id) end
settle("betrieb-rechnungen-aelteste")
hud.scroll = 1000000
settle()
confirm("@revoke " .. oldest)
press("@newest")
assert(#companies:of(cafe).bills == 90 and not hud:sheet("jobs").page.before)

-- Somebody settles all the older ones. The page goes back to the newest instead of looking empty.
press("@older " .. companies:of(cafe).bills[51].id)
assert(not companies:book(cafe, function(account) account.bills = {unpack(account.bills, 51)} end))
inbox:receive("jobs stale")
settle()
assert(not hud:sheet("jobs").page.before and has("@revoke " .. companies:of(cafe).bills[40].id))
press("back")

-- The same pages in the smallest window, then the right to see the money ends while its page is open.
window.resize(560, 420)
settle("betrieb-klein")
press("@go stock stock", "betrieb-klein-lager")
press("back")
press("@money transfer transfer", "betrieb-klein-form")
press("back")
press("@go book ledger", "betrieb-klein-kassenbuch")
window.resize(1280, 800)
assert(hud:sheet("jobs").page.name == "book")
catalog:saveRank(cafe, boss, {title = "Inhaberin", pay = 0, grade = 1, rights = Rights.read("duty,stock", 0)}, by)
jobs:renew(cafe)
step()
assert(hud:sheet("jobs").page.name == "company")
settle("betrieb-ohne-konto")
assert(not has("@go book ledger") and has("@go stock stock") and not has("@money deposit deposit"))

-- The worker sees the open wage on the own page.
jobs:assign("Frank:0", help, "Frank Winter", by)
assert(not service.accounts:book("$4", function(account)
    Record.earn(account, "Frank", me.number, 2550 * 1800)
end))
settle("betrieb-mein-lohn")
assert(inbox.jobs.answers["wage 4"].head[2] == "2550")

-- The wage grows on duty without a word to the tablet. Whoever takes it out again sees the sum of that moment.
service.accounts:earn("$4", "Frank", me.number, 100 * 1800)
hud:dismiss()
settle()
step({key = string.byte("T")})
click("jobs")
settle("betrieb-mein-lohn-spaeter")
assert(inbox.jobs.answers["wage 4"].head[2] == "2650")

-- Three open bills in Langford Pay. One is paid from the account.
local bar = catalog:create("Nachtanker", 0, by)
jobs:assign("Mira:0", catalog:saveRank(bar, nil, {title = "Wirtin", pay = 0, grade = 1, rights = Rights.read("duty,bill", 0)}, by), "Mira", by)
assert(not companies:book(bar, function(account) account.company = true end))
for i, purpose in ipairs({"Saalmiete", "Drei Runden Kaigold für den ganzen Tisch und ein Glas, das nicht mehr steht", "Garderobe"}) do
    test.remote(("jobs bill %d %d\t%s\t%s"):format(bar.id, i * 1250, me.number, purpose))
    if i == 2 then
        click("home")
        click("page 2")
        click("bank")
        settle("langford-zwei")
    end
end
settle("langford-rechnungen")
press("@dues", "langford-offen")
hud:sheet("bank").note = "Nicht genug Guthaben."
settle("langford-offen-absage")
local second = inbox.invoices[2]
local id = ("invoice %d %d"):format(second.job, second.id)
press("@due " .. id, "langford-rechnung")
press("@settle " .. id .. " cash", "langford-bar-fern")
local bank = me.economy.bank
press("@settle " .. id .. " bank", "langford-bezahlt")
assert(me.economy.bank == bank - 2500 and #inbox.invoices == 2 and companies:of(bar).balance == 2250)
window.resize(560, 420)
settle("langford-klein")
press("@due " .. ("invoice %d %d"):format(inbox.invoices[1].job, inbox.invoices[1].id), "langford-klein-rechnung")
clock.now = real
print("PASS business | opening, shops, store, bills, wages, cash book, lost right and Langford Pay")
