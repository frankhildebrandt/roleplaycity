local Look = require("games.linden.character.look")
local Templates = {names = {"Eigener Entwurf"}, codes = {}}

-- Presets are editable starting points. Only the resulting choices travel over the network.
local function add(name, choices)
    local look = Look.neutral()
    for key, value in pairs(choices) do
        assert(Look.limits[key], key)
        look[key] = value
    end
    look.trousers = choices.trousers or look.outfit
    local i = #Templates.names + 1
    Templates.names[i], Templates.codes[i] = name, Look.encode(look)
end

add("Nora", {body = 2, hair = 6, color = 4, eyes = 2, skin = 1, freckles = 4, shape = 4, cheeks = 6,
    nose = 4, tip = 5, lips = 6, tilt = 5, brows = 2, outfit = 1, dye = 2, pants = 2, height = 4})
add("Karim", {profile = 3, skin = 5, hair = 4, color = 1, beard = 2, eyes = 6, shape = 7, jaw = 6,
    nose = 7, lips = 6, brows = 4, width = 6, build = 6, fitness = 7, height = 7, outfit = 5, dye = 7})
add("Mika", {body = 2, profile = 2, skin = 3, eyes = 1, hair = 10, color = 1, shape = 7, chin = 4,
    cheeks = 3, browTilt = 5, fold = 2, spacing = 6, age = 2, height = 3, build = 3, outfit = 2, pants = 5})
add("Henrik", {age = 3, eyes = 4, hair = 3, color = 7, beard = 7, brows = 5, depth = 6, bridge = 6,
    chin = 7, noseLength = 6, mouthY = 3, ears = 6, height = 8, build = 8, outfit = 7, pants = 6})
add("Elif", {body = 2, skin = 4, eyes = 6, hair = 8, color = 2, brows = 5, eyeSize = 4, corners = 5,
    jaw = 3, shape = 3, bones = 6, bridge = 5, height = 7, outfit = 3, dye = 8, pants = 8})
add("Ruben", {profile = 2, hair = 2, color = 1, skin = 3, glasses = 2, brows = 2, chinHeight = 5,
    tilt = 5, spacing = 3, cheeks = 7, lips = 3, age = 2, fitness = 2, height = 3, outfit = 6, dye = 5})
add("Viola", {body = 2, profile = 3, skin = 6, eyes = 1, hair = 4, color = 7, age = 3, shape = 3,
    nose = 6, chin = 6, lips = 7, browHeight = 6, glasses = 4, height = 5, build = 7, outfit = 2, dye = 4})
add("Till", {hair = 9, age = 2, color = 3, beard = 5, eyes = 7, brows = 4, jaw = 6, chin = 8,
    shape = 8, spacing = 5, noseLength = 3, build = 8, fitness = 6, outfit = 4, dye = 6, pants = 4})
add("Lynn", {body = 2, profile = 2, skin = 2, hair = 11, color = 9, eyes = 5, brows = 3, shape = 6,
    cheeks = 3, tilt = 6, depth = 3, freckles = 2, height = 6, build = 4, outfit = 5, dye = 3, pants = 8})
add("Bela", {hair = 1, color = 5, eyes = 3, beard = 3, beardColor = 4, freckles = 5, shape = 3,
    cheeks = 6, ears = 5, nose = 4, width = 6, height = 4, build = 3, outfit = 1, dye = 7, pants = 3})
add("Juno", {body = 2, profile = 3, skin = 5, eyes = 1, hair = 2, color = 8, shape = 7, cheeks = 4,
    brows = 3, lips = 7, bones = 6, chinHeight = 3, height = 8, fitness = 6, outfit = 4, pants = 7})
add("Oskar", {hair = 7, color = 2, skin = 3, age = 2, eyes = 5, glasses = 3, beard = 6, brows = 4,
    shape = 4, jaw = 3, spacing = 3, corners = 3, chin = 4, height = 6, build = 4, outfit = 3})

add("Lenja", {body = 2, hair = 37, color = 3, eyes = 4, profile = 2, skin = 3, brows = 2,
    cheeks = 6, jaw = 4, height = 4, build = 6, hipWidth = 8, thighSize = 7, glutes = 8,
    fullness = 7, belly = 4, outfit = 1, pants = 4, dye = 2})
add("Ole", {hair = 25, color = 5, browHeight = 3, eyes = 6, beard = 4, brows = 2, age = 3,
    jaw = 6, cheeks = 7, height = 7, build = 8, fitness = 3, fullness = 9, belly = 9,
    armSize = 8, thighSize = 6, outfit = 4, dye = 5, pants = 5})
add("Malou", {body = 2, hair = 43, color = 1, skin = 5, eyes = 1, profile = 3, brows = 5,
    cheeks = 7, shape = 4, build = 8, fitness = 2, fullness = 9, belly = 7, hipWidth = 7,
    thighSize = 8, armSize = 7, glutes = 6, outfit = 3, pants = 7, dye = 4})
add("Cem", {hair = 48, color = 2, eyes = 3, skin = 4, beard = 2, profile = 2, brows = 4,
    jaw = 6, height = 6, build = 6, fitness = 7, armSize = 9, thighSize = 7,
    hipWidth = 4, belly = 3, outfit = 2, dye = 3, pants = 6})

-- Character creation also offers styled models. The shop only changes clothing.
for _, example in ipairs(require("games.linden.editor.roles.street")) do
    local choices = {outfit = 8, trousers = 8, socks = 4, shoes = 4}
    for key, value in pairs(example[2]) do choices[key] = value end
    for key, value in pairs(example[3]) do choices[key] = value end
    add(example[1], choices)
end

return Templates
