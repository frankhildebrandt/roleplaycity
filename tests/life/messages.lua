-- Deliver to the same character after both the server and the network slots have changed.
return function(r, a, b, passerby)
    local first, second = a.inbox.number, b.inbox.number
    a:action("app group Hafenpost")
    r:wait("work chat", function() return a.inbox.rooms[1] end)
    local room = a.inbox.rooms[1].number
    a:action("app invite " .. room .. " " .. second)
    r:wait("invite", function() return b.inbox.groups[room] end)
    b:action("app accept " .. room)
    r:wait("members", function() return b.inbox.groups[room].members end)
    assert(not passerby.inbox.groups[room] and not next(passerby.inbox.contacts))
    r:drop(b)
    r:wait("offline", function() return not a.inbox.contacts[second].slot end)
    a:action("app text " .. second .. " Der Schlüssel ist für dich")
    a:action("app text " .. room .. " Morgen zur ersten Schicht")
    r:wait("offline messages", function()
        return a.inbox.contacts[second].history[1] and a.inbox.groups[room].history[1]
    end)
    return function(a, b)
        assert(a.inbox.number == first and b.inbox.number == second)
        r:wait("return", function() return b.inbox.contacts[first] and b.inbox.contacts[first].slot == a.id end)
        assert(b.inbox.ownerName == "Jan Herbst" and b.inbox.contacts[first].history[1].text == "Der Schlüssel ist für dich")
        assert(b.inbox.groups[room].history[1].author == "Nora Strand")
        assert(b.inbox.groups[room].history[1].text == "Morgen zur ersten Schicht")
    end
end
