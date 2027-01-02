local Choreo = require("games.linden.dancing.choreo")
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Poles = require("games.linden.poles")
local Store = require("games.linden.dancing.store")
local Styles = require("games.linden.character.animation.dances")

-- What the own client knows about the dance mode: the report of the server, the open page and the choreography in the
-- making. The keys are in control.lua, the picture is in bar.lua.
--   coming, partner, leader    from the server: next move and the IDs of two people, if any
--   steps, index, code         from the server: the running choreography
--   base                       the last dance that was no link
--   draft, slot                steps in the making and their slot, if they replace an older choreography
local Stage = {actions = {}, news = 4, keys = 7}
Stage.__index = Stage

function Stage.new()
    return setmetatable({page = 1}, Stage)
end

local function person(id)
    return tonumber(id) > 0 and tonumber(id) or nil
end

-- The message "dance" reads as Dancing.summary writes it.
function Stage.actions.dance(inbox, detail)
    local self = inbox.dance
    local coming, partner, leader, rest = detail:match("^(%d+) (%d+) (%d+) ?(.*)$")
    self.coming, self.partner, self.leader, self.steps, self.index, self.code = nil, nil, nil, nil, nil, nil
    if not coming then return end
    self.coming, self.partner, self.leader = person(coming), person(partner), person(leader)
    if not Emotes[self.coming] then self.coming = nil end
    local index, code = rest:match("^(%d+) (%S+)$")
    local steps = code and Choreo.read(code)
    if steps and steps[tonumber(index)] then self.steps, self.index, self.code = steps, tonumber(index), code end
end

-- A short line in the bar, such as the reason why nothing happened.
function Stage:say(text)
    self.note = {text = text, at = clock.now()}
end

function Stage:current()
    return self.note and clock.now() - self.note.at < Stage.news and self.note.text or nil
end

-- A style with more dances than number keys spreads evenly over several pages.
local function spread(pages, style)
    local parts = math.ceil(#style / Stage.keys)
    local size = math.ceil(#style / parts)
    for part = 1, parts do
        local page = {label = parts > 1 and style.label .. " " .. part or style.label, style = style}
        for i = (part - 1) * size + 1, math.min(#style, part * size) do
            page[#page + 1] = {label = style[i].label, id = style[i].id, action = "emote:" .. style[i].id}
        end
        pages[#pages + 1] = page
    end
end

local floor, samples = {}, {label = "Vorlagen"}
for _, style in ipairs(Styles) do spread(floor, style) end
for i, sample in ipairs(Choreo.samples) do
    samples[i] = {label = sample.label, code = sample.code, action = "dance:perform:" .. sample.code}
end

-- All pages the keys reach from here: the styles, the samples and the own choreographies. The pole needs one nearby,
-- and a choreography in the making only takes single dances.
function Stage:pages(me)
    local pages, pole = {}, Poles.near(me) and not self.draft
    for _, page in ipairs(floor) do
        if pole or not page.style.pole then pages[#pages + 1] = page end
    end
    if self.draft then return pages end
    pages[#pages + 1] = samples
    local own = Store.current:entries()
    if own[1] then pages[#pages + 1] = own end
    return pages
end

-- Keep up with the figure. A dance that begins opens its own page, later only the keys turn it.
function Stage:follow(me)
    local id = Dance.current(me.state)
    if not id or not Emotes[id] then
        self.base, self.wish = nil, nil
        return false
    end
    if not Emotes[id].once or not self.base then
        local began = not self.base
        self.base = Emotes[id].once and Styles[1][1].id or id
        if began then self:turn(me, self.base) end
    end
    if self.wish and (clock.now() - self.wish.at > 6 or self.wish.item.id == self.base) then self.wish = nil end
    return true
end

-- Open the page with this dance.
function Stage:turn(me, id)
    for i, page in ipairs(self:pages(me)) do
        for _, item in ipairs(page) do
            if item.id == id then self.page = i end
        end
    end
end

-- The open page. Pages come and go with the place and the choreographies.
function Stage:open(me)
    local pages = self:pages(me)
    self.page = math.max(1, math.min(self.page, #pages))
    return pages[self.page], pages
end

-- Whether an entry of a page is the one in effect.
function Stage:runs(item)
    if item.code then return item.code == self.code end
    if self.steps then return self.steps[self.index].id == item.id end
    return item.id == self.base
end

return Stage
