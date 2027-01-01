-- The registers and the evidence room as pages of the files. Only the police asks for them.
local Bags = require("games.linden.economy.bags")
local Desk = require("games.linden.records.desk")
local Economy = require("games.linden.economy.service")
local Exhibits = require("games.linden.police.exhibits")
local Firearms = require("games.linden.police.firearms")
local Impound = require("games.linden.police.impound")
local Kinds = require("games.linden.records.kinds")
local Licences = require("games.linden.police.licences")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local Restraint = require("games.linden.police.restraint")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local nearby = require("games.linden.social.nearby")
local Archive = {}
local most = 60

-- Answer a search with the first rows whose words contain all of the query.
local function search(self, player, verb, query, list, words, row)
    if not Wire.optional(query, Kinds.title) then return "invalid" end
    local folded, total, rows = Wire.fold(query), 0, {}
    for _, entry in ipairs(list) do
        local index, fits = Wire.fold(words(entry)), true
        for word in folded:gmatch("%S+") do fits = fits and index:find(word, 1, true) ~= nil end
        if fits then
            total = total + 1
            if #rows < most then rows[#rows + 1] = row(entry) end
        end
    end
    Desk.rows(self, player, verb, Wire.row(total, query), rows)
end

local function reversed(list)
    local copy = {}
    for i = #list, 1, -1 do copy[#copy + 1] = list[i] end
    return copy
end

function Archive.exhibits(self, player, query)
    return search(self, player, "exhibits", query, reversed(self.police.exhibits.list), function(entry)
        return table.concat({Exhibits.title(entry), entry.serial, entry.origin, entry.label, entry.officer,
            entry.person and self.directory:called(entry.person) or "", "#" .. entry.id .. "#"}, " ")
    end, function(entry)
        return Wire.row(entry.id, entry.kind, Desk.age(entry.at), entry.person or "", entry.serial, Exhibits.title(entry),
            entry.person and self.directory:called(entry.person) or "", entry.origin, entry.officer, entry.label)
    end)
end

function Archive.label(self, player, data)
    local id, text = data:match("^(%d+) ?(.*)$")
    local entry = self.police.exhibits.byID[tonumber(id)]
    if not entry then return "gone" end
    if not Desk.may(player, "arrest") then return "rights" end
    if not Wire.optional(text, Exhibits.label) then return "invalid" end
    self.police.exhibits:name(entry, Text.trim(text) or "")
    Desk.note(self, player, "beschriftet", "Asservat " .. id .. " · " .. Exhibits.title(entry))
    self.police:refresh()
end

-- Put an exhibit back into the first bag with room for all of it.
local function refill(draft, entry)
    if entry.kind == "cash" then
        draft.cash = draft.cash + entry.amount
        return Money.valid(draft.cash)
    end
    for _, kind in ipairs({"pocket", "pack"}) do
        if draft[kind] and Bags.room(draft[kind], kind, entry.good) >= entry.amount then
            local target = Bags.copy(draft[kind])
            target[entry.good] = (target[entry.good] or 0) + entry.amount
            local row = Bags.fit(draft, kind, target)
            if row then
                draft[kind] = target
                Bags.arrange(draft, kind, row)
                return true
            end
        end
    end
    return false
end

-- An owner gets their things back in person.
function Archive.giveback(self, player, id)
    local entry = self.police.exhibits.byID[tonumber(id)]
    if not entry then return "gone" end
    if entry.kind ~= "item" and entry.kind ~= "cash" then return "invalid" end
    if not Desk.may(player, "arrest") then return "rights" end
    local owner
    for _, other in pairs(self.sim.players) do if other.number and other.number == entry.person then owner = other end end
    if not owner or owner.economy.rest > 0 or owner == player or not nearby(self.sim.world, player, owner) then return "owner" end
    local draft = Record.decode(Record.encode(owner.economy))
    if not refill(draft, entry) then return "full" end
    if not Economy.commit(self.sim, owner, draft) then return "error" end
    self.police.exhibits:remove(entry)
    local weapon = self.police.firearms.bySerial[entry.serial]
    if weapon then self.police.firearms:set(weapon, Firearms.held) end
    self.police.firearms:follow(owner)
    self.send(owner.id, "econ state ready - " .. Record.encode(owner.economy))
    self.police:tell(owner, "giveback")
    Desk.note(self, player, "zurückgegeben", Exhibits.title(entry) .. " · " .. self.directory:called(entry.person))
    self.police:refresh()
end

function Archive.destroy(self, player, id)
    local entry = self.police.exhibits.byID[tonumber(id)]
    if not entry then return "gone" end
    if not Desk.may(player, "delete") then return "rights" end
    self.police.exhibits:remove(entry)
    local weapon = entry.kind == "item" and self.police.firearms.bySerial[entry.serial]
    if weapon then self.police.firearms:set(weapon, Firearms.destroyed) end
    Desk.note(self, player, "vernichtet", "Asservat " .. id .. " · " .. Exhibits.title(entry))
    self.police:refresh()
end

-- Who uses a car: whoever rents it, the job it belongs to, or whoever has its key.
local function keeper(self, car)
    local person = car.keeper or car.holder
    local job = car.job and self.sim.world.jobs.list[car.job]
    if job then return "", job.name, "job" end
    if not person then return "", "", "" end
    return person.number or "", person.characterName or person.name, car.keeper and "rent" or "key"
end

function Archive.cars(self, player, query)
    local list, wanted = {}, {}
    for _, car in pairs(self.sim.world.vehicles.list) do list[#list + 1] = car end
    table.sort(list, function(a, b)
        if (a.impound ~= nil) ~= (b.impound ~= nil) then return a.impound ~= nil end
        return a.id < b.id
    end)
    for _, record in ipairs(self.store.list) do
        if record.kind == "warrant" and record.state == 1 and record.plate ~= "" and Desk.readable(player, record) then
            wanted[record.plate] = true
        end
    end
    return search(self, player, "cars", query, list, function(car)
        local _, name = keeper(self, car)
        return Impound.plate(car) .. " " .. car.spec.name .. " " .. name .. " " .. (car.impound and car.impound.yard or "")
    end, function(car)
        local number, name, role = keeper(self, car)
        return Wire.row(Impound.plate(car), wanted[Impound.plate(car)] and 1 or 0, number, role,
            car.impound and car.impound.yard or "", car.spec.name, name)
    end)
end

function Archive.arms(self, player, query)
    return search(self, player, "arms", query, reversed(self.police.firearms.list), function(entry)
        return table.concat({entry.serial, Firearms.name(entry), self.directory:called(entry.owner), entry.owner}, " ")
    end, function(entry)
        return Wire.row(entry.serial, entry.owner, entry.state, Desk.age(entry.at),
            self.police.licences:valid(entry.owner, "arms") and 1 or 0, Firearms.name(entry), self.directory:called(entry.owner))
    end)
end

function Archive.licence(self, player, data)
    local number, key, on = data:match("^(%d+) (%l+) ([01])$")
    if not number or not Licences[key] or not Licences[key].name then return "invalid" end
    if not self.directory.numbers[number] then return "gone" end
    if not Desk.may(player, "licence") then return "rights" end
    if number == player.number then return "self" end
    if self.police.licences:valid(number, key) == (on == "1") then return end
    self.police.licences:set(number, key, on == "1", Desk.called(player))
    Desk.note(self, player, on == "1" and "erteilt" or "entzogen", Licences[key].name .. " · " .. self.directory:called(number))
    for _, other in pairs(self.sim.players) do
        if other.number == number then self.police:tell(other, key .. on) end
    end
    self.police:refresh()
end

-- Another radius for an ankle monitor, without the person having to come along.
function Archive.radius(self, player, data)
    local number, radius = data:match("^(%d+) (%d+)$")
    radius = tonumber(radius)
    if not radius or not Restraint.step(radius) then return "invalid" end
    local zone = self.police.bonds:zone(number)
    if not zone then return "gone" end
    if not Desk.may(player, "arrest") then return "rights" end
    if number == player.number then return "self" end
    if zone.radius == radius then return end
    self.police.bonds:widen(number, radius, Desk.called(player))
    Desk.note(self, player, "Fußfessel eingestellt", ("%s · %d m um %s"):format(self.directory:called(number), radius, zone.place))
    for _, other in pairs(self.sim.players) do
        if other.number == number then self.police:tell(other, "tag " .. radius) end
    end
    self.police:refresh()
end

return Archive
