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
local page = "inkp 1 4 0 1 " .. hex .. "  " .. code
for _, bad in ipairs({"inkx 1 3", page:sub(1,-2), page .. code, page:gsub(" 0 "," 1 "),
    page:gsub(" 4 "," 0 "), page:gsub(hex,"ffffffff"), page .. string.rep(code,72)}) do
    inbox:receive(bad)
    assert(not inbox.ink[1] and not inbox.streams[1])
end
inbox:receive(page)
local current = require("tests.ink_ready")(inbox, 1)
inbox:receive("inkp 1 3 0 0 00000001  ")
inbox:receive("inkp 1 5 0 0 ffffffff  ")
inbox:receive("inkp 1 5 0 01 00000001  ")
inbox:receive("inkp 1 5 0 0 00000001 ! ")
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
    assert(#packet+4 <= 1152)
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
        assert(sent-before <= 4)
    end
end
for _ = 1,32 do step() end
assert(sent == 128*128)
local initial, traffic = sent, bytes
for _ = 1,100 do step() end
assert(sent == initial)
local changed = exchange.painted[86].book
changed.count, changed.pages[1], changed.sum = 2, code..code, Layer.check(sum,code)
changed.checks[1] = changed.sum
step()
assert(sent-initial == 128)
for _, viewer in pairs(exchange.painted) do
    assert(viewer.readers[86].offset == 2)
end
print(("128 offline slots: %d bytes initial, 0 idle, %d for one append"):format(traffic,bytes-traffic))

-- Several simultaneous full books share one allowance. Append across a page boundary in flight.
local receiver, peers = Inbox.new(), {}
local viewer = {id=128, x=0, z=0, state={floor=0}, readers={}}
local large = {painted=peers}
local sentNow, bytesNow, peak = 0, 0, 0
function large.send(id, packet)
    assert(id == 128 and #packet + 4 <= 1152)
    sentNow, bytesNow = sentNow + 1, bytesNow + #packet + 4
    peak = math.max(peak, #packet + 4)
    receiver:receive(packet)
end
for id = 1, 7 do
    local p = {id=id, x=0, z=id, state={floor=0}}
    assert(Journal.load(p))
    p.book.token, peers[id] = 100+id, p
    for _ = 1, 91+id do assert(Journal.commit(nil, p, code)) end
end
for tick = 1, 20 do
    sentNow, bytesNow = 0, 0
    Stream.update(large, viewer)
    assert(sentNow <= 4 and bytesNow <= 2304)
    if tick == 1 then
        for _, p in pairs(peers) do
            for _ = 1, 9 do assert(Journal.commit(nil, p, code)) end
        end
    end
    for id, cursor in pairs(viewer.readers) do
        assert(receiver.streams[id].loaded == cursor.offset)
        if cursor.offset < peers[id].book.count then assert(not receiver.ink[id]) end
    end
end
for id, p in pairs(peers) do
    local result = require("tests.ink_ready")(receiver, id)
    assert(result.count == p.book.count and receiver.streams[id].check == p.book.sum)
    if InkCanvas then assert(result.canvas) end
end
assert(peak > 1000)
peers[3].x = 25
Stream.update(large, viewer)
assert(not receiver.ink[3] and not receiver.streams[3])
peers[3].x = 1
Stream.update(large, viewer)
assert(receiver.streams[3])
peers[3].state.floor = 1
Stream.update(large, viewer)
assert(not receiver.ink[3] and not receiver.streams[3])
if receiver.loading then assert(not receiver.loading[3]) end
