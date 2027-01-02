local Leaf = require("games.linden.doors.leaf")
local Leaves = require("games.linden.klint.homes.leaves")
local Materials = require("games.linden.scenery.materials")
local clear = Materials.pane + 0xf2f6f4
local solid = {privacy = true, ebony = true}
local Doors = {}
local palettes = {
    lift = {0x283238, 0x9ba5a8, 0xb9a17c},
    privacy = {0x253c3c, 0x345551, 0xb9b6a8},
    ebony = {0x1b1a20, Materials.lacquer+0x25222a, 0xc9764a},
    quay = {0x173e39, 0x296556, 0xe9b86c},
    crown = {0x283333, Materials.planks+0x7d4631, 0xb1905d},
    oak = {0x553229, 0x8c5340, 0xe4b263},
    blue = {0x21384e, 0x345672, 0xe9b86c},
    steel = {0x344c55, 0x697f82, 0xd1d8d5},
    clinic = {0x163f4b, 0x497380, 0xc2ded5},
    staff = {0x5b2a22, 0xa3473a, 0xd8cdb8},
}

palettes.entry = {0x172b3b,0x1d3947,0xc9a86b}
palettes.gate, palettes.bars = palettes.steel, palettes.steel

local function handle(g, x, side, brass)
    local z = side * 0.146
    for _, y in ipairs({1.02, 1.36}) do
        g:tube(x, y, side * 0.054, x, y, side * 0.112, 0.046, 0.046, 10, 0x2a3736)
        g:tube(x, y, side * 0.108, x, y, z, 0.023, 0.023, 10, brass)
    end
    g:tube(x, 0.993, z, x, 1.387, z, 0.022, 0.022, 12, brass)
    g:tube(x, 0.867, side * 0.064, x, 0.867, side * 0.094, 0.031, 0.031, 10, brass)
    g:box(x, 0.867, side * 0.096, 0.022, 0.005, 0.006, 0x212424)
end

-- Use the same frame for clear panes and opaque washroom panels.
local function glazing(g, w, bottom, h, rail, infill)
    local top, half = h - 0.112, w/2 - 0.046
    g:box(0, bottom/2, 0, w, bottom, 0.108, rail)
    g:box(0, h - 0.056, 0, w, 0.112, 0.108, rail)
    for _, side in ipairs({-1, 1}) do g:box(side * half, (bottom + top)/2, 0, 0.092, top - bottom, 0.108, rail) end
    g:box(0, (bottom + top)/2, 0, w - 0.184, top - bottom, 0.012, infill)
end

local function band(g, w, y, height, depth, color)
    g:box(0, y, 0, w, height, depth, color)
end

-- Keep both faces finished. The right panel uses the same joinery reflected about the doorway.
local function panel(door, leaf)
    local g = Geometry.new()
    if door.home and door.style ~= "lift" then
        Leaves.draw(g, door.style, leaf.box.w, leaf.box.h, door.tint, leaf.side, door.swing == 0)
        g:upload()
        return g
    end
    local rail, paint, metal = unpack(palettes[door.style])
    local opaque = solid[door.style]
    local w, h = leaf.box.w - (opaque and 0 or 0.012), leaf.box.h
    local edge = -leaf.side * (w / 2 - 0.072)
    local shop = door.quay and leaf.side < 0
    local bottom = door.swing == 0 and 0.22 or 0.72
    if door.style=="crown" then
        band(g,w,h/2,h,0.112,paint)
        for _,side in ipairs({-1,1}) do
            local x = w/2-0.14
            for _,y in ipairs({0.52,2.01}) do g:box(x,y,side*0.085,0.044,0.053,0.08,metal) end
            g:box(x,1.265,side*0.133,0.044,1.69,0.076,metal)
        end
        g:upload()
        return g
    end
    if door.style=="lift" then
        local face = Materials.lacquer+paint
        band(g,w,h/2,h,0.101,face)
        for _,s in ipairs({-1,1}) do
            g:box(s*(w/2-0.017),h/2,0,0.033,h,0.11,rail)
            g:box(s*(w/2-0.061),h/2,0,0.012,h,0.108,Materials.lacquer+metal)
        end
        band(g,w,0.07,0.14,0.113,rail)
        band(g,w,0.151,0.012,0.113,metal)
        g:upload()
        return g
    end
    if door.style=="gate" or door.style=="bars" then
        local count = math.ceil(w/0.125)
        for i=0,count do g:box((i/count-0.5)*(w-0.044),h/2,0,0.041,h,0.064,rail) end
        for _,y in ipairs({0.07,1.04,h-0.07}) do g:box(0,y,0,w,0.115,0.088,rail) end
        if door.style=="gate" then band(g,w,1.14,0.075,0.096,0xe8b354) end
        g:upload()
        return g
    end
    glazing(g, w, bottom, h, rail, opaque and paint or door.tint or door.style == "entry" and Materials.glazing or clear)
    if door.style == "clinic" then
        band(g, w - 0.18, 1.266, 0.2, 0.024, metal)
        for _, y in ipairs({1.101, 1.426}) do band(g, w - 0.18, y, 0.024, 0.024, 0xf3e7d2) end
    else
        band(g, w - 0.18, h - 0.59, 0.046, 0.096, rail)
    end
    if shop then
        band(g, 0.688, 1.81, 0.274, 0.175, metal)
        band(g, 0.659, 1.81, 0.246, 0.192, 0x233d39)
    end
    for _, side in ipairs({-1, 1}) do
        g:box(0, bottom - 0.035, side * 0.061, w - 0.16, 0.031, 0.026, paint)
        if bottom > 0.3 then
            g:box(0, 0.405, side * 0.055, w - 0.181, 0.43, 0.018, paint)
            g:box(0, 0.405, side * 0.065, w - 0.239, 0.366, 0.018, rail)
            g:box(0, 0.405, side * 0.076, w - 0.281, 0.324, 0.012, paint)
        end
        g:box(0, 0.075, side * 0.058, w - 0.04, 0.081, 0.016, metal)
        handle(g, edge, side, door.style == "clinic" and 0xe9b86c or metal)
    end
    if door.swing ~= 0 then
        local x = leaf.side * leaf.box.w/2
        for _, y in ipairs({0.304, h/2, h - 0.304}) do
            g:tube(x, y - 0.091, 0, x, y + 0.091, 0, 0.025, 0.025, 10, metal)
        end
    end
    g:upload()
    return g
end

-- Build a pair once per doorway design, independent of streamed tiles.
function Doors.new()
    return {}
end

-- Fit the narrow pub exit to its wider masonry opening and hang sliding panels under a rail.
function Doors.frames(g, cell)
    for _, door in ipairs(cell.doors) do
        local x, z = door.x - cell.x, door.z - cell.z
        if door.jamb then
            for _, side in ipairs({-1, 1}) do
                local u = side * (door.w + door.jamb)/2
                g:box(x + door.cos*u, door.y + door.h/2, z - door.sin*u,
                    door.jamb, door.h + 0.03, 0.182, 0x13423b, door.yaw)
            end
        elseif door.swing == 0 and not door.framed then
            local width = door.single and door.w or door.w*2
            g:box(x, door.y + door.h + 0.055, z, width + 0.09, 0.108, 0.172,
                palettes[door.style][1], door.yaw)
        end
    end
end

local function position(world, leaf)
    local pose = world.poses and world.poses[leaf.box]
    return pose or Leaf.pose(leaf, world.open[leaf.box.id] and 1 or 0, {})
end

-- The jamb owns the collision and animation. Draw both faces from the same paired poses.
local function slidingPanels(renderer, meshes, door, world)
    local pair = meshes[door.panel]
    if not pair then
        pair = {model = StaticModel.new("assets/objects/" .. door.panel .. "/model.glb"), stream = {}}
        meshes[door.panel] = pair
    end
    local stream = pair.stream
    for i, leaf in ipairs(door.leaves) do
        local p, at = position(world, leaf), (i-1)*5
        stream[at+1], stream[at+2], stream[at+3] = p.x, leaf.box.y, p.z
        stream[at+4], stream[at+5] = p.yaw + (leaf.side == 1 and math.pi or 0), 1
    end
    renderer:objects(pair.model, 0, stream)
end

function Doors.draw(renderer, meshes, door, world, interior)
    if (door.hotel or door.home and not door.outer) and not (interior and interior:shows(door)) then return end
    if door.panel then return slidingPanels(renderer, meshes, door, world) end
    local key = door.style .. door.w .. "/" .. door.h .. "/" .. (door.tint or clear) .. (door.home and door.leaves[1].side .. (door.swing == 0 and "s" or "") or "")
    local pair = meshes[key] or {}
    meshes[key] = pair
    for i, leaf in ipairs(door.leaves) do
        pair[i] = pair[i] or panel(door, leaf)
        local p = position(world, leaf)
        renderer:draw(pair[i], p.x, leaf.box.y, p.z, p.yaw, 0, 0)
    end
end

function Doors.label(fonts, shop, world, color)
    local p = position(world, shop.door.leaves[1])
    for _, side in ipairs({-1, 1}) do
        fonts.bold:sign(shop.plaque, p.x + side * p.sin * 0.104, shop.door.y + 1.81,
            p.z + side * p.cos * 0.104, 0.122, p.yaw + (side < 0 and math.pi or 0), color, 0.066)
    end
end

return Doors
