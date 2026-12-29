-- Exercise binary data, fragmentation and owner-only acknowledgements over
-- real loopback ENet. Replace the final socket so this test cannot publish.
return function(server, client, await)
    local data = "\255\216" .. ("abc \n\0\255"):rep(4100) .. "\255\217"
    local original, delivered = server.photos.pipe, 0
    server.photos.pipe = {
        begin = function(_, bytes)
            assert(data == bytes)
            delivered = delivered + 1
            return true
        end,
        poll = function() return "sent" end,
        reset = function() end,
    }
    await(client, function() return client.inbox.admin end)
    assert(client.photos:start(client, data, clock.now()))
    await(client, function() return not client.photos.key end)
    assert(client.photos.status == "sent" and delivered == 1)
    assert(not server.photos.job and not client.photos.data)
    server.photos.pipe = original
end
