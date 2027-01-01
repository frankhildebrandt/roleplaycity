-- Leave the camera, frame limiter, blur, brighter lights, accessibility and audio choices to the player.
local Presets = {names = {"Niedrig", "Mittel", "Hoch", "Ultra", "Individuell"}}
local levels = {
    range       = {1, 2, 3, 5},
    detail      = {1, 2, 3, 4},
    lod         = {1, 2, 5, 9},
    transition  = {2, 3, 3, 4},
    reflections = {1, 2, 3, 4},
    grass       = {1, 2, 2, 2},
    rays        = {1, 2, 3, 4},
    occlusion   = {1, 2, 2, 2},
    relief      = {1, 2, 2, 2},
    clouds      = {1, 2, 2, 2},
    skin        = {1, 2, 2, 2},
    bounce      = {1, 2, 2, 2},
    mirrors     = {1, 2, 2, 2},
    skyline     = {1, 2, 2, 2},
    steam       = {1, 2, 2, 2},
    tracks      = {1, 2, 2, 2},
    iris        = {1, 2, 2, 2},
    fronts      = {1, 2, 2, 2},
    chipped     = {1, 2, 2, 2},
    penumbra    = {1, 2, 2, 2},
    windows     = {1, 2, 2, 2},
    daylight    = {1, 2, 2, 2},
    grime       = {1, 2, 2, 2},
    rainbow     = {1, 2, 2, 2},
    milkyway    = {1, 2, 2, 2},
    raindrops   = {1, 2, 2, 2},
    drift       = {1, 2, 2, 2},
    heat        = {1, 2, 2, 2},
    folds       = {1, 2, 2, 2},
    wakes       = {1, 2, 2, 2},
    runoff      = {1, 2, 2, 2},
    billows     = {1, 2, 2, 2},
    sunrays     = {1, 2, 2, 2},
    textures    = {1, 1, 1, 1},
    casts       = {1, 2, 2, 2},
    shadow      = {1, 2, 3, 4},
    hdr         = {1, 2, 2, 2},
    glow        = {2, 3, 3, 4},
    grading     = {1, 2, 2, 2},
    shafts      = {1, 2, 2, 2},
    polish      = {1, 2, 2, 2},
}

function Presets.apply(values, index)
    for key, choices in pairs(levels) do values[key] = assert(choices[index]) end
end

-- The low choice of an option, or nothing if presets leave it to the player.
function Presets.lowest(key) return levels[key] and levels[key][1] end

-- Derive the label from actual options so a manual change cannot leave a stale preset.
function Presets.index(values)
    local level = values.detail
    for key, choices in pairs(levels) do
        if values[key] ~= choices[level] then return #Presets.names end
    end
    return level
end

return Presets
