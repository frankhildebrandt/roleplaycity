-- The log of the permadeath flags and of all deaths. Its last entry about a figure is what counts: "flagged", "lifted" or
-- "died". Nothing is ever removed from it.
local Chronicle = require("games.linden.records.chronicle")
local Register = Chronicle.extend({
    table = "fates", most = math.huge, size = 20, numbers = {},
    columns = {"figure", "person", "deed", "cause", "reason", "author", "account"},
})

function Register.open(database)
    local self = Chronicle.new(Register, database)
    self.last = {}
    for _, entry in ipairs(self.list) do self.last[entry.figure] = entry end
    return self
end

function Register:note(entry)
    self:add(entry)
    self.last[entry.figure] = entry
end

-- The entry with the reason if the figure stands under the flag.
function Register:flag(figure)
    local last = self.last[figure]
    return last and last.deed == "flagged" and last or nil
end

function Register:death(figure)
    local last = self.last[figure]
    return last and last.deed == "died" and last or nil
end

return Register
