local Album = require("games.linden.photos.album")
local Wire = require("games.linden.photos.wire")
local files, store = {}, {}
function store.readAlbum(key) return files[key] or "" end
function store.writeAlbum(key, data)
    assert(#data <= 256 * 1024)
    if store.failed then return false end
    files[key] = data
    return true
end

local a = assert(Album.open("a", store))
local photo = string.rep("\0\255\n\t", Wire.bytes / 4)
assert(not a:add(nil) and not a:add(photo .. "x") and not a:add(photo:sub(2)))
local outdated = assert(Album.open("a", store))
assert(a:add(photo))
assert(not outdated:add(photo) and #outdated.items == 0)
assert(#Album.open("b", store).items == 0)
assert(Album.open("a", store).items[1].pixels == photo)
store.failed = true
assert(not a:remove(1) and not a:add(photo) and #a.items == 1)
store.failed = false
for i = 2, Album.limit do assert(a:add(string.rep(string.char(i), Wire.bytes))) end
assert(not a:add(photo) and #a.items == Album.limit)
assert(a.items[Album.limit].pixels == photo and a:remove(1))
assert(#Album.open("a", store).items == Album.limit - 1)
files.a = files.a:sub(1, -2)
assert(not Album.open("a", store) and not a:remove(1))
assert(not Album.open("a", {readAlbum = function() return nil end}))
