local Record = require("games.linden.economy.record")

-- Give everybody their draft and write all of them at once. Unless that succeeds, everybody keeps the old state, also
-- after a Lua error. Otherwise a later checkpoint would save only one side of a deal.
return function(drafts, write)
    local before = {}
    for player, draft in pairs(drafts) do
        before[player], draft.revision = player.economy, Record.next(draft)
    end
    local ok, saved = pcall(function()
        for player, draft in pairs(drafts) do player.economy = draft end
        return write()
    end)
    if ok and saved then return true end
    for player, economy in pairs(before) do player.economy = economy end
    if not ok then error(saved, 0) end
    return false
end
