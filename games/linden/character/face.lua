local Face = {neutral = {}, scale = {}, limits = {}, fields = {}, rigs = {}}

-- The finer half of the face. The baker visage.py stores one target per direction under the same names.
-- Saved codes depend on this order. Append new features at the end of the codec, see details.lua.
local both = {
    "headWidth", "headDepth", "headHeight", "headBack", "headAngle", "headFat",
    "foreheadSlope", "foreheadHeight", "foreheadDepth", "temples",
    "cheekInner", "cheekHeight", "chinCleft", "chinForward", "jawDrop", "doubleChin",
    "eyeHeight", "eyeInner", "epicanthus", "foldAngle", "foldVolume", "lidInner", "lidMiddle", "lidOuter",
    "eyePushInner", "eyePushOuter", "bagVolume", "bagHeight", "bagDepth", "browDepth",
    "noseVolume", "noseForward", "noseY", "noseHump", "noseGreek", "nosePress", "noseRoot", "noseLower",
    "tipWidth", "septum", "noseBase", "nostrilFlare", "nostrilWidth", "nostrilAngle",
    "mouthHeight", "mouthDepth", "mouthForward", "upperVolume", "upperHeight", "upperWidth", "upperMiddle",
    "upperCorner", "lowerVolume", "lowerHeight", "lowerWidth", "lowerMiddle", "lowerCorner",
    "cupidBow", "cupidWidth", "philtrum", "dimples", "laughLines",
    "earHeight", "earDepth", "earLobe", "earFlap", "earWing", "earTurn", "earForward", "earY",
}
-- These shapes only grow from the neutral face.
local single = {
    "headOval", "headDiamond", "headOblong", "headPear", "headHeart", "chinPoint",
    "earPointed", "earRound", "earSquare", "earTriangle",
}
-- The original sliders keep their saved whole steps and store sixteenths beside them.
Face.refined = {
    "shape", "cheeks", "nose", "lips", "chin", "spacing", "bones", "depth", "width", "jaw", "tilt", "fold",
    "browHeight", "browTilt", "bridge", "tip", "noseLength", "ears", "mouthY", "corners", "chinHeight", "eyeSize",
}

local function add(names, limit, neutral)
    for _, key in ipairs(names) do
        Face.fields[#Face.fields + 1] = key
        Face.limits[key], Face.neutral[key], Face.scale[key] = limit, neutral, 16
    end
end
add(both, 7, 4)
add(single, 5, 1)
for _, key in ipairs(Face.refined) do Face.scale[key] = 16 end

-- Older looks and stock figures leave these features out.
function Face.bind(targets, look)
    for _, key in ipairs(Face.fields) do
        local neutral = Face.neutral[key]
        local value = (look[key] or neutral) - neutral
        if value ~= 0 then
            targets[key .. (value < 0 and "-decr" or "-incr")] = math.abs(value) / (Face.limits[key] - neutral)
        end
    end
    return targets
end

-- Small changes in many places give a face of its own. One outline at most, and never an unusual ear.
function Face.vary(look, random)
    for _, key in ipairs(both) do
        look[key] = Face.neutral[key] + math.floor((random() + random() - 1) * 24 + 0.5) / 16
    end
    for _, key in ipairs(single) do look[key] = 1 end
    local outline = single[random(12)]
    if outline and outline:match("^head") then look[outline] = 1 + random(0, 32) / 16 end
end

-- An empty key means that everything on the head keeps its original fit.
function Face.key(look)
    local parts = {}
    for i, key in ipairs(Face.fields) do
        local value = look[key]
        if value and value ~= Face.neutral[key] then parts[#parts + 1] = i .. "=" .. value end
    end
    return table.concat(parts, ",")
end

-- Hair, hats, masks and jewellery share one movement. Keep the latest face of each body for the next change.
local latest = {}
function Face.field(look)
    local key = Face.key(look)
    if key == "" then return end
    local last = latest[look.body]
    if not last or last.key ~= key then
        last = {key = key, field = Face.rigs[look.body]:field(Face.bind({}, look))}
        latest[look.body] = last
    end
    return last.field
end

return Face
