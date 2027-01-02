local Flows = require("games.linden.treasury.flows")
local Record = require("games.linden.economy.record")

-- What the drafts say about money that came into being or disappeared.
local function sources(drafts)
    local notes = {}
    for _, draft in pairs(drafts) do
        for source, cents in pairs(draft.flows or {}) do notes[source] = (notes[source] or 0) + cents end
        draft.flows = nil
    end
    return notes
end

-- Give everybody their draft and write all of them at once. Unless that succeeds, everybody keeps the old state, also
-- after a Lua error. Otherwise a later checkpoint would save only one side of a deal.
return function(drafts, write)
    local before, notes = {}, sources(drafts)
    for player, draft in pairs(drafts) do
        before[player], draft.revision = player.economy, Record.next(draft)
    end
    local ok, saved = pcall(function()
        for player, draft in pairs(drafts) do player.economy = draft end
        return Flows.during(notes, write)
    end)
    if ok and saved then return true end
    for player, economy in pairs(before) do player.economy = economy end
    if not ok then error(saved, 0) end
    return false
end
