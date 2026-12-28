-- The network model advances in simulated ticks. The real compositor finishes on a worker.
return function(inbox, id)
    local deadline = clock.now() + 45
    while not inbox.ink[id] do
        assert(inbox.loading and inbox.loading[id] and clock.now() < deadline, "ink was not published")
        inbox:flush()
        if not inbox.ink[id] then clock.sleep(1) end
    end
    return inbox.ink[id]
end
