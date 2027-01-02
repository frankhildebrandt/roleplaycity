-- check3d jobs. The server team sets up a job on the tablet, its leader hires somebody, who works with the app.
local test = require("tests.device_client")
local client, me, guest, step, click = test.client, test.me, test.guest, test.step, test.button
local Rights = require("games.linden.jobs.rights")
local hud, inbox, jobs = client.hud, client.session.inbox, client.world.exchange.jobs
local t = string.byte("T")
local now, real = clock.now(), clock.now
clock.now = function() return now end

-- The page asks at most five times a second, so give the pause a moment between the steps.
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

local function type(text) step({chars = {text:byte(1, -1)}}) end
local function press(id, capture)
    click(id)
    settle(capture)
end

step({key = t})
assert(not has("jobs"), "Without a job there is no app")
step({key = key.escape})
me.admin = {}
jobs:update()
step({key = t}, "jobs-start")
click("jobs")
settle("jobs-liste")

-- A new job with three ranks.
press("@new")
type("Klint Cabs")
settle("jobs-neu")
press("@save")
local cabs = client.world.jobs:sorted()[4]
assert(cabs.name == "Klint Cabs")
press("@open 4", "jobs-job")
press("@new")
type("Schichtleitung")
click("@pay")
for _ = 1, 4 do step({key = key.backspace}) end
type("50")
click("@right hotline")
click("@right lead")
settle("jobs-rang")
press("@save")
local member, chief = unpack(cabs.ranks)
assert(chief.pay == 5000 and chief:may("lead") and chief:may("hotline"))
settle("jobs-raenge")

-- The server team takes a right away while somebody else has the form open. The old form does not bring it back.
press("@rank " .. chief.id)
client.world.jobs:saveRank(cabs, chief, {title = chief.title, pay = 5000, grade = 1,
    rights = Rights.read("duty,doors,cars,hotline", 0)}, {name = "Mira", account = "Mira"})
jobs:renew(cabs)
inbox:receive("jobs stale")
settle()
press("@save", "jobs-rang-veraltet")
assert(not chief:may("lead") and inbox.jobs.reply.reason == inbox.jobs.reasons.changed)
press("@rank " .. chief.id)
press("@right lead")
press("@save")
assert(chief:may("lead") and chief:may("hotline"))

-- The same goes for name and station.
press("@go form")
client.world.jobs:rename(cabs, "Kaicabs", 0, {name = "Mira", account = "Mira"})
inbox:receive("jobs stale")
settle()
press("@save")
assert(cabs.name == "Kaicabs" and inbox.jobs.reply.reason == inbox.jobs.reasons.changed)
client.world.jobs:rename(cabs, "Klint Cabs", 0, {name = "Mira", account = "Mira"})
inbox:receive("jobs stale")
settle()

-- Doors, cars and bays.
press("@go doors")
local item = assert(client.world.locks.doors[1])
me.x, me.z, me.state.floor = item.door.x, item.door.z + 0.6, item.door.floor
press("@add")
settle("jobs-tueren")
assert(#client.world.locks:list(cabs) == 1)
press("back")
press("@go cars")
press("@add 1")
press("@add 3")
press("@lowest 3")
me.state.floor = 0
press("@bay", "jobs-fuhrpark")
assert(client.world.pool:model(cabs, 3).lowest == member.id and #client.world.pool:bays(cabs) == 1)
press("back")

-- Hire two people.
press("@go people")
press("@hire")
type("mira")
step({key = key.enter})
settle("jobs-suche")
press("@person " .. guest.number, "jobs-person")
press("@set " .. chief.id)
assert(guest.rank == chief)
press("back")
settle("jobs-leute")
press("back")
press("@go log", "jobs-protokoll")

-- A member finds duty, hotline and the pool.
me.admin = nil
local mira = {name = "Mira", account = "Mira"}
jobs:assign("Frank:0", chief, "Frank", mira)
jobs:update()
settle()
press("@tab 1", "jobs-mein")
press("@duty")
assert(me.state.duty == 11)
press("@hotline", "jobs-dienst")
assert(inbox.hotline)
press("@tab 2", "jobs-leitung")
assert(has("@person " .. guest.number))

-- A club and the workshop beside it. Another job offers no second shift, and leaving one keeps the rest.
local club = client.world.jobs:create("Moorwölfe", 0, mira)
jobs:assign("Frank:0", club.ranks[1], "Frank", mira)
jobs:assign("Frank:0", client.world.jobs.ranks[13], "Frank", mira)
press("@tab 1", "jobs-mehrere")
press("@own 3", "jobs-anderer")
assert(not has("@duty") and has("@own 4") and has("@own " .. club.id))
press("@own " .. club.id, "jobs-verein")
me.admin = {}
jobs:update()
settle()
press("@tab 3")
type("fra")
step({key = key.enter})
settle("jobs-suche-alle")
press("@person " .. me.number, "jobs-person-mehrere")
me.admin = nil
jobs:update()
settle()
assert(has("@quit " .. club.id) and has("@own 3"), "The page of a job somebody looked at comes back")
click("@quit " .. club.id)
press("@quit " .. club.id)
assert(#me.others == 1 and me.state.duty == 11 and me.rank == chief and not has("@own " .. club.id))

-- Everything also fits the smallest window, and the end of the job closes the app.
me.admin = {}
jobs:update()
window.resize(560, 420)
settle()
press("@tab 1", "jobs-klein-mein")
press("@tab 2", "jobs-klein-liste")
press("@open 4", "jobs-klein-job")
press("@rank " .. chief.id, "jobs-klein-rang")
press("back")
press("@go doors", "jobs-klein-tueren")
press("back")
press("@go cars", "jobs-klein-fuhrpark")
press("back")
press("@go form", "jobs-klein-form")
click("@drop")
press("@drop")
assert(not client.world.jobs.list[4] and me.rank.job.id == 3 and #me.others == 0 and not me.state.duty)
jobs:dismiss("Frank:0", me.rank.job, "Frank", mira)
me.admin = nil
jobs:update()
step()
assert(not has("jobs") and hud.app == "home")
step({key = key.escape})

-- A duty computer shows the files on a screen of its own, without a tablet in the hand.
window.resize(1280, 800)
test.shift(me, 3)
client.world.exchange.records.units:update()
me.x, me.z, me.state.floor = 635.4, 11994.9, 0
step(nil, "jobs-computer-hinweis")
step({key = string.byte("F")})
assert(hud.desk and hud.app == "files" and not me.device)
settle("jobs-computer")
click("back")
assert(not hud.device)
clock.now = real
print("PASS jobs | setup, ranks, doors, cars, people, own job, hotline, small screen and computer")
