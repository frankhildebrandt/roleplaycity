local Objects = require("engine.world.objects")
local Collision = require("engine.world.collision")
local Furniture = {
    {id = "chair", name = "Lesesessel", model = "motel_sessel"},
    {id = "stool", name = "Polsterhocker", model = "krankenhaus_hocker"},
    {id = "table", name = "Blumentisch", model = "motel_beistelltisch", top = "krankenhaus_blumen", height = .557},
    {id = "music", name = "Plattenspieler", model = "motel_nachttisch", top = "moewenhof_plattenspieler", height = .57},
    {id = "plant", name = "Zimmerpflanze", model = "krankenhaus_gruenpflanze", scale = .78},
    {id = "guitar", name = "Gitarre", model = "ton_gitarre"},
    {id = "lamp", name = "Stehlampe", model = "moewenhof_stehlampe"},
}
Furniture.byId = {}
for _, piece in ipairs(Furniture) do Furniture.byId[piece.id] = piece end

-- Build a local mesh without adding anything to the island's shared placement index or prop IDs.
local function mesh(world, flat, slot, piece, model, lift)
    local site = world.objects:group(flat.site.origin)
    local item = site:preview(model, {
        x = slot.x, z = slot.z, yaw = slot.yaw, scale = piece.scale, lift = flat.site.floor + (lift or 0),
    })
    item.slot, item.piece, item.boxes = slot, piece.id, {}
    for i, shape in ipairs(item.shape.colliders) do item.boxes[i] = Objects.volume(item, shape) end
    local seat = item.shape.seats and item.shape.seats[1]
    if seat then item.seat = Objects.seat(item, seat) end
    return item
end

-- Keep untouched chairs by reference, including the seat of a player in a different slot.
function Furniture.apply(world, flat, items)
    local moved = world.dynamic.moved
    for index, slot in ipairs(flat.slots) do
        local id, present = items[index]
        for i = #moved, 1, -1 do
            local item = moved[i]
            if item.slot == slot then
                if item.piece == id then present = true else table.remove(moved, i) end
            end
        end
        if id and not present then
            local piece = Furniture.byId[id]
            moved[#moved+1] = mesh(world, flat, slot, piece, piece.model)
            if piece.top then moved[#moved+1] = mesh(world, flat, slot, piece, piece.top, piece.height) end
        end
    end
end

-- Protect occupied seats, walking bodies and reserved stand-up points even during an exchange.
function Furniture.clear(sim, flat, index, piece)
    local world, slot = sim.world, flat.slots[index]
    local box = piece and mesh(world, flat, slot, piece, piece.model).boxes[1]
    for _, player in pairs(sim.players) do
        if player.seatObject and player.seatObject.slot == slot then return false end
        if box and (player.state.floor or 0) == 0 then
            local state, spot = player.state, player.standing
            local radius = (state.ragdoll or state.bed) and .9 or state.sitting and .63 or sim.game.radius
            if Collision.overlaps(box, player.x, player.z, radius)
                or spot and Collision.overlaps(box, spot.x, spot.z, sim.game.radius) then return false end
        end
    end
    if not box then return true end
    if world.vehicles:blocked(box.x, box.z, math.sqrt(box.rx^2+box.rz^2)) then return false end
    return not world.dynamic:visit(box.x-box.rx, box.z-box.rz, box.x+box.rx, box.z+box.rz, function(other)
        return other.object.slot ~= slot and other.y < box.y+box.h and other.y+other.h > box.y
    end)
end

return Furniture
