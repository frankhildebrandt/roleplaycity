local Text = {limit = 180}
local glyph = "[%z\1-\127\194-\244][\128-\191]*"

-- The game fonts contain printable ASCII and Latin-1, including German umlauts.
local function encode(code)
    if code >= 32 and code <= 126 then return string.char(code) end
    if code >= 161 and code <= 255 then return string.char(192 + math.floor(code / 64), 128 + code % 64) end
end

function Text.valid(value, limit)
    limit = limit or Text.limit
    if #value > limit * 2 or not value:find("[^ ]") then return false end
    local i, count = 1, 0
    while i <= #value do
        local first, second = value:byte(i, i + 1)
        if first >= 32 and first <= 126 then
            i = i + 1
        elseif (first == 194 or first == 195) and second and second >= (first == 194 and 161 or 128)
            and second <= 191 then
            i = i + 2
        else
            return false
        end
        count = count + 1
    end
    return count <= limit
end

function Text.length(value)
    return #value:gsub("[\128-\191]", "")
end

function Text.append(value, code, limit)
    local letter = encode(code)
    if not letter or Text.length(value) >= (limit or Text.limit) then return value, false end
    return value .. letter, true
end

function Text.first(value)
    return value:match("^" .. glyph) or ""
end

function Text.erase(value)
    return (value:gsub(glyph .. "$", ""))
end

function Text.trim(value)
    return value:match("^ *(.-) *$")
end

-- The beginning of a long text, cut between two letters.
function Text.short(value, most)
    if Text.length(value) <= most then return value end
    local cut, count = 0, 0
    for letter in value:gmatch(glyph) do
        if count == most - 2 then break end
        cut, count = cut + #letter, count + 1
    end
    return Text.trim(value:sub(1, cut)) .. "..."
end

-- Keep words intact where possible and split a long unbroken word at glyph boundaries.
-- Only mails have line breaks, and an empty line stays one.
function Text.wrap(value, font, size, width)
    if value:find("\n", 1, true) then
        local all = {}
        for part in (value .. "\n"):gmatch("([^\n]*)\n") do
            local some = Text.wrap(part, font, size, width)
            if #some == 0 then some[1] = "" end
            for _, line in ipairs(some) do all[#all + 1] = line end
        end
        return all
    end
    local lines, line = {}, ""
    local function append(segment)
        local together = line .. segment
        if font:width(together, size, 0) <= width then line = together return end
        if line ~= "" then lines[#lines + 1], line = line, "" end
        for letter in segment:gmatch(glyph) do
            if line ~= "" and font:width(line .. letter, size, 0) > width then
                lines[#lines + 1], line = line, ""
            end
            line = line .. letter
        end
    end
    local spaces = value:match("^ +")
    if spaces then append(spaces) end
    for token in value:gmatch("%S+ *") do append(token) end
    if line ~= "" then lines[#lines + 1] = line end
    return lines
end

return Text
