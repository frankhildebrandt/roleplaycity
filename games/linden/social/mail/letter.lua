-- The limits of a mail. A line break is the only control character, and only the body has any.
local Text = require("games.linden.social.text")
local Letter = {subject = 60, body = 2000}

-- A pattern would go through a long row of blanks again and again.
local function trim(body)
    local first, last = body:find("%S"), #body
    if not first then return "" end
    while body:find("^%s", last) do last = last - 1 end
    return body:sub(first, last)
end

-- Returns subject and body without blanks around them, or nil if one of them is empty, too long or not printable.
function Letter.read(subject, body)
    if #subject > 4 * Letter.subject then return end
    subject, body = Text.trim(subject), trim(body)
    if not Text.valid(subject, Letter.subject) then return end
    local line = body:gsub("\n", " ")
    if not Text.valid(line, Letter.body) then return end
    return subject, body
end

return Letter
