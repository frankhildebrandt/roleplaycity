local Layer = require("games.linden.tattoos.layer")
local Stream = require("games.linden.tattoos.stream")
local Journal = require("games.linden.tattoos.journal")
local Inbox = require("games.linden.social.inbox")
local code = "W91f001A1R4Io3"
local sum = Layer.check(1,code)
local hex = ("%08x"):format(sum)
assert(Layer.valid(code,1) and not Layer.valid(code,2))
for _, invalid in ipairs({"", code.."x", "W01f001A1R4Io3", "W900001A1R4Io3", "W91f__1A1R4Io3",
    "W91f001___4Io3", "W91f001A1R____", "W91f003A1R4Io3", "W91f001A1R4I!3"}) do
    assert(not Layer.valid(invalid))
end
local inbox = Inbox.new()
local head = "inks 1 4 1 " .. hex .. " "
local page = "inkp 1 4 0 " .. hex .. " " .. code
inbox:receive(head)
for _, bad in ipairs({"inkx 1 3", page:sub(1,-2), page .. code, page:gsub(" 0 "," 1 "),
    page:gsub(" 4 "," 2 "), page:gsub(hex,"ffffffff"), page .. string.rep(code,30)}) do
    inbox:receive(bad)
    assert(not inbox.ink[1] and inbox.streams[1].loaded == 0)
end
inbox:receive(page)
local current = assert(inbox.ink[1])
inbox:receive(head)
inbox:receive("inks 1 3 0 00000001 ")
inbox:receive("inks 1 5 0 ffffffff ")
inbox:receive("inks 1 5 01 00000001 ")
inbox:receive("inks 1 5 0 00000001 !")
inbox:receive(page)
assert(current == inbox.ink[1] and current.count == 1)
inbox:receive("inkx 1 4")
assert(not inbox.ink[1] and not inbox.streams[1])

-- The temporary LAN store in the economy release has no filesystem path.
local profiles = {store={}, save=function() return true end}
local visitor = {name="Test"}
assert(Journal.load(visitor, profiles.store))
assert(Journal.commit(profiles, visitor, code))
local other = {name=visitor.name, ink=visitor.ink}
assert(Journal.load(other, profiles.store) and other.book.pages[1] == code)
assert(Journal.commit(profiles, other, nil) and not Journal.load(visitor, profiles.store))

-- Pure delivery model. No host, sockets, graphics or player profiles.
local sent, bytes = 0, 0
local exchange = {painted={}, send=function(_, packet)
    assert(#packet+4 <= 420)
    sent, bytes = sent+1, bytes+#packet+4
end}
for id = 1,128 do
    exchange.painted[id] = {id=id, x=0, z=0, state={floor=0}, readers={}, ink=code,
        book={token=id, count=1, sum=sum, base="", pages={code}, checks={sum}}}
end
local function step()
    for _, viewer in pairs(exchange.painted) do
        local before = sent
        Stream.update(exchange,viewer)
        assert(sent-before <= 8)
    end
end
for _ = 1,32 do step() end
assert(sent == 128*128*2)
local initial, traffic = sent, bytes
for _ = 1,100 do step() end
assert(sent == initial)
local changed = exchange.painted[86].book
changed.count, changed.pages[1], changed.sum = 2, code..code, Layer.check(sum,code)
changed.checks[1] = changed.sum
step()
assert(sent-initial == 2*128)
for _, viewer in pairs(exchange.painted) do
    assert(viewer.readers[86].offset == 2)
end
print(("128 offline slots: %d bytes initial, 0 idle, %d for one append"):format(traffic,bytes-traffic))
