-- A fitted outfit can use one photograph on several meshes. Count it once per outfit.
local Photos = {}
local weakKeys = {__mode = "k"}
local users = setmetatable({}, weakKeys)
local idle = {}
local replacements = 0

local function discard(texture, slot)
    slot.cache[slot.key] = nil
    idle[texture], users[texture] = nil, nil
    texture:release()
end

-- The caches are weak. The caller hands over the photograph itself, so no collection takes a new one before its claim.
function Photos.use(cache, key, texture, outfit)
    if not outfit then return texture end
    local owners = users[texture]
    if not owners then
        if next(idle) then replacements = replacements + 1 end
        owners = setmetatable({}, weakKeys)
        users[texture] = owners
    end
    if not owners[outfit] then
        idle[texture] = nil
        owners[outfit] = true
        outfit.photos = outfit.photos or {}
        outfit.photos[texture] = {cache = cache, key = key}
    end
    return texture
end

-- Only departures get a short grace period for movement across the visibility boundary.
function Photos.release(outfit, time)
    if not outfit or not outfit.photos then return end
    for texture, slot in pairs(outfit.photos) do
        local owners = users[texture]
        owners[outfit] = nil
        if not next(owners) then
            if time then
                slot.expires = time + 0.5
                idle[texture] = slot
            else
                discard(texture, slot)
            end
        end
    end
    outfit.photos = nil
end

-- Wait until all outfits have claimed their photos before making room for newly uploaded ones.
function Photos.trim(time)
    for texture, slot in pairs(idle) do
        if replacements > 0 or time >= slot.expires then
            discard(texture, slot)
            replacements = math.max(0, replacements - 1)
        end
    end
    replacements = 0
end

-- Photographs on the graphics card, including those of people who have just left.
function Photos.count()
    local count = 0
    for _ in pairs(users) do count = count + 1 end
    return count
end

return Photos
