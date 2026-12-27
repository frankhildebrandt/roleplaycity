local Layers = {}
local directory = "assets/characters/"
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Surface 14 uses variants 1–5 for shorts, 6–8 for socks, 9–11 for gloves and 12–14 for shoes.
local shorts = {0x233d61, 0xa5422e, 0x344c6c, 0x23252d, 0x565e68}
local socks = {0x303138, 0xe7e5df, 0x213554}
local gloves = {[2] = 0x252328, [3] = 0x71412d, [4] = 0x727978}
local shoes = {0xffffff, 0xe9e5db, 0x894527}

-- Use the old combined shoes and socks unchanged for matching legacy outfits.
local function footwear(look, add, mesh, wear, covered, targets)
    if covered and look.shoes == 1 and look.socks == 1 then
        add("shoes03", "shoes03.jpg", 4)
        return
    end
    local name = "feet"
    if shoes[look.shoes] then
        local pair = add("shoes03", "shoes03.jpg", 14, shoes[look.shoes])
        pair.mesh, pair.variant = mesh("footwear"), 11 + look.shoes
        name = "ankles"
    end
    local color = socks[look.socks]
    targets.tucked = covered and 1 or 0
    wear(color and name .. "Sock" or name, color, 5 + look.socks, targets.tucked)
end

-- The extra library shares the main pose, skin texture and body morphs.
function Layers.fit(look, add, parts, targets, animated, lowerSkin)
    local body = bodies[look.body]
    local skin = parts[1]
    local function mesh(name, shape)
        local key = body .. ":" .. name .. ":" .. (shape or "")
        if not meshes[key] then
            rigs[body] = rigs[body] or Rig.new(directory .. "layers-" .. body .. ".glb")
            meshes[key] = rigs[body]:part(name, targets, animated)
        end
        return meshes[key]
    end
    local function wear(name, color, variant, cut)
        local shape = look.build .. look.fitness .. (cut or "")
        parts[#parts + 1] = {
            mesh = mesh(name, shape), texture = color and skin.texture or lowerSkin(), kind = color and 14 or 1,
            color = color or skin.color, variant = color and variant or 0, transparent = false,
        }
    end

    if look.studio then
        targets.tucked = 0
        wear("sport", shorts[1], 4)
        wear("sportSkin")
        return wear("feet", nil, 0, targets.tucked)
    end
    local covered = (look.trousers or look.outfit) ~= 8
    if not covered then
        local lower = shorts[look.lower] and look.lower or 5
        targets.short = (lower == 3 or lower == 4) and 1 or 0
        wear("shorts", shorts[lower], lower, targets.short)
        wear("legs")
    end
    footwear(look, add, mesh, wear, covered, targets)
    if gloves[look.gloves] then wear("gloves", gloves[look.gloves], 7 + look.gloves) end
end

return Layers
