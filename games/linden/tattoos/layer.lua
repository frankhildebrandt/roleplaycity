local symbols = require("games.linden.symbols")
local Layer = {bytes = 14, batch = 24, initial = 1, count = 380}
-- Five banks of 64 fill the second symbol. The angle pair carries each further block of 320.
local block = 320
local triangles = {52882, 53416}
local bands = {[65]=true, [69]=true, [122]=true, [127]=true, [131]=true, [132]=true}
for i = 235, 244 do bands[i] = true end
for i = 341, 348 do bands[i] = true end

function Layer.canWrap(id)
    return bands[id] == true
end

function Layer.maximum(id)
    return id > 164 and 1000 or 350
end

local function pair(n)
    return symbols[math.floor(n/64)] .. symbols[n%64]
end

-- Preserve the first bank and full-strength model codes byte for byte.
function Layer.encode(d)
    if not d or not d.face or d.motif < 1 or d.motif > Layer.count then return end
    local index = (d.motif-1)%block
    local turn = d.angle + (d.wrap and 512 or 0) + 1024*math.floor((d.motif-1)/block)
    local dye = d.dye + 12*math.floor(index/64)
    local model = d.body + 3*((100-(d.strength or 100))/5)
    return symbols[index%64] .. symbols[dye] .. pair(d.size) .. pair(turn)
        .. symbols[model] .. symbols[math.floor(d.face/4096)] .. pair(d.face%4096)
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
    local bank, size, angle = digit(data,2), number(data,3), number(data,5)
    if bank >= 60 then return false end
    local id, dye = 1+digit(data,1)+64*math.floor(bank/12), bank%12
    id, angle = id+block*math.floor(angle/1024), angle%1024
    local model, face = digit(data,7), digit(data,8)*4096 + number(data,9)
    local rig = model%3
    if angle >= 512 and Layer.canWrap(id) then angle = angle-512 end
    return id <= Layer.count and dye >= 1 and dye <= 10 and size >= 12 and size <= Layer.maximum(id)
        and angle < 360 and model < 60 and triangles[rig] ~= nil and (not body or rig == body)
        and face < triangles[rig] and number(data,11)+number(data,13) <= 4095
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

function Layer.page(data, body)
    if #data == 0 or #data > Layer.batch*Layer.bytes or #data%Layer.bytes ~= 0 then return false end
    for i = 1, #data, Layer.bytes do
        if not Layer.valid(data:sub(i, i+Layer.bytes-1), body) then return false end
    end
    return true
end

return Layer
