local Wire = require("games.linden.photos.wire")
local Album = {limit = 16}
Album.__index = Album
local header, width = "RP1", Wire.bytes + 12

-- Keep every picture in a single atomic local record. An unreadable album is never overwritten.
function Album.open(key, store)
    local self = setmetatable({key = key, store = store, items = {}}, Album)
    local data = store.readAlbum(key)
    self.original = data
    if data == "" then return self end
    if not data or data:sub(1, #header) ~= header then return end
    local size = #data - #header
    if size % width ~= 0 or size > width * Album.limit then return end
    for start = #header + 1, #data, width do
        local stamp = data:sub(start, start + 11)
        if not stamp:match("^%d+$") or tonumber(stamp) > 9999999999 then return end
        self.items[#self.items + 1] = {stamp = tonumber(stamp), pixels = data:sub(start + 12, start + width - 1)}
    end
    return self
end

function Album:save(items)
    if self.store.readAlbum(self.key) ~= self.original then return false end
    local pieces = {header}
    for _, item in ipairs(items) do
        pieces[#pieces + 1] = ("%012d"):format(item.stamp) .. item.pixels
    end
    local bytes = table.concat(pieces)
    if not self.store.writeAlbum(self.key, bytes) then return false end
    self.items, self.original = items, bytes
    return true
end

function Album:add(pixels, stamp)
    if type(pixels) ~= "string" or #pixels ~= Wire.bytes or #self.items >= self.limit then return false end
    local items = {{stamp = math.floor(stamp or os.time()), pixels = pixels}}
    for i, item in ipairs(self.items) do items[i+1] = item end
    return self:save(items)
end

function Album:remove(index)
    if not self.items[index] then return false end
    local items = {unpack(self.items)}
    table.remove(items, index)
    return self:save(items)
end

return Album
