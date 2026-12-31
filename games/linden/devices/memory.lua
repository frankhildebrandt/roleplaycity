-- What a phone keeps on this computer: its look, the ringtone, the alarm clock and the notes. Test clients keep it in
-- memory only.
local Memory = {notes = 20}
Memory.__index = Memory

local defaults = {wall = "evening", ring = "klassik", dark = "0", alarm = "420", armed = "0"}

function Memory.new(config)
    local name = (config and config.name or ""):gsub(".", function(c) return ("%02x"):format(c:byte()) end)
    local self = setmetatable({key = "linden-phone-v1-" .. name, persist = config ~= nil and not config.hidden,
                               values = {}, slots = {}}, Memory)
    local stored = self:load(self.key) or ""
    for field, value in pairs(defaults) do self.values[field] = stored:match(field .. "=([%w]+)") or value end
    return self
end

function Memory:load(key)
    return self.persist and storage.read(key) or nil
end

function Memory:store(key, value)
    return not self.persist or storage.write(key, value)
end

function Memory:get(field)
    return self.values[field]
end

-- Returns false if the disk refused the change. It still applies until the game ends.
function Memory:set(field, value)
    self.values[field] = tostring(value)
    local parts = {}
    for name, stored in pairs(self.values) do parts[#parts + 1] = name .. "=" .. stored end
    table.sort(parts)
    return self:store(self.key, table.concat(parts, ";"))
end

function Memory:note(slot)
    if not self.slots[slot] then self.slots[slot] = self:load(self.key .. "-note-" .. slot) or "" end
    return self.slots[slot]
end

function Memory:write(slot, text)
    if self:note(slot) == text then return true end
    self.slots[slot] = text
    return self:store(self.key .. "-note-" .. slot, text)
end

return Memory
