-- Creating articles in the game. Everybody learns what an article is called, weighs and looks like. All else is for the
-- project leadership: admin/service.lua checks the live role before any request gets here.
local Fields = require("games.linden.creations.fields")
local Numbers = require("games.linden.creations.numbers")
local Register = require("games.linden.creations.register")
local Wire = require("games.linden.records.wire")
local Text = require("games.linden.social.text")
-- "page" is the most articles in one answer.
local Creations = {page = 20}
Creations.__index = Creations

function Creations.new(sim, send, database)
    return setmetatable({sim = sim, send = send, register = Register.new(database)}, Creations)
end

-- All articles, before the client hears about any bag.
function Creations:join(player)
    local rows, first = {}, 1
    for i, item in ipairs(self.register.list) do rows[i] = Fields.describe(item) end
    while first <= #rows do
        local page = Wire.fit({unpack(rows, first, math.min(#rows, first + 199))})
        self.send(player.id, "goods\n" .. table.concat(page, "\n"))
        first = first + #page
    end
end

local function tell(self, item)
    local message = "goods\n" .. Fields.describe(item)
    for id in pairs(self.sim.players) do self.send(id, message) end
end

local function by(player)
    return {author = player.characterName or player.name, account = player.account}
end

-- Send as many rows as fit. The head repeats the number of the question and tells whether more rows follow.
local function answer(self, player, kind, request, rows, more)
    local fitting = Wire.fit(rows)
    self.send(player.id, ("creations %s %s %d\n%s"):format(kind, request, (more or #fitting < #rows) and 1 or 0,
        table.concat(fitting, "\n")))
end

local function row(item)
    return Wire.row(item.index, item.revision, item.issued, item.retired and 1 or 0, ("%.0f"):format(item.at), item.author,
        item.account, Fields.write(item))
end

local requests = {}

-- The latest articles whose name or code contains the words, below a number. Zero starts with the latest of all.
function requests.list(self, player, data)
    local request, before, words = data:match("^(%d+) (%d+) ?(.*)$")
    if not request or #request > 9 or #before > 9 or not Wire.optional(words, Fields.name) then return "invalid" end
    before, words = before == "0" and math.huge or tonumber(before), Wire.fold(Text.trim(words))
    local rows, list = {}, self.register.list
    for i = #list, 1, -1 do
        local item = list[i]
        if item.index < before and (Wire.fold(item.name) .. "\n" .. Numbers.id(item.index)):find(words, 1, true) then
            if #rows == Creations.page then return answer(self, player, "list", request, rows, true) end
            rows[#rows + 1] = row(item)
        end
    end
    answer(self, player, "list", request, rows, false)
end

-- One article by its number.
function requests.show(self, player, data)
    local request, index = data:match("^(%d+) (%d+)$")
    local item = index and self.register.byIndex[tonumber(index)]
    if not item or #request > 9 then return "invalid" end
    answer(self, player, "show", request, {row(item)}, false)
end

-- The latest entries of the log, of one article or with zero of all.
function requests.log(self, player, data)
    local request, before, index = data:match("^(%d+) (%d+) (%d+)$")
    if not request or #request > 9 or #before > 9 or #index > 9 then return "invalid" end
    before, index = before == "0" and math.huge or tonumber(before), tonumber(index)
    local log, rows = self.register.log, {}
    local entries, more = log:page(before, index > 0 and function(entry) return entry.good == index end or nil)
    for i, entry in ipairs(entries) do rows[i] = log:row(entry) end
    answer(self, player, "log", request, rows, more)
end

function requests.new(self, player, data)
    local fields = Fields.read(data)
    if not fields then return "invalid" end
    local item = self.register:create(fields, by(player))
    if not item then return "exhausted" end
    tell(self, item)
    return "created"
end

-- A change names the revision it is based on, so that two people cannot overwrite each other unseen.
local function chosen(self, data)
    local index, revision, rest = data:match("^(%d+) (%d+) ?(.*)$")
    local item = index and self.register.byIndex[tonumber(index)]
    if not item then return nil, "invalid" end
    if revision ~= tostring(item.revision) then return nil, "changed" end
    return item, rest
end

function requests.edit(self, player, data)
    local item, rest = chosen(self, data)
    if not item then return rest end
    local fields = Fields.read(rest)
    if not fields then return "invalid" end
    if self.register:final(item, fields) then return "fixed" end
    if self.register:change(item, fields, by(player)) then tell(self, item) end
    return "edited"
end

local function retire(self, player, data, retired)
    local item, rest = chosen(self, data)
    if not item then return rest end
    if rest ~= "" then return "invalid" end
    if item.retired ~= retired then
        self.register:retire(item, retired, by(player))
        tell(self, item)
    end
    return retired and "withdrawn" or "restored"
end

function requests.retire(self, player, data) return retire(self, player, data, true) end
function requests.restore(self, player, data) return retire(self, player, data, false) end

local reading = {list = true, show = true, log = true}

-- Returns the answer for the menu. Lists go out on their own and need none.
function Creations:receive(player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    if not requests[verb] then return "invalid" end
    if not reading[verb] and not self.register:ready() then return "offline" end
    return requests[verb](self, player, detail)
end

-- Why nobody can take a piece of this article right now, or nothing. Any article of the fixed list passes.
function Creations:refuse(id)
    local index = Numbers.index(id)
    if not index then return end
    local item = self.register.byIndex[index]
    if not item then return "invalid" end
    if item.retired then return "retired" end
    if not self.register:ready() then return "offline" end
    if not self.register:safe(item) then return "unsaved" end
end

-- Write down that somebody has taken a piece.
function Creations:issued(player, id)
    local item = self.register.byIndex[Numbers.index(id)]
    if item then self.register:issue(item, 1, by(player)) end
end

return Creations
