local Photos = require("games.linden.character.skin_photos")
local cache = {}

local function use(key, outfit)
    if not cache[key] then
        cache[key] = {release = function(self)
            assert(not self.released and not cache[key])
            self.released = true
        end}
    end
    return Photos.use(cache, key, cache[key], outfit)
end

local defaults, first, second = {}, {}, {}
local face = use("face", defaults)
local legs = use("legs", first)
assert(use("face", first) == face and use("legs", first) == legs)
assert(use("legs", second) == legs)
Photos.release(first, 1)
Photos.trim(2)
assert(not face.released and not legs.released)

-- A new face must not evict the matching legs before the same outfit has claimed them.
Photos.release(second, 2)
local nextFace = use("new", first)
assert(use("legs", first) == legs)
Photos.trim(2.1)
assert(not legs.released and not nextFace.released)

-- A different arrival can reclaim unused storage before the timeout.
Photos.release(first, 3)
local replacement = use("other", second)
Photos.trim(3.1)
assert(legs.released ~= nextFace.released and not replacement.released)
Photos.trim(3.5)
assert(legs.released and nextFace.released and not face.released)
Photos.release(second)
Photos.release(second)
assert(replacement.released)
Photos.release(defaults)
assert(face.released and not next(cache))
print("PASS skin photos | shared owners, return, pressure, timeout and outfit change")
