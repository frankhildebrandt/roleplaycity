local Wire = {}

-- Isolate the feature before central registration. Only these test instances receive the extra channel.
function Wire.server(exchange)
    local join, leave, receive, update = exchange.join, exchange.leave, exchange.receive, exchange.update
    exchange.housing = require("games.linden.housing.service").new(exchange)
    function exchange:join(player)
        join(self, player)
        self.housing:join(player)
    end
    function exchange:leave(player)
        self.housing:leave(player)
        leave(self, player)
    end
    function exchange:receive(player, data)
        if data:sub(1, 8) == "housing " then return self.housing:receive(player, data:sub(9)) end
        return receive(self, player, data)
    end
    function exchange:update()
        update(self)
        self.housing:update(self.sim.tick)
    end
end

function Wire.client(inbox)
    local receive = inbox.receive
    inbox.housing = require("games.linden.housing.inbox").new()
    function inbox:receive(data, env)
        if data:sub(1, 8) == "housing " then return self.housing:receive(data:sub(9)) end
        return receive(self, data, env)
    end
end

return Wire
