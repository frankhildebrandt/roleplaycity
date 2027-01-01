-- Released geometry can re-enter the active view at the same detail. Retain no cell or gameplay data.
local Cache = {}
Cache.__index = Cache

function Cache.new(limit)
    return setmetatable({limit = limit, bytes = 0, entries = {}}, Cache)
end

-- Numeric cell/detail keys never collide with the string addresses of distant patches.
local function key(item)
    return item.key or (item.cell.id * 3 + item.detail)
end

function Cache:take(item)
    local entry = self.entries[key(item)]
    if not entry then return end
    if entry.prev then entry.prev.next = entry.next else self.first = entry.next end
    if entry.next then entry.next.prev = entry.prev else self.last = entry.prev end
    self.bytes = self.bytes - entry.bytes
    self.entries[entry.key] = nil
    return entry.mesh
end

function Cache:keep(item)
    -- A charge for small meshes also caps the number of GPU resources held by the cache.
    local bytes = math.max(32768, item.mesh:bytes())
    if bytes > self.limit then return item.mesh:release() end
    local previous = self:take(item)
    if previous then previous:release() end
    while self.bytes + bytes > self.limit do self:take(self.first):release() end
    local entry = {key = key(item), mesh = item.mesh, bytes = bytes, prev = self.last}
    if self.last then self.last.next = entry else self.first = entry end
    self.last, self.entries[entry.key] = entry, entry
    self.bytes = self.bytes + bytes
end

-- A cell has changed, so its old geometry must not return at any detail.
function Cache:forget(cell)
    for detail = 0, 2 do
        local mesh = self:take({cell = cell, detail = detail})
        if mesh then mesh:release() end
    end
end

function Cache:count()
    local count = 0
    for _ in pairs(self.entries) do count = count + 1 end
    return count
end

function Cache:clear()
    while self.first do self:take(self.first):release() end
end

return Cache
