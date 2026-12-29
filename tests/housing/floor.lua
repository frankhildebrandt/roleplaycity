local Game = require("games.linden")
local World = require("engine.world")
local Homes = require("games.linden.housing.homes")
local Furniture = require("games.linden.housing.furniture")
local world, peer = World.new(Game.layout), World.new(Game.layout)
local player = Game.spawn(1, "Nora")
local players = {player}
local counts = {backbord = 5, bernstein = 5, schilf = 7, weitblick = 10}
Game.prepare(world)
Game.prepare(peer)

local entrances = {}
for _, door in ipairs(world.objects.slidingDoors) do
    if door.home then
        local flat = assert(Homes.byId[door.home])
        local x, z = Homes.point(flat.site, flat.door.x, flat.door.z)
        assert(not entrances[flat] and (door.x-x)^2 + (door.z-z)^2 < 1e-10)
        entrances[flat] = door
    end
    if door.object.shape.id == "moewenhof_tuer" then world.open[door.id] = true end
end
Game.updateDoors(world, players, 2, Game.radius)

-- Walk the whole 10 cm grid from the hall, with all three positions in use at once.
local function walk(flat, piece)
    local grid, queue, seats, start, bed = {}, {}, {}
    local count, stride = 0, 1000
    for i = math.ceil(flat.left*10), math.floor(flat.right*10) do
        for j = math.ceil(flat.back*10), math.floor(flat.front*10) do
            local x, z = Homes.point(flat.site, i/10, j/10)
            if not world:blocked(x, z, Game.radius) then
                local index = i*stride+j
                grid[index] = {x = x, z = z}
                if (flat.door.x-i/10)^2 + (flat.door.z-j/10)^2 < .02 then start = index end
            end
        end
    end
    local function step(index)
        local point = grid[index]
        if not point then return end
        queue[#queue+1], grid[index] = index, nil
        player.x, player.z = point.x, point.z
        local verb, target = Game.interaction(world, player, players)
        if verb == "rest" then bed = true end
        if verb == "sit" and not seats[target] then
            assert(Game.action(world, player, players, "use") and player.seatObject == target.object)
            assert(Game.action(world, player, players, "use") and not player.standing)
            count, seats[target] = count+1, true
        end
    end
    step(assert(start))
    local head = 1
    while head <= #queue do
        local k = queue[head]
        step(k+1)
        step(k-1)
        step(k+stride)
        step(k-stride)
        head = head+1
    end
    local extra = (piece.id == "chair" or piece.id == "stool") and #flat.slots or 0
    assert(bed and not next(grid) and count == counts[flat.id]+extra, flat.id .. " " .. piece.id)
end

local total = #world.objects.all
for _, flat in ipairs(Homes) do
    assert(entrances[flat])
    for _, piece in ipairs(Furniture) do
        local items = {}
        for i in ipairs(flat.slots) do items[i] = piece.id end
        Furniture.apply(world, flat, items)
        for _, slot in ipairs(flat.slots) do
            local x, z = Homes.point(flat.site, slot.x, slot.z)
            assert(Homes.at(x, z) == flat and world:blocked(x, z, .01))
            assert(not peer:blocked(x, z, .42), flat.id .. " " .. slot.name)
        end
        walk(flat, piece)
        Furniture.apply(world, flat, {})
        assert(#world.dynamic.moved == 0 and #world.objects.all == total)
    end
end
print("PASS housing floor, four entrances, seven furniture sets, seats, beds and connected paths")
