local Text = require("games.linden.social.text")
local Wire = {
    bytes = 12800, upload = 384, download = 1024, posts = 32, likes = 256,
    comments = 16, follows = 32, caption = 120, comment = 90,
}

function Wire.id(value)
    if value and #value <= 9 and value:match("^[1-9]%d*$") then return tonumber(value) end
end

function Wire.text(value, limit)
    return type(value) == "string" and #value <= limit * 2 and Text.valid(value) and Text.length(value) <= limit
end

function Wire.count(items)
    local n = 0
    for _ in pairs(items) do n = n + 1 end
    return n
end

-- ENet delivers these chunks in order. Never accept a gap, duplicate or unbounded tail.
function Wire.append(parts, index, data, size)
    if index ~= #parts + 1 or #data ~= math.min(size, Wire.bytes - #parts * size) then return false end
    parts[index] = data
    if index * size >= Wire.bytes then return table.concat(parts) end
    return true
end

function Wire.send(pixels, size, prefix, send)
    for i = 1, math.ceil(Wire.bytes / size) do
        send(prefix .. i .. " " .. pixels:sub((i-1)*size+1, i*size))
    end
end

return Wire
