local decode = require("scripts.characters.zones.json")

-- Read the meshes of one GLB: how often each material role occurs, and the shape of the cloth.
-- Only the header and the streams somebody asks for are read from disk.
local Library = {}
Library.__index = Library

local function number(text)
    local a, b, c, d = text:byte(1, 4)
    return a + 256 * (b + 256 * (c + 256 * d))
end

function Library.open(path)
    local file = assert(io.open(path, "rb"))
    file:seek("set", 12)
    local size = number(file:read(8))
    local header = file:read(size)
    file:close()
    local self = setmetatable({path = path, json = decode(header), start = 28 + size, names = {}}, Library)
    for _, mesh in ipairs(self.json.meshes) do self.names[mesh.name] = mesh end
    return self
end

-- Cache mesh metadata without keeping hundreds of GLB files open during a bake.
function Library.cache()
    local libraries = {}
    return function(path)
        libraries[path] = libraries[path] or Library.open(path)
        return libraries[path]
    end
end

local function stream(self, source, size)
    local view = self.json.bufferViews[source.bufferView + 1]
    local file = assert(io.open(self.path, "rb"))
    file:seek("set", self.start + (view.byteOffset or 0) + (source.byteOffset or 0))
    local data = file:read(size)
    file:close()
    assert(data and #data == size, "Incomplete stream in " .. self.path)
    return data
end

-- Roles and lengths are plain numbers, so infinities and tiny fractions need no care.
local function float(raw, at)
    local a, b, c, d = raw:byte(at or 1, (at or 1) + 3)
    if d % 128 == 0 then return 0 end
    local exponent = 2 * (d % 128) + math.floor(c / 128)
    return math.ldexp(1 + (a + 256 * (b + 256 * (c % 128))) / 2^23, exponent - 127) * (d > 127 and -1 or 1)
end

local function tally(self, source, amount, roles)
    local view = self.json.bufferViews[source.bufferView + 1]
    local stride = view.byteStride or 8
    local data = stream(self, source, stride * (amount - 1) + 8)
    local seen = {}
    for i = 1, stride * (amount - 1) + 1, stride do
        local raw = data:sub(i, i + 3)
        seen[raw] = (seen[raw] or 0) + 1
    end
    for raw, corners in pairs(seen) do
        local role = math.floor(float(raw) + 0.5)
        roles[role] = (roles[role] or 0) + corners
    end
end

-- Mostly plain meshes list just the corners with a role. All others are zero.
local function count(self, accessor, roles)
    if accessor.bufferView then return tally(self, accessor, accessor.count, roles) end
    local sparse = accessor.sparse
    roles[0] = (roles[0] or 0) + accessor.count - (sparse and sparse.count or 0)
    if sparse then tally(self, sparse.values, sparse.count, roles) end
end

-- Return the number of corners per role, or nil for an unknown mesh.
function Library:roles(name)
    local mesh = self.names[name]
    if not mesh then return end
    local roles = {}
    for _, primitive in ipairs(mesh.primitives) do
        local index = primitive.attributes.TEXCOORD_1
        if index then count(self, self.json.accessors[index + 1], roles) end
    end
    return roles
end

local function packed(self, index, width)
    local source = self.json.accessors[index + 1]
    return stream(self, source, source.count * width), source.count
end

-- Return the corners as flat coordinates in metres and the triangles as corners counted from one.
function Library:shape(name)
    local primitive = self.names[name].primitives[1]
    local raw, count = packed(self, primitive.attributes.POSITION, 12)
    local points, corners = {}, {}
    for i = 1, 3 * count do points[i] = float(raw, 4 * i - 3) end
    raw, count = packed(self, primitive.indices, 2)
    for i = 1, count do
        local low, high = raw:byte(2 * i - 1, 2 * i)
        corners[i] = low + 256 * high + 1
    end
    return points, corners
end

return Library
