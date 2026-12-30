local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Outfits = require("tests.clipping.outfits")
local Studio = require("tests.studio")
local Scan = {time = 10}

local sides, tilt = 8, 0.12
-- Smaller spots, in cm², disappear at the usual distance of the camera.
local smallest = 1
-- Ranks count from the skin outwards. A shirt may hang over the trousers or be tucked in, so both share one.
-- Shoes, belts, armwear and everything on the head have no fixed order and are left out.
local ranks = {
    {"^bra%d", 1}, {"^briefs%d", 1},
    {"^upper%d", 3}, {"^top", 3}, {"^vest%d", 3}, {"^dress", 3}, {"^trousers%d", 3}, {"^denim%d", 3}, {"^bottom", 3},
    {"^male_", 3},
    {"^openCoat", 5}, {"^coat", 5}, {"^jacket", 5},
}

-- Wardrobe keys start with the figure and the mesh.
local function mesh(part)
    return part.key and part.key:match("^%a+:([^:]+)") or "skin"
end

-- Skin surfaces include the trim of a garment, which is the skin seen in its openings.
local function rank(part, name)
    if part.kind == 1 then return 0 end
    if part.kind ~= 4 and part.kind ~= 14 and part.kind ~= 15 then return end
    for _, row in ipairs(ranks) do if name:match(row[1]) then return row[2] end end
end

-- Give the studio and the scan the same player, so the picture shows what was measured.
function Scan.pose(p, outfit)
    p.speed, p.state.look = 0, Look.encode(outfit.look)
    if outfit.stance == "sit" then p.state.sitting = true end
    if outfit.stance == "walk" then p.speed, p.lead = 2.75, outfit.step end
    return p
end

local function dressed(outfit)
    local avatar = Avatar.new()
    local p = Scan.pose({id = 1, yaw = 0, x = 0, z = 0, state = {wave = 0}}, outfit)
    if p.lead then Studio.approach(avatar, p, Scan.time) end
    avatar:animate(p, Scan.time)
    return avatar
end

-- A trim is sewn to its garment. The collar of a shirt lies on the lapel on purpose.
local function intended(look, spot)
    local garment = spot.inner:gsub("Trim", ""):gsub("^trim", "upper")
    local collar = look.body == 1 and 1.40 or 1.30
    return garment == spot.outer or spot.inner:match("^upper") and spot.y > collar
end

-- Return the largest spot of every two garments, starting with the worst. Its height and distance from the middle
-- are in metres as the camera sees them.
function Scan.outfit(outfit)
    local avatar, layers, names = dressed(outfit), {}, {}
    for _, part in ipairs(avatar.parts) do
        local name = mesh(part)
        local order = rank(part, name)
        if order then layers[#layers + 1], names[#names + 1] = {part.mesh, order}, name end
    end
    local motion, found, pairs = avatar.motion, {}, {}
    local spots = findClipping(avatar.pose, layers, sides, tilt)
    table.sort(spots, function(a, b) return a.area > b.area end)
    for _, spot in ipairs(spots) do
        spot.inner, spot.outer, spot.outfit = names[spot.inner], names[spot.outer], outfit
        spot.height = motion.ground + motion.offset + spot.y * motion.scale
        spot.aside = (spot.z * math.sin(spot.yaw) - spot.x * math.cos(spot.yaw)) * motion.scale
        spot.name = ("%d %s>%s"):format(outfit.seed, spot.inner, spot.outer)
        if spot.area >= smallest and not pairs[spot.name] and not intended(outfit.look, spot) then
            pairs[spot.name], found[#found + 1] = true, spot
        end
    end
    return found
end

-- Search consecutive seeds until the callback returns false.
function Scan.search(first, catalogue, visit)
    local seed = first
    repeat
        local more = visit(seed, Scan.outfit(Outfits.draw(seed, catalogue)))
        seed = seed + 1
    until not more
end

return Scan
