local identity = require("games.linden.life.identity")
local Rules = require("games.linden.business.rules")

local function account(lines, book, orders, player)
    local firm, job = book:find(identity(player))
    if job then
        lines[#lines+1] = ("job %s %d %s"):format(job.role, job.wage, firm.name)
    elseif firm then
        local held = orders:reserved(player)
        lines[#lines+1] = ("firm %d %d %s"):format(firm.bank, held.bank, firm.name)
        for _, id in ipairs(Rules.goods) do
            lines[#lines+1] = ("stock %s %d %d %d %d"):format(id, firm.stock[id] or 0,
                held.buy[id] or 0, held.sell[id] or 0, Rules.carried(player.economy, id))
        end
        for key, employee in pairs(firm.staff) do
            lines[#lines+1] = ("staff %d %s %d %d %s"):format(employee.slot, employee.role,
                employee.wage, orders.online[key] and 1 or 0, employee.name)
        end
    end
end

-- A worker sees assigned orders and their own rate, never the books or a colleague's wage.
return function(book, orders, player, ticket, status, event)
    local lines = {("%s %s %s %d"):format(event, ticket, status, player.economy.bank)}
    account(lines, book, orders, player)
    for _, offer in pairs(orders.list) do
        local side = orders.side(offer, player)
        if side then
            local person = side == "peer" and offer.owner or offer.peer
            local worker = offer.worker or offer.owner
            lines[#lines+1] = ("order %s %s %s %d %d %d %d %s\t%s\t%s\t%s"):format(offer.id,
                side, offer.kind, offer.accepted and 1 or 0, worker == player and 1 or 0, offer.count or 1, offer.amount,
                offer.good or offer.role or offer.title, offer.firm, person.characterName, worker.characterName)
        end
    end
    return table.concat(lines, "\n")
end
