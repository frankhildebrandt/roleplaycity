-- Who called whom from public telephones, as one section of the economy page.
local Style = require("games.linden.treasury.ui.style")
local Ledger = {title = "Telefonzellen", page = "phones"}

function Ledger.rows(_, calls)
    local list = {}
    for i, item in ipairs(calls.items) do
        local talk = item.seconds >= 0 and ("%d:%02d min"):format(math.floor(item.seconds / 60), item.seconds % 60)
        list[i] = {item = item, title = ("%s (%s) an %s"):format(item.name, item.account, item.reached),
                   detail = ("%s · %s"):format(Style.time(item.at), item.place), value = talk or "Kein Gespräch",
                   tone = talk and Style.mint or Style.soft, note = item.number .. " wählte " .. item.dialled}
    end
    return list
end

-- There is nothing to do with an entry, but the page needs to know that one can be picked.
function Ledger.action() end

return Ledger
