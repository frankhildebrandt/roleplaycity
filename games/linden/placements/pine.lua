local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local form, height = Species.pine, 12.4

-- Placed by hand, but drawn with the forest: it sways, fades between its levels and turns into a picture like every tree.
local function grow(item)
    local h, w = height * item.scale, height * item.scale * form.width
    return {
        kind = form.kind, species = form.name, vegetation = true, x = item.x, y = item.y, z = item.z, w = w, d = w, h = h,
        variant = form.first + math.floor(item.x * 13 + item.z * 17) % form.count, yaw = item.yaw,
    }
end

local trunk, crown = form.width * height, 2.2 * form.radius * height
return {
    grow = grow,
    draft = {{w = trunk, h = height, d = trunk}},
    bounds = {x = 0, y = height / 2, z = 0, w = crown, h = height, d = crown},
    -- The editor shows it at the pointer before it stands in the ground.
    sketch = function(g, scale) Trees.fir(g, 0, 0, 0, {variant = form.first, h = height * scale}, 0) end,
}
