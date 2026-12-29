local fit = require("games.linden.character.accessories.mask_fit")
local Straps = require("games.linden.character.accessories.mask_straps")
local Panel = require("games.linden.character.accessories.mask_panel")
local cuts = require("games.linden.character.accessories.mask_patterns")
local Mesh = require("games.linden.character.accessories.mesh")
local Masks = require("games.linden.character.accessories.mask_layers")
local abs = math.abs

local shells = {
    [Masks.veil] = require("games.linden.character.accessories.mask_veil"),
    [Masks.theatre] = require("games.linden.character.accessories.mask_leaves"),
    [Masks.domino] = require("games.linden.character.accessories.kaizeug.domino"),
    [Masks.cage] = require("games.linden.character.accessories.kaizeug.cage"),
    [Masks.shield] = require("games.linden.character.accessories.kaizeug.shield"),
    [Masks.snorkel] = require("games.linden.character.accessories.kaizeug.snorkel"),
}

local colors = {
    [2] = {0x283344, 0x141d2e, 0x3c495e},
    [3] = {0x79c4d9, 0xe7f5ef, 0xc3e6e9},
    [4] = {0x9d303c, 0x651e30, 0xefbf86},
}

local function pleat(mesh, top, bottom, fabric, trim)
    local ridge = {}
    for i, p in ipairs(bottom) do
        local depth = 1 - abs(i-7)/7
        ridge[i] = {p[1], p[2]+2.5*depth, p[3]-3*depth}
    end
    mesh:strip(ridge, top, fabric)
    mesh:strip(bottom, ridge, trim)
end

local mask = Mesh.cached(function(mesh, look, far)
    local style = look.mask
    if shells[style] then
        shells[style](mesh, look, far)
        if mesh.geometry.smooth then mesh.geometry:smooth(45) end
        return
    end
    local rows, shape = fit(look)
    if cuts[style] then
        local panel = Panel.new(mesh, rows, shape, far)
        cuts[style](panel)
        if mesh.geometry.smooth then mesh.geometry:smooth(55) end
        return
    end
    local fabric, edge, trim = unpack(colors[style])
    local seam = {}
    for i, points in ipairs(rows) do
        seam[i] = points[7]
        if i > 1 then
            if style == 3 and not far and i >= 3 and i <= 5 then
                pleat(mesh, rows[i-1], points, fabric, trim)
            else
                mesh:strip(points, rows[i-1], i == #rows and edge or fabric)
            end
        end
    end
    if style == 4 then Straps.wrap(mesh, rows, shape.width, fabric, edge) end
    if far then return end
    Straps.bind(mesh, rows[1], 2.1, edge)
    Straps.bind(mesh, rows[#rows], 1.8, edge)
    if style == 4 then
        Straps.bind(mesh, rows[7], 1.6, trim)
        Straps.bind(mesh, rows[6], 1.2, trim)
    else
        if style == 2 then Straps.bind(mesh, seam, 1.15, trim) end
        for i = 2, #rows do
            for j = 1, 13, 12 do mesh:tube(rows[i][j], rows[i-1][j], 2, edge) end
        end
        Straps.loops(mesh, rows[1], rows[#rows], shape, edge)
    end
end)

-- Known shells ignore saved frames. Keep the nose, jaw and beekeeper's collar in their respective fits.
local function key(look, far)
    if shells[look.mask] then
        local nose = Masks.eyesOnly(look) or look.mask == Masks.snorkel
        local strap = look.mask == Masks.domino or Masks.harness(look)
        return string.char(look.body, look.mask, far and 1 or 0, look.profile, look.shape,
                           nose and look.depth or 0, nose and look.bridge or 0,
                           look.mask == Masks.cage and look.chinHeight or 0, Masks.highCollar(look) and 1 or 0,
                           strap and look.hair == 9 and 1 or 0)
    end
    return string.char(look.body, look.mask, far and 1 or 0, look.profile or 1, look.shape or 5,
                       look.cheeks or 5, look.bones or 4, look.jaw or 4, look.depth or 4,
                       look.bridge or 4, look.tip or 4, look.chin or 5, look.chinHeight or 4,
                       look.age or 1, look.lips or 5, look.glasses or 1, look.eyewear or 1,
                       look.nose or 5, look.noseLength or 4, look.ears or 4)
end

return function(renderer, pose, look, far)
    local female = look.body == 2
    local model = mask(look, key(look, far), far)
    renderer:attach(model, pose, "head", 0, female and 1.588 or 1.7, 0, 0, 0, 0)
end
