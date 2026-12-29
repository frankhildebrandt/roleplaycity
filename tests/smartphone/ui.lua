local Hud = require("games.linden.hud")
local Fixture = require("tests.smartphone.fixture")
local f = Fixture.new()
local a, one = f:join(1, "A", "Özlem Nord")
local b, two = f:join(2, "B", "Ben West")
f:exchange(a, b)
local inputBefore, focus = input, window.focused
local event, last = {}, nil
window.focused = function() return not event.blur end
input = {
    pressed = function(code) return code == event.key end,
    repeated = function() return false end, clicked = function() return false end,
    command = function() return false end, wheel = function() return 0 end,
    codepoint = function() return event.chars and table.remove(event.chars, 1) or 0 end,
}
local function user(player, inbox, device)
    local view = {me = player, inbox = inbox}
    local hud = Hud.new({}, function(action)
        assert(action:sub(1,4) == "app ")
        last = action
        f:send(player, action:sub(5))
    end)
    hud:launch(device, view)
    local function press(action)
        hud:press(action, view)
        hud:sync(view)
    end
    local function type(keys)
        event = keys
        assert(hud:control(view, 1/60))
        hud:sync(view)
        event = {}
    end
    return hud, press, type
end

local phone, tap, type = user(a, one, "phone")
tap("messages")
tap("groups")
tap("newgroup")
type({chars = {80, 84, 72, 32, 220, 223}, key = string.byte("P")})
assert(phone.app == "newgroup" and one.groupDraft == "PTH Üß")
type({key = key.backspace})
f.writeError = true
tap("@create")
assert(one.groupDraft == "PTH Ü" and not one.creating and phone.app == "newgroup")
f.writeError = false
type({key = key.enter})
local id = one.rooms[1].number
assert(not one.groupDraft and phone.app == "members" and phone.number == id)
tap("invitees")
tap("invite " .. id .. " " .. b.number)
local tablet, click, write = user(b, two, "tablet")
click("messages")
click("groups")
click("invitation " .. id)
click("accept " .. id)
assert(tablet.app == "thread" and tablet.number == id and two:unread() == 0)
write({chars = {84, 101, 115, 116}, key = string.byte("T")})
write({key = key.enter})
assert(two.groups[id].draft == "" and one:unread() == 1 and one.groups[id].history[1].author == b.characterName)
tap("back")
tap("back")
assert(phone.app == "thread" and one:unread() == 0 and last == "app seen " .. id .. " 1")
tap("dial")
tap("pin")
assert(last == "app seen " .. id .. " 1" and phone.app == "thread")
tap("members")
tap("leavegroup")
tap("leave " .. id)
assert(not one.groups[id] and phone.app == "groups" and #two.groups[id].members == 1)
f.sim:leave(b.id)
tap("messages")
tap("thread " .. b.number)
type({blur = true, chars = {120}})
assert(not one.contacts[b.number].draft)
type({chars = {77, 111, 105, 110}})
tap("send")
assert(last == "app text " .. b.number .. " Moin" and one.contacts[b.number].draft == "")
tap("dial")
tap("pin")
assert(last == "app text " .. b.number .. " Moin")
tap("block")
tap("block " .. b.number)
assert(phone.app == "contacts" and one.blocked[b.number])
tap("blocked")
tap("unblock " .. b.number)
assert(not next(one.blocked) and not one.contacts[b.number])
input, window.focused = inputBefore, focus
