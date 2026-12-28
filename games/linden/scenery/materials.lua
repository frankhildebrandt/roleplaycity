-- Generated materials for painted geometry. Add one to a colour to give the surface its grain and relief.
-- The top byte holds 0x20 plus the layer in shaders/material_list.glsl.
local names = {
    "grass", "soil", "gravel", "sand", "rock", "asphalt", "concrete",
    "plaster", "brick", "roof", "planks", "bark", "leaves", "needles",
}
-- Panes mirror their surroundings. Lit ones show a warm room after dusk.
local Materials = {glass = 0x15000000, lit = 0x16000000}
for i, name in ipairs(names) do Materials[name] = (0x1f + i) * 0x1000000 end

-- Both halves keep the pane's tint. The two tags give world.vs its local corners.
function Materials.window(color)
    return color + 0x04000000, color + 0x06000000
end

function Materials.isPane(color)
    return (color >= Materials.glass and color < 0x17000000) or (color >= 0x19000000 and color < 0x1d000000)
end

-- Give every colour of a palette the same material.
function Materials.palette(material, colors)
    for key, color in pairs(colors) do
        colors[key] = type(color) == "table" and Materials.palette(material, color) or material + color
    end
    return colors
end

return Materials
