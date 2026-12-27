local silence = string.rep("\0", opus.samples * 2)
print("Testing Opus", opus.samples)
local encoded = opus.Encoder.new():encode(silence)
assert(opus.valid(encoded))
assert(#opus.Decoder.new():decode(encoded) == #silence)
assert(not opus.valid(""))
print("Testing loopback")
local listener = net.listen("127.0.0.1", 0, 2)
print("Local UDP port", listener:port())
assert(listener:port() > 0)
local client = net.connect("127.0.0.1", listener:port())
local untilTime = clock.now() + 2
repeat
    if client:poll(0) == "connect" then
        assert(client:send(1, 2, false, encoded))
        client:flush()
    end
    local event, id, channel, data = listener:poll(1)
    if event == "data" then
        assert(channel == 2 and id == 1 and data == encoded)
        client:disconnect(1)
        print("Opus and ENet OK")
        return
    end
until clock.now() > untilTime
error("Loopback timeout")
