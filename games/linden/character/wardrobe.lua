local Wardrobe = {}
local directory = "assets/characters/"
local rigs = {}
local surfaces = setmetatable({}, {__mode = "v"})
local meshes = setmetatable({}, {__mode = "v"})

local bodies = {"male", "female"}
local hairstyles = {"short02", "short01", "short04", "afro01", "bob02", "ponytail01", "braid01", "long01"}
-- Diffuse maps range from nearly black curls to pale, straight locks.
local hairLightness = {61, 29, 36, 8, 148, 61, 38, 42}
local clothes = {"male_casualsuit01", "male_casualsuit05", "male_elegantsuit01"}
local iris = {"brown", "green", "blue", "grey"}
local glasses = {"frame", "reader", "round"}
local complexion = {
    {1, 0xffffff}, {1, 0xe7cab5}, {2, 0xffffff}, {2, 0xd3aa8c}, {3, 0xffffff}, {3, 0xb29084},
}
Wardrobe.hair = {0x251e1c, 0x513425, 0x825132, 0xb3794f, 0xd2ab76, 0x956456, 0xb8b6ae}
Wardrobe.dye = {0xffffff, 0x78a4aa, 0xc36d5f, 0xdfb66f, 0x7680b3, 0x504f59}

local function morphs(look)
    local targets = {["profile" .. look.profile] = 1, age = (look.age - 1) / 2}
    targets.round, targets.square = math.max(0, 5 - look.shape) / 4, math.max(0, look.shape - 5) / 4
    for _, key in ipairs({"cheeks", "nose", "lips", "chin"}) do
        local value = (look[key] - 5) / 4
        targets[key .. (value < 0 and "-decr" or "-incr")] = math.abs(value)
    end
    return targets
end

function Wardrobe.fit(look)
    -- Lua cannot see the memory owned by OpenGL when cycling through outfits.
    collectgarbage("step", 128)
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new(directory .. body .. ".glb")
    local rig, targets, parts = rigs[body], morphs(look), {}
    local animated = {"blink" .. look.profile, "speech", "smile", "brow"}
    local function add(name, file, kind, color, shape)
        local key = body .. ":" .. name .. ":" .. (shape or "")
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local texture = surfaces[file] or Surface.new(directory .. file)
        surfaces[file] = texture
        parts[#parts + 1] = {mesh = mesh, texture = texture, kind = kind, color = color or 0xffffff,
                             transparent = kind == 8 or kind == 10}
        return parts[#parts]
    end
    local tone, outfit = complexion[look.skin], clothes[look.outfit]
    local hair, color = hairstyles[look.hair], Wardrobe.hair[look.color]
    local head = table.concat({look.profile, look.shape, look.age})
    local face = table.concat({head, look.cheeks, look.nose, look.lips, look.chin})
    local skin = body .. tone[1] .. look.age .. ".jpg"
    add("skin", skin, 1, tone[2], face)
    parts[1].accent, parts[1].variant = color, look.beard - 1
    add("trim" .. look.outfit, skin, 1, tone[2])
    add(outfit, outfit .. ".jpg", 4, Wardrobe.dye[look.dye])
    add("shoes03", "shoes03.jpg", 4)
    add("eyes", iris[look.eyes] .. ".png", 3, nil, head)
    add("teeth", "teeth.jpg", 7, 0x997e74, head .. look.lips)
    add("brows", "brows.png", 5, color, head)
    add("lashes", "lashes.png", 6, nil, head)
    local frame = glasses[look.glasses - 1]
    if frame then add(frame, frame .. ".png", 9, nil, head) end
    if hair then
        local level = hairLightness[look.hair] / 255
        add(hair, hair .. ".png", 2, color, head).variant = level
        add(hair, hair .. ".png", 8, color, head).variant = level
        local locks = add(hair .. "_locks", hair .. ".png", 10, color, head)
        locks.near, locks.variant = true, level
    end
    return rig:pose(), parts
end

return Wardrobe
