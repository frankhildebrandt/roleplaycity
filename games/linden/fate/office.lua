-- The permadeath flag in the hands of the project leadership. Every request needs the role, and every change a reason.
local Alias = require("games.linden.cast.alias")
local Permissions = require("engine.permissions")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Office = {reason = 160, rows = 40}

local function state(entry)
    return entry and ({flagged = 1, died = 2})[entry.deed] or 0
end

-- The account behind a figure. An account may have several.
local function account(self, phone) return self.exchange.cast:owner(phone.figure:match("^[^:]+")) end

-- One row per figure: the phone number, the account, the state, whether it is here, and the last entry about it.
local function row(self, phone)
    local last = self.register.last[phone.figure]
    return Wire.row(phone.number, account(self, phone), state(last), self.exchange.online[phone.number] and 1 or 0,
        last and ("%.0f"):format(last.at) or 0, last and last.author or "", last and last.reason or "", phone.name)
end

local requests = {}

-- Flagged figures come first, then the others by name. The guest role of a game master cannot die.
function requests.find(self, player, query)
    if not Wire.optional(query, 32) then return "invalid" end
    local words, found = Wire.fold(query), {}
    for figure, phone in pairs(self.exchange.directory.figures) do
        local known = Wire.fold(table.concat({phone.name, figure, account(self, phone), phone.number}, "\n"))
        if not Alias.isRole(figure) and known:find(words, 1, true) then found[#found + 1] = phone end
    end
    local flagged = {}
    for _, phone in ipairs(found) do flagged[phone] = self.register:flag(phone.figure) ~= nil end
    table.sort(found, function(a, b)
        if flagged[a] ~= flagged[b] then return flagged[a] end
        return a.name == b.name and a.number < b.number or a.name < b.name
    end)
    local rows = {}
    for i = 1, math.min(#found, Office.rows) do rows[i] = row(self, found[i]) end
    self.send(player.id, "fate list\n" .. table.concat({Wire.row(#found, query), unpack(Wire.fit(rows))}, "\n"))
end

-- The latest entries, or those before a number.
function requests.log(self, player, before)
    if not before:match("^%d+$") then return "invalid" end
    local register, rows = self.register, {}
    local entries, more = register:page(before == "0" and math.huge or tonumber(before))
    for i, entry in ipairs(entries) do rows[i] = register:row(entry) end
    self.send(player.id, "fate log\n" .. table.concat({Wire.row(more and 1 or 0, before), unpack(Wire.fit(rows))}, "\n"))
end

-- Write a change down and bring a player who is here in line with it.
local function decide(self, player, data, deed)
    local number, reason = data:match("^(%d+) (.+)$")
    local phone = self.exchange.directory.numbers[number]
    if not phone or Alias.isRole(phone.figure) then return "gone" end
    if not Text.valid(reason, Office.reason) then return "reason" end
    if self.database and self.database.failed then return "error" end
    if self.register:death(phone.figure) then return "dead" end
    if (self.register:flag(phone.figure) ~= nil) == (deed == "flagged") then return "changed" end
    self.register:note({figure = phone.figure, person = phone.name, deed = deed, cause = "", reason = Text.trim(reason),
                        author = player.characterName or player.name, account = player.account})
    local person = self.exchange.online[number]
    if person then
        if deed == "lifted" then self:spare(person) end
        self:tell(person)
    end
    self.send(player.id, "fate done " .. deed)
end

function requests.flag(self, player, data) return decide(self, player, data, "flagged") end
function requests.lift(self, player, data) return decide(self, player, data, "lifted") end

local function afford(self, player)
    local tick = self.sim.tick
    local credits = math.min(5, (player.fateCredits or 5) + (tick - (player.fateTick or tick)) / 20)
    player.fateTick, player.fateCredits = tick, credits >= 1 and credits - 1 or credits
    return credits >= 1
end

function Office.receive(self, player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    local handler = requests[verb]
    if not handler then return end
    local reason = "rights"
    if Permissions.allows(player, "permadeath") then
        reason = "wait"
        if afford(self, player) then reason = handler(self, player, detail) end
    end
    if reason then self.send(player.id, "fate refused " .. reason) end
end

return Office
