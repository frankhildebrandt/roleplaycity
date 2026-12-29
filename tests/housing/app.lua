local App = require("games.linden.housing.app")
local Homes = require("games.linden.housing.homes")
local Fixture = require("tests.housing.fixture")
local Housing = require("games.linden.housing.inbox")
local flat, f = Homes[1], Fixture.new()
local inbox = require("games.linden.social.inbox").new()
local box, hud, ui = Housing.new(), {scroll = 0}, {}
inbox.housing = box
local calls = 0
function f.receive(id, payload) if id == 1 then box:receive(payload) end end
local a, b = f:join(1, "Nora"), f:join(2, "Emil")
local view = {me = a, inbox = inbox}

function hud:send(message)
    calls = calls+1
    f.sim.tick = f.sim.tick+30
    f.service:receive(a, assert(message:match("^housing (.+)$")))
end
function hud.dispatch(action) hud.last = action end
function hud:dismiss() self.closed = true end
function hud:show(action) self.target = action end

-- Check logical tablet bounds even in a dedicated build. The separate graphics test drives the real frame.
function ui:area(id, x, y, w, h)
    assert(id:sub(1, 1) == "@" and x >= 0 and y > 85 and w > 0 and h > 0
        and x+w <= self.w and y+h <= self.h-24, id)
    self.controls[id] = true
end
function ui:button(id, label, x, y, w, h)
    assert(type(label) == "string")
    self:area(id, x, y, w, h)
end
function ui:text(value, x, y, size, _, width)
    assert(type(value) == "string" and x > 0 and x <= self.w and y > 85 and y < self.h-24 and width > 0)
    self.labels[value] = true
end
local function noop() end
local saved = overlay
overlay = {rect = noop, line = noop, circle = noop}
local function draw(height)
    ui.controls, ui.labels, ui.h = {}, {}, height or 520
    ui.w = math.floor(ui.h * 1.53)
    App.draw(ui, view, hud)
end
local function press(action)
    draw()
    assert(ui.controls["@" .. action], action)
    App.press(action, view, hud)
end

draw(672)
assert(not ui.controls["@ask rent"])
press("travel")
assert(hud.closed and hud.last == "travel:moewenhof")
f:at(a, -.52, -1.32)
for _, home in ipairs(Homes) do
    press("choose " .. home.id)
    draw()
    assert(ui.controls["@ask rent"] and ui.labels[home.title])
end
press("choose backbord")
press("ask rent")
press("cancel")
press("ask rent")
assert(calls == 0)
press("confirm")
assert(calls == 1 and box.homes.backbord.role == "owner")
press("ask extend")
f:send(a, flat, "extend", "extended")
App.press("confirm", view, hud)
assert(calls == 1)
press("tab keys")
press("tab give")
press("contacts")
assert(hud.target == "contacts")
Fixture.connect(a, b)
inbox:receive("contact " .. b.number .. " 2 " .. b.characterName)
for i = 1, 6 do inbox:receive("contact 52" .. i .. " " .. i+2 .. " Lea West") end
draw(672)
for _ = 1, 4 do press("next") end
press("ask grant " .. b.number)
press("confirm")
press("tab keys")
local key = box.homes.backbord.keys[1]
inbox:receive("gone " .. b.number)
press("ask revoke " .. key.ticket)
press("confirm")
assert(#box.homes.backbord.keys == 0)
f:at(b, -1.25, -3.09)
box:sync(nil, inbox)
assert(not box.page and inbox.alert.app == "thread")
f:send(b, flat, "ring", "rang")
draw()
assert(box.page.tab == "bell")
press("admit " .. box.homes.backbord.rings[1].ticket)
assert(f.service.bell:admitted(b, flat))
f:at(a, -3.3, -3.05)
press("tab furnish")
for i, piece in ipairs({"chair", "music", "lamp"}) do
    press("slot " .. i)
    press("pick " .. piece)
    assert(box.homes.backbord.items[i] == piece)
end
draw(672)
press("pick empty")
assert(not box.homes.backbord.items[3])
press("tab contract")
press("ask quit")
press("confirm")
assert(box.homes.backbord.role == "free" and not Homes.at(a.x, a.z))
f:at(b, -3.1, -3.05)
f:send(b, flat, "rent", "rented")
f:at(a, -1.27, -3.02)
press("ring")
assert(f.service.bell.visits[a])
box:receive("unavailable")
draw()
assert(not next(ui.controls))
overlay = saved
print("PASS housing app, tablet bounds, priced confirmations, contacts, bell and placement")
