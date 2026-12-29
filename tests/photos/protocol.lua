local Fixture = require("tests.photos.fixture")
local Wire = require("games.linden.photos.wire")
local Profiles = require("engine.profiles")
local store = Profiles.temporary(8)
local test = Fixture.new(store)
local owner, guest, silent = test:join(1, "Mila"), test:join(2, "Emil"), test:join(3, "Jule")
local a, b = owner.inbox, guest.inbox
local bytes = string.rep("\0\n\t\255", Wire.bytes / 4)
local function upload(tag)
    Wire.send(bytes, Wire.upload, "part " .. tag .. " ", function(packet) test:ask(owner, packet, 0) end)
end
assert(test:ask(owner, "image 1") == "error image unavailable")
assert(test:ask(owner, "open") == "ready" and test:ask(guest, "open") == "ready")
assert(a.key ~= b.key and not a.key:find(owner.name, 1, true))
assert(test:ask(guest, "open", 0) == "error open wait")
for _, bad in ipairs({"post ", "post hallo\0", "post \n", "post " .. string.rep("ü", 121), "publish 0 hey",
    "publish 1 \tbad", "publish 1 \192\128", "publish 1 \255", "publish 1 " .. string.rep("W", 121)}) do
    test:ask(owner, bad)
    assert(not test.service.peers[owner].upload and #a.items == 0)
end

-- A duplicate, a gap, a short chunk, and late completion never publish a partial image.
local part = bytes:sub(1, Wire.upload)
for _, packet in ipairs({"part 1 1 " .. part, "part 1 3 " .. part, "part 1 2 x", "part 1 2 " .. part .. "x"}) do
    test:ask(owner, "publish 1 ")
    test:ask(owner, "part 1 1 " .. part, 0)
    assert(test:ask(owner, packet, 0) == "error publish invalid")
    upload(1)
    assert(#a.items == 0 and not test.service.peers[owner].upload)
end
test:ask(owner, "publish 2 ")
test:ask(owner, "part 2 1 " .. part, 901)
assert(not test.service.peers[owner].upload)
test:ask(owner, "publish 2 Abgebrochen")
assert(test:ask(owner, "publish 2 Neuer Versuch", 0) == "error publish wait")
upload(2)
assert(#a.items == 0 and not test.service.peers[owner].upload)
test:ask(owner, "publish 3 Abendlicht am Kai")
upload(2)
assert(#a.items == 0)
upload(3)
local entry = assert(b.items[1])
assert(#a.items == 1 and entry.author == a.me and entry.name == "Mila West" and entry.photo)
assert(owner.parts == 0 and guest.parts == 0 and silent.messages == 0)
local id = entry.id
b.loading = {id = id}
test:ask(guest, "image " .. id)
assert(b.picture.pixels == bytes and guest.parts == math.ceil(Wire.bytes / Wire.download))
assert(test:ask(guest, "image " .. id, 0) == "error image wait")
assert(test:ask(guest, "remove " .. id) == "error remove denied" and a:find(id))
assert(test:ask(guest, "comment " .. id .. " \0") == "error comment invalid")
assert(test:ask(guest, "follow " .. b.me .. " 1") == "error follow invalid")
assert(test:ask(guest, "follow 9999 1") == "error follow gone")
test:ask(guest, "follow " .. a.me .. " 1")
test:ask(guest, "like " .. id .. " 1")
test:ask(guest, "like " .. id .. " 1")
assert(entry.likes == 1 and entry.liked and not a.items[1].liked and b.follows[a.me])
b.thread = {id = id, notes = {}}
test:ask(guest, "notes " .. id)
test:ask(guest, "comment " .. id .. " Schön hier!")
assert(entry.count == 1 and b.thread.notes[1].mine and a.items[1].count == 1)
assert(test:ask(owner, "erase " .. id .. " 1") == "error erase denied")
assert(silent.messages == 0)

-- A recycled slot and a character reset each receive a different personal scope.
local previous = a.key
test.service:leave(owner)
local fresh = test:join(owner.id, "Mila", true)
test:ask(fresh, "open")
assert(fresh.inbox.key ~= previous and test:ask(fresh, "remove " .. id) == "error remove denied")
test:ask(owner, "remove " .. id)
assert(b:find(id))
test.service:leave(fresh)
owner = test:join(1, "Mila")
test:ask(owner, "open")
assert(owner.inbox.key == previous)

-- Inject damaged records and a rejected transaction. No failed read is followed by a write.
local read, write = store.readRecord, store.writeGroup
local corrupt, writes = nil, 0
function store:readRecord(key)
    if key == corrupt then return nil, "damaged" end
    return read(self, key)
end
function store:writeGroup(changes)
    writes = writes + 1
    if self.failed then return false end
    return write(self, changes)
end
for key, request in pairs({users = "open", feed = "remove 1", ["image-1"] = "remove 1",
    ["image-2"] = "post Test", ["follows-" .. b.me] = "follow " .. a.me .. " 0"}) do
    corrupt = "photos/" .. key
    local actor = key:match("^follows") and guest or owner
    assert(test:ask(actor, request):match(" store$") and writes == 0)
end
corrupt, store.failed = nil, true
assert(test:ask(owner, "remove 1") == "error remove store" and b:find(1))
assert(test:ask(guest, "like 1 0") == "error like store" and entry.liked)
assert(test:ask(guest, "comment 1 Noch da") == "error comment store" and entry.count == 1)
store.failed = false
test:ask(guest, "erase 1 1")
assert(entry.count == 0 and not next(b.thread.notes))
test:ask(owner, "remove 1")
assert(not b:find(1) and not b.picture and not b.thread and not owner.inbox:find(1))
assert(test:ask(guest, "image 1") == "error image gone")

-- Bounded retention reuses image slots without reusing public post numbers.
test:ask(owner, "publish 4 Bild")
upload(4)
for n = 1, Wire.posts do test:ask(owner, "post Tag " .. n) end
assert(#b.items == Wire.posts and not b:find(2) and b.items[1].caption == "Tag " .. Wire.posts)
assert(test:ask(guest, "image 2") == "error image gone" and silent.messages == 0)
guest.number = nil
assert(test:ask(guest, "open") == "error open unavailable")
