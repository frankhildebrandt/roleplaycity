local symbols = require("games.linden.symbols")
local Layer = {bytes = 14, batch = 24, initial = 1}
local triangles = {51366, 51854}

local function pair(n)
    return symbols[math.floor(n/64)] .. symbols[n%64]
end

-- One anchor on a bind triangle, independent of the current pose and zoom.
function Layer.encode(d)
    if not d or not d.face then return end
    return symbols[d.motif-1] .. symbols[d.dye] .. pair(d.size) .. pair(d.angle)
        .. symbols[d.body] .. symbols[math.floor(d.face/4096)] .. pair(d.face%4096)
        .. pair(d.u) .. pair(d.v)
end

local function digit(data, index)
    return symbols.index[data:byte(index)]
end

local function number(data, start)
    return digit(data,start)*64 + digit(data,start+1)
end

function Layer.valid(data, body)
    if type(data) ~= "string" or #data ~= Layer.bytes or data:find("[^0-9a-zA-Z_%-]") then return false end
    local dye, size, angle = digit(data,2), number(data,3), number(data,5)
    local model, face = digit(data,7), digit(data,8)*4096 + number(data,9)
    local u, v = number(data,11), number(data,13)
    return dye >= 1 and dye <= 10 and size >= 12 and size <= 350 and angle < 360
        and triangles[model] ~= nil and (not body or model == body)
        and face < triangles[model] and u+v <= 4095
end

-- Incremental Adler-32 covers both torn files and valid-looking edits to a page.
function Layer.check(sum, page)
    local a, b = sum%65536, math.floor(sum/65536)
    for i = 1, #page do
        a = (a + page:byte(i))%65521
        b = (b + a)%65521
    end
    return b*65536 + a
end

function Layer.page(data)
    if #data == 0 or #data > Layer.batch*Layer.bytes or #data%Layer.bytes ~= 0 then return false end
    for i = 1, #data, Layer.bytes do
        if not Layer.valid(data:sub(i, i+Layer.bytes-1)) then return false end
    end
    return true
end

return Layer
