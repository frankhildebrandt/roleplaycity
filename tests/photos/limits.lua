local Fixture = require("tests.photos.fixture")
local Wire = require("games.linden.photos.wire")
local test = Fixture.new()
local owner, guest = test:join(1, "Mila"), test:join(2, "Emil")
test:ask(owner, "open")
test:ask(guest, "open")
test:ask(owner, "post " .. string.rep("ö", Wire.caption))
local b = guest.inbox
b.thread = {id = 1, notes = {}}
test:ask(guest, "notes 1")
for i = 1, Wire.comments do test:ask(guest, "comment 1 " .. string.rep("ü", Wire.comment)) end
assert(#b.thread.notes == Wire.comments and b.items[1].count == Wire.comments)
assert(test:ask(guest, "comment 1 Noch einer") == "error comment full")
test:ask(guest, "erase 1 1")
test:ask(guest, "comment 1 Neu")
assert(#b.thread.notes == Wire.comments and b.thread.notes[Wire.comments].id == Wire.comments + 1)

local store = test.service.feed.store
local feed = assert(store:feed())
for i = 1, Wire.likes do feed.items[1].likes[i+10] = true end
assert(store:save(feed))
assert(test:ask(guest, "like 1 1") == "error like full")
assert(not b.items[1].liked)

-- A viewer can also unsubscribe after the last post of a followed author has expired.
local first
for i = 1, Wire.follows+1 do
    local author = test:join(3, "Person" .. i)
    test:ask(author, "open")
    first = first or author.inbox.me
    test:ask(author, "post Hallo")
    local reply = test:ask(guest, "follow " .. author.inbox.me .. " 1")
    if i > Wire.follows then assert(reply == "error follow full") end
    test.service:leave(author)
end
assert(Wire.count(b.follows) == Wire.follows and #b.items == Wire.posts)
assert(not b.thread and not b:find(1))
test:ask(guest, "follow " .. first .. " 0")
assert(Wire.count(b.follows) == Wire.follows - 1)

-- Throttle request bursts and suppress repeated notices on the same tick.
test:ask(guest, "open")
for i = 1, 7 do test:ask(guest, "image 1", 0) end
assert(test:ask(guest, "post Wieder da", 0) == "error post wait")
local messages = guest.messages
for i = 1, 32 do test:ask(guest, "open", 0) end
assert(guest.messages == messages)

-- Returning to a cached card cancels any in-flight download for a different card.
local inbox = require("games.linden.photos.inbox").new()
inbox:receive("hello 3 " .. string.rep("a", 22))
for i = 1, 2 do inbox:receive("row " .. i .. " 2 120 1 0 0 0 Emil\tBild") end
inbox:receive("ready")
local held = {id = 1, pixels = string.rep("a", Wire.bytes)}
inbox.picture = held
local sent = {}
local hud = {send = function(_, data) sent[#sent+1] = data end}
inbox:load(hud, 2)
inbox:receive("part 2 1 " .. string.rep("b", Wire.download))
inbox:load(hud, 1)
assert(inbox.picture == held and not inbox.loading and #sent == 1)
inbox:load(hud, 2)
inbox:receive("part 2 2 " .. string.rep("b", Wire.download))
assert(inbox.picture == held and not inbox.loading)
inbox:load(hud, 2)
inbox:receive("gone 2")
assert(inbox.picture == held and not inbox.loading)
inbox.mode, inbox.thread = "notes", {id = 1}
inbox:receive("error notes wait")
assert(inbox.mode == "feed" and not inbox.thread)
inbox.album = {items = {held}}
inbox:receive("hello 4 " .. string.rep("a", 22))
assert(inbox.me == 4 and not inbox.picture and not inbox.album and not inbox.ready)
