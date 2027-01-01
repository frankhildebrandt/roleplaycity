-- Generated materials for painted geometry. Add one to a colour to give the surface its grain and relief.
-- The top byte holds 0x20 plus the layer in shaders/material_list.glsl.
local names = {
    "grass", "soil", "gravel", "sand", "rock", "asphalt", "concrete",
    "plaster", "brick", "roof", "planks", "bark", "leaves", "needles", "wear",
}
-- Panes mirror their surroundings. Lit ones show a warm room after dusk.
local Materials = {glass = 0x15000000, lit = 0x16000000}
-- The street shader adds wheel wear, repairs and rain to dark road surfaces.
Materials.road = 0x14000000
-- Outdoor masonry and road paint need the weathering pass even above the terrain mesh.
Materials.flags, Materials.pavers, Materials.chalk = 0x17000000, 0x1e000000, 0x1f000000
for i, name in ipairs(names) do Materials[name] = (0x1f + i) * 0x1000000 end

-- Weathered paint and salt-stained brick have their own surface response.
Materials.iron, Materials.salt = 0x3b000000, 0x3c000000
-- Cloth with a visible nap, see shaders/textile.glsl. Other cloth keeps the flat colour of wear.
Materials.wool, Materials.velvet = 0x12000000, 0x13000000
-- Clear lacquer over coloured paint, as on cars.
Materials.lacquer = 0x3d000000
-- Clear glass for thin boxes with a faint mirror image. White lets all light through, a darker grey tints the pane.
Materials.pane = 0x3e000000
-- The green-grey street side of building glass, see shaders/panes.glsl. Lay it over a clear pane with scenery/glazing.lua.
Materials.glazing = Materials.pane + 0xb6c9bf
-- Brake lamps and indicators, bright in sunlight and brighter than a tail light at night.
Materials.signal = 0x02000000
-- Dials and keys with a small lamp behind them. They stay readable at night without lighting the room.
Materials.backlit = 0x3f000000

-- Exterior walls use the same material recipe, plus runoff. Interior walls stay dry.
function Materials.exterior(color)
    return 0x10000000 + color
end

-- Both halves keep the pane's tint. The two tags give world.vs its local corners. Framed panes have tags of their own.
function Materials.window(color)
    if color < Materials.glass then return color, color + 0x02000000 end
    return color + 0x04000000, color + 0x06000000
end

-- The shader paints a frame as wide as the casing and two bars on this pane, see shaders/sashes.glsl. Other colours stay.
Materials.casing = 0.11
function Materials.framed(color)
    return color >= Materials.glass and color < 0x17000000 and color - 0x0b000000 or color
end

function Materials.isFramed(color)
    return color >= 0x0a000000 and color < 0x0e000000
end

function Materials.isPane(color)
    return (color >= Materials.glass and color < 0x17000000) or (color >= 0x19000000 and color < 0x1d000000)
        or Materials.isFramed(color)
end

-- Give every colour of a palette the same material.
function Materials.palette(material, colors)
    for key, color in pairs(colors) do
        colors[key] = type(color) == "table" and Materials.palette(material, color) or material + color
    end
    return colors
end

return Materials
