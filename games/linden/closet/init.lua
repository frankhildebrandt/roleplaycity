local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Name = require("games.linden.closet.name")
local Piece = require("games.linden.closet.piece")

-- A closet lists finished pieces in the order they were acquired. Each entry keeps its content, maker and name.
-- Nobody edits an entry. The list only grows, so the owner's client needs just the entries it has not seen.
local Closet = {limit = 1024, page = 64}

function Closet.line(piece)
    return piece.content .. " " .. piece.maker .. " " .. piece.name
end

function Closet.read(line)
    local content, maker, name = line:match("^(%S+) ([%l%d%-]+) (.+)$")
    if not content or #maker > 32 or not Name.valid(name) or not Piece.decode(content) then return end
    return {content = content, maker = maker, name = name}
end

function Closet.owns(closet, content)
    for _, piece in ipairs(closet) do
        if piece.content == content then return piece end
    end
end

-- Two houses may sell the same combination. The same article only enters once.
function Closet.has(closet, piece)
    for _, own in ipairs(closet) do
        if own.content == piece.content and own.maker == piece.maker and own.name == piece.name then return true end
    end
    return false
end

-- Return a new closet, so a failed save can go back to the previous one.
function Closet.with(closet, ...)
    local copy = {unpack(closet)}
    for _, piece in ipairs({...}) do copy[#copy + 1] = piece end
    return copy
end

-- Turn everything worn into finished pieces. A maker of "-" marks clothes from before the shops.
function Closet.from(code, maker)
    local closet = {}
    Piece.each(Look.decode(code), function(kind, _, content)
        if content and not Closet.owns(closet, content) then
            local _, fields = Piece.decode(content)
            closet[#closet + 1] = {content = content, maker = maker or "-", name = Name.cut(kind, fields)}
        end
    end)
    return closet
end

function Closet.encode(closet)
    local lines = {}
    for i, piece in ipairs(closet) do lines[i] = Closet.line(piece) .. "\n" end
    return table.concat(lines)
end

-- Reject the whole list as soon as one entry is damaged. Never drop a piece silently.
function Closet.decode(text)
    local closet = {}
    for line in text:gmatch("([^\n]*)\n") do
        closet[#closet + 1] = Closet.read(line)
        if not closet[#closet] or #closet > Closet.limit then return end
        if Closet.line(closet[#closet]) ~= line then return end
    end
    if Closet.encode(closet) == text then return closet end
end

-- A page replaces everything from its first entry on. The new table tells open editors to read it again.
function Closet.receive(inbox, data)
    local from, text = data:match("^(%d+)\n(.*)$")
    local page = from and Closet.decode(text)
    local own = inbox.closet or {}
    from = tonumber(from)
    if not page or from < 1 or from > #own + 1 then return end
    local closet = {unpack(own, 1, from - 1)}
    for _, piece in ipairs(page) do closet[#closet + 1] = piece end
    inbox.closet = closet
end

-- Dressing chooses among owned pieces and how to wear them. Only the salon changes the body.
function Closet.accepts(closet, before, after, salon)
    local worn, allowed = {}, true
    Piece.each(before, function(_, place, content) worn[place] = content end)
    Piece.each(after, function(_, place, content)
        if content and content ~= worn[place] and not Closet.owns(closet, content) then allowed = false end
    end)
    if not allowed then return false end
    for _, field in ipairs(Look.fields) do
        if before[field] ~= after[field] and not Kinds.byField[field] and not Kinds.worn[field] and not salon then
            return false
        end
    end
    return true
end

return Closet
