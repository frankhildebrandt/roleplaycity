local Choreo = require("games.linden.dancing.choreo")

-- The choreographies somebody made, one file per player name on this computer. Test clients keep them in memory only.
local Store = {most = 7}
Store.__index = Store

function Store.open(config)
    local name = (config and config.name or ""):gsub(".", function(c) return ("%02x"):format(c:byte()) end)
    if Store.current and Store.current.key == "linden-dances-v1-" .. name then return Store.current end
    local self = setmetatable({key = "linden-dances-v1-" .. name, persist = config ~= nil and not config.hidden}, Store)
    for code in ((self.persist and storage.read(self.key)) or ""):gmatch("[^;]+") do
        local steps = Choreo.read(code)
        if steps and #self < Store.most then self[#self + 1] = code end
    end
    Store.current = self
    return self
end

local function save(self)
    return not self.persist or storage.write(self.key, table.concat(self, ";"))
end

function Store:find(code)
    for slot, own in ipairs(self) do
        if own == code then return slot end
    end
end

-- Keep a choreography in its slot or in the next free one. Returns false if the disk refused it. It still works until
-- the game ends.
function Store:put(slot, steps)
    slot = slot and slot <= #self and slot or #self + 1
    self[slot] = Choreo.write(steps)
    return save(self)
end

function Store:remove(slot)
    table.remove(self, slot)
    return save(self)
end

-- All of them as a page of a menu.
function Store:entries()
    local page = {label = "Eigene"}
    for i, code in ipairs(self) do page[i] = {label = "Eigene " .. i, code = code, action = "dance:perform:" .. code} end
    return page
end

function Store:full()
    return #self >= Store.most
end

-- The name of any choreography on the screen.
function Store:label(code)
    local slot = self:find(code)
    if slot then return "Eigene " .. slot end
    for _, sample in ipairs(Choreo.samples) do
        if sample.code == code then return sample.label end
    end
    return "Choreografie"
end

-- For menus and tests that run before a client has opened the file of its player.
Store.current = setmetatable({key = "", persist = false}, Store)

return Store
