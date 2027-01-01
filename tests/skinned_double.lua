-- Stand in for the native character classes, so that plain LuaJIT moves the real joints and hands of both rigs.
-- Matrices follow native/graphics/rig.cpp. Morphs, cloth and everything on the GPU are left out.
local ffi = require("ffi")
local Rotation = require("games.linden.character.animation.rotation")
local Double = {}
local sizes = {SCALAR = 1, VEC3 = 3, VEC4 = 4}
local types = {[5121] = "const uint8_t*", [5123] = "const uint16_t*", [5125] = "const uint32_t*", [5126] = "const float*"}
local bytes, whole = {[5121] = 1, [5123] = 2, [5125] = 4, [5126] = 4}, {[5121] = 255, [5123] = 65535}

-- The asset exporters write plain names, so the header becomes a Lua table with a few replacements.
local function load(path)
    local file = assert(io.open(path, "rb"))
    local data = file:read("*a")
    file:close()
    local length = ffi.cast("const uint32_t*", ffi.cast("const char*", data) + 12)[0]
    local header = data:sub(21, 20 + length):gsub("%[", "{"):gsub("%]", "}"):gsub('"([^"]-)"%s*:', '["%1"]=')
    local glb = assert(loadstring("return " .. header:gsub("null", "nil")))()
    glb.data, glb.start = data, 28 + length
    return glb
end

local function read(glb, index)
    local accessor = glb.accessors[index + 1]
    local view, width, kind = glb.bufferViews[accessor.bufferView + 1], sizes[accessor.type], accessor.componentType
    local start = ffi.cast("const char*", glb.data) + glb.start + (view.byteOffset or 0) + (accessor.byteOffset or 0)
    local values, divisor = {}, accessor.normalized and whole[kind] or 1
    for i = 0, accessor.count - 1 do
        local row = ffi.cast(types[kind], start + i * (view.byteStride or width * bytes[kind]))
        for k = 0, width - 1 do values[#values + 1] = tonumber(row[k]) / divisor end
    end
    return values
end

local Pose = {}
Pose.__index = Pose

function Pose:rotate(name, pitch, yaw, roll)
    Rotation.euler(self[name].turn, pitch, yaw, roll)
    self.stale = true
end

function Pose:turn(name, pitch, yaw, roll)
    local turn = self[name].turn
    Rotation.multiply(turn, Rotation.euler({}, pitch, yaw, roll), turn)
    self.stale = true
end

function Pose:pivot(name)
    return unpack(self[name].pivot)
end

function Pose:orientation(name)
    local w, x, y, z = unpack(self[name].turn)
    return x, y, z, w
end

function Pose:blend(_, _, _, _, _, weight)
    assert(weight <= 0, "The double has no blended joints")
end

-- Chain every joint to its parent, which always comes first.
local function update(self)
    for _, joint in ipairs(self) do
        local parent, p = joint.parent, joint.pivot
        local x, y, z = unpack(p)
        if parent then
            Rotation.multiply(joint.world, parent.world, joint.turn)
            x, y, z = Rotation.apply(parent.world, x, y, z)
            x, y, z = x + parent.offset[1], y + parent.offset[2], z + parent.offset[3]
        else
            for i = 1, 4 do joint.world[i] = joint.turn[i] end
        end
        local u, v, w = Rotation.apply(joint.world, unpack(p))
        joint.offset[1], joint.offset[2], joint.offset[3] = x - u, y - v, z - w
    end
    self.stale = false
end

function Pose:point(name, x, y, z)
    if self.stale then update(self) end
    local joint = self[name]
    x, y, z = Rotation.apply(joint.world, x, y, z)
    return x + joint.offset[1], y + joint.offset[2], z + joint.offset[3]
end

local Rig = {}
Rig.__index = Rig
local loaded = {}

function Rig.new(path)
    return setmetatable({path = path}, Rig)
end

local function library(rig)
    loaded[rig.path] = loaded[rig.path] or load(rig.path)
    return loaded[rig.path]
end

function Rig:pose()
    local glb, pose, places = library(self), setmetatable({stale = true}, Pose), {}
    for _, index in ipairs(glb.skins[1].joints) do
        local node, joint = glb.nodes[index + 1], places[index] or {}
        local base, at = joint.parent and joint.parent.pivot or {0, 0, 0}, node.translation or {0, 0, 0}
        joint.name = node.name
        joint.pivot = {base[1] + at[1], base[2] + at[2], base[3] + at[3]}
        joint.turn, joint.world, joint.offset = Rotation.new(), Rotation.new(), {0, 0, 0}
        pose[#pose + 1], pose[node.name] = joint, joint
        for _, child in ipairs(node.children or {}) do places[child] = {parent = joint} end
    end
    return pose
end

local function mesh(glb, name)
    for _, item in ipairs(glb.meshes) do
        if item.name == name then return item.primitives[1] end
    end
end

-- Fitted parts only prove that the chosen cut exists in its library.
local part = {__index = {hangs = function() return false end, short = function() return false end}}

function Rig:has(name)
    return mesh(library(self), name) ~= nil
end

function Rig:part(name)
    assert(self:has(name), self.path .. " misses " .. name)
    return setmetatable({name = name, path = self.path}, part)
end

-- The work of other threads is done as soon as somebody asks for it.
local function job(result)
    return {ready = function() return true end, take = function() return result end}
end

function Rig:start(...)
    return job(self:part(...))
end

function Rig:field()
    return {at = function() return 0, 0, 0 end}
end

-- Positions and triangles of a whole mesh in any model, such as one detail level of a prop with all its materials.
function Double.mesh(path, name)
    local glb, points, corners = library({path = path}), {}, {}
    for _, item in ipairs(glb.meshes) do
        for _, primitive in ipairs(item.name == name and item.primitives or {}) do
            local first = #points / 3
            for _, i in ipairs(read(glb, primitive.indices)) do corners[#corners + 1] = first + i end
            for _, value in ipairs(read(glb, primitive.attributes.POSITION)) do points[#points + 1] = value end
        end
    end
    assert(#corners > 0, path .. " misses " .. name)
    return points, corners
end

-- Bind positions of the vertices a mesh really draws, each with its four weighted joints.
function Double.skin(rig, name, pose)
    local glb = library(rig)
    local primitive, points, seen = mesh(glb, name), {}, {}
    local at = primitive.attributes
    local positions, joints, weights = read(glb, at.POSITION), read(glb, at.JOINTS_0), read(glb, at.WEIGHTS_0)
    for _, i in ipairs(read(glb, primitive.indices)) do
        if not seen[i] then
            seen[i] = true
            local point = {positions[3*i + 1], positions[3*i + 2], positions[3*i + 3]}
            for k = 1, 4 do
                local weight = weights[4*i + k]
                if weight > 0 then point[#point + 1] = {name = joints[4*i + k] + 1, weight = weight} end
            end
            points[#points + 1] = point
        end
    end
    return points
end

-- Let every native class answer without a GPU. The returned function makes renderers that accept all calls.
function Double.stage()
    local silent = {__index = function() return function() end end}
    _G.Rig = Rig
    for _, name in ipairs({"Surface", "SkinBatch", "Geometry", "StrapBed"}) do
        _G[name] = {new = function() return setmetatable({}, silent) end}
    end
    _G.Surface.prepare = function() return true end
    for _, name in ipairs({"HairJob", "LiningJob"}) do
        _G[name] = {new = function() return job(setmetatable({}, silent)) end}
    end
    _G.RigJob = {new = function(path) return job(Rig.new(path)) end}
    _G.clock = {now = function() return 0 end}
    return function(calls)
        calls = calls or {}
        calls.visible = calls.visible or function() return true end
        return setmetatable(calls, silent)
    end
end

Double.Rig = Rig
return Double
