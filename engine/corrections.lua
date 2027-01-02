-- Report values that had to be corrected before they were sent. Each owner is heard once per field, so a fault that
-- stays cannot flood the log. The text names neither a person nor the value.
local Corrections = {}
local told = setmetatable({}, {__mode = "k"})

function Corrections.write(text)
    io.stderr:write(text .. "\n")
end

local function reason(value)
    if value ~= value then return "not a number" end
    if value == math.huge or value == -math.huge then return "infinite" end
    return "out of range"
end

function Corrections.tell(owner, label, field, value)
    local fields = told[owner] or {}
    told[owner] = fields
    if fields[field] then return end
    fields[field] = true
    Corrections.write(("Corrected %s of %s: %s"):format(field, label, reason(value)))
end

return Corrections
