local Life = {}
local apps = {
    business = "Unternehmen",
    housing = "Wohnen",
    partners = "Zu zweit",
    photos = "Inselgram",
}

-- Only installed app names can select a module. Clients never supply a module path.
function Life.install(exchange)
    if exchange.sim.game.id ~= "linden" then return end
    for name in pairs(apps) do
        exchange[name] = require("games.linden." .. name .. ".service").new(exchange)
    end
end

function Life.event(exchange, event, value)
    for name in pairs(apps) do
        local service = exchange[name]
        if service and service[event] then service[event](service, value) end
    end
end

-- Keep image chunks binary-safe and let each service enforce its own request budget.
function Life.request(exchange, player, data)
    local name, start = data:match("^([a-z]+) ()")
    if not apps[name] then return false end
    local service = exchange[name]
    if service then service:receive(player, data:sub(start)) end
    return true
end

function Life.inbox(fields)
    for name in pairs(apps) do
        fields[name] = require("games.linden." .. name .. ".inbox").new()
    end
    return fields
end

function Life.deliver(inbox, data)
    local name, start = data:match("^([a-z]+) ()")
    if not apps[name] then return false end
    local note = inbox[name]:receive(data:sub(start))
    if note then
        inbox:notify(apps[name], note, name)
        if name == "business" and inbox.business.status == "delivered" then
            inbox.credit = {kind = "business"}
        end
    end
    return true
end

return Life
