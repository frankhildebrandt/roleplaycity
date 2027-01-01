local Beds = require("games.linden.rest.beds")
local Furniture = require("games.linden.postures.furniture")
local Game = require("games.linden")
local Influence = require("games.linden.influence.catalog")
local Levels = require("games.linden.levels")
local Look = require("games.linden.character.look")
local Numbers = require("games.linden.aid.litter.numbers")
local Posture = require("games.linden.posture")
local Postures = require("games.linden.postures")
local Support = require("games.linden.postures.support")
local World = require("engine.world")
local Crossing = require("games.linden.character.animation.crossing")
local world = World.new(Game.layout)

-- Every number fits the symbol on the wire and leaves the three saved preferences alone.
local function catalogue()
    assert(#Crossing.styles == 3 and #Postures.seat >= 11 and #Postures.bed >= 8)
    for kind, range in pairs({seat = {4, 31}, bed = {32, 63}}) do
        for _, id in ipairs(Postures[kind]) do
            local pose, seen = Postures.catalog[id], {}
            assert(id >= range[1] and id <= range[2] and pose.support == kind and pose.label and pose.note)
            while id do
                assert(not seen[id] and Postures.catalog[id].support == kind, "Fallbacks run in a circle")
                seen[id], id = true, Postures.catalog[id].instead
            end
        end
    end
end

local function state(extra)
    local result = {floor = 0, mode = 1, wave = 0, sitting = false, look = Look.encode(Look.neutral())}
    for name, value in pairs(extra) do result[name] = value end
    return result
end

local function trip(extra)
    return Game.state.decode(Game.state.encode(state(extra)))
end

-- The bandage on the arm shares a symbol with the effect and has to get along with every pose and weapon.
local function bandaged()
    local places = {{}, {bed = Numbers.beds + 1}, {bed = Numbers.beds + 1, ragdoll = true}, {carry = Numbers.loads + 1}, {tend = 2}}
    for legs = 1, 3 do places[#places+1] = {sitting = true, car = 3, legPose = legs} end
    for _, kind in ipairs({"seat", "bed"}) do
        for _, id in ipairs(Postures[kind]) do
            places[#places+1] = {sitting = kind == "seat", bed = kind == "bed" and 7 or nil, pose = id}
        end
    end
    for _, place in ipairs(places) do
        for influence = 0, #Influence do
            for weapon = 0, 1 do
                local from = state(place)
                from.dressed, from.influence = true, influence > 0 and influence or nil
                from.weapon = weapon > 0 and weapon or nil
                local code = Posture.encode(from)
                assert(#code <= 14, "The bandage takes the symbol of the shackles")
                local copy = assert(Game.state.decode(Game.state.encode(from)))
                assert(copy.dressed and copy.influence == from.influence and copy.weapon == from.weapon)
                for _, name in ipairs({"pose", "bed", "carry", "tend", "car", "legPose", "ragdoll"}) do
                    local sent = from[name]
                    if name == "legPose" and sent == 1 then sent = nil end
                    assert(copy[name] == sent, name)
                end
                from.dressed = nil
                assert(not Game.state.decode(Game.state.encode(from)).dressed)
            end
        end
    end
end

local function codec()
    for _, id in ipairs(Postures.seat) do
        local copy = assert(trip({sitting = true, pose = id, legPose = 3, device = 1, influence = 2}))
        assert(copy.pose == id and copy.sitting and copy.device == 1 and copy.influence == 2 and not copy.legPose)
        assert(assert(trip({bed = 7, pose = id, legPose = 3})).legPose == 3, "A seat pose went to bed")
        assert(not trip({sitting = true, car = 3, pose = id}).pose and not trip({pose = id}).pose)
    end
    for _, id in ipairs(Postures.bed) do
        local copy = assert(trip({bed = 90, pose = id, duty = 2}))
        assert(copy.pose == id and copy.bed == 90 and copy.duty == 2 and not copy.sitting)
        assert(not trip({sitting = true, pose = id}).pose)
    end
    for pose = 2, 3 do assert(trip({sitting = true, legPose = pose}).legPose == pose) end
    bandaged()
    local symbols = require("games.linden.symbols")
    for id = 4, 63 do
        for _, place in ipairs({{sitting = true}, {bed = 7}, {bed = Numbers.beds + 1}, {}, {sitting = true, car = 2}}) do
            local code = Posture.encode({sitting = place.sitting, bed = place.bed, car = place.car, legPose = 2}):sub(2, -2)
            local pose = Postures.catalog[id]
            local right = pose and pose.support == Postures.kind(place)
            local read = Posture.read({sitting = place.sitting, wave = 0, floor = 0}, code .. symbols[id])
            assert((read ~= nil) == (right == true), "Accepted a pose that does not belong there")
        end
    end
end

-- Seats with a model name their measures. One without an entry would silently offer only the simplest poses.
local function furniture()
    local seen = {}
    for id, shape in pairs(world.objects.library) do
        assert(not shape.seats or #shape.seats == 0 or Furniture[id], "Measure the seat " .. id)
    end
    for _, item in ipairs(world.objects.all) do
        local shape = item.shape
        if shape.seats and #shape.seats > 0 then seen[shape.id] = seen[shape.id] or item end
    end
    return seen
end

local function offers(has)
    return {kind = "seat", has = has}
end

local function rules()
    local everything = offers({back = true, front = true, far = true, deep = true, long = true, wide = true, rail = true})
    for _, id in ipairs(Postures.seat) do assert(Postures.resolve(id, everything) == id) end
    local stool = offers({front = true, far = true})
    assert(Postures.resolve(4, stool) == 7 and Postures.resolve(11, stool) == 7 and Postures.resolve(12, stool) == 7)
    assert(Postures.resolve(10, stool) == 7 and Postures.resolve(8, stool) == 8 and Postures.resolve(13, stool) == 13)
    assert(Postures.resolve(5, offers({})) == 13 and not Postures.resolve(34, stool) and not Postures.resolve(4, nil))
    for _, id in ipairs({6, 8, 11, 12}) do
        assert(not Postures.fits(id, everything, true) and Postures.resolve(id, everything, true) == 7)
    end
end

-- Check the pieces the poses were made for, standing where they stand on the island.
local function places(seen)
    local function support(id)
        for _, item in ipairs(world.objects.all) do
            if item.shape.id == id then
                local cell = world.grid:at(item.x, item.z)
                for _, seat in ipairs(cell.seats) do
                    if seat.object == item then return Support.seat(world, seat.x, seat.z, seat.yaw), item end
                end
            end
        end
    end
    local stool = support("kneipe_barhocker")
    assert(not stool.has.back and not stool.has.deep and not stool.has.rail)
    local bench = support("bank")
    assert(bench.has.back and bench.has.deep and bench.has.rail and math.max(bench.left, bench.right) > 1.2)
    local sofa = support("moewenhof_sofa") or support("lichtflut_sofa")
    assert(sofa.has.deep and sofa.has.rail)
    local chair = support("bugholzstuhl")
    if chair then assert(chair.has.back and not chair.has.deep and not chair.has.rail) end
    assert(seen.kneipe_barhocker and seen.bank)
end

local function take(player, id)
    return Game.action(world, player, {player}, "pose:" .. id)
end

-- Sit down first, change as often as one likes, and get up from anything.
local function seated()
    local player = Game.spawn(1, "Nora")
    local seat
    world.grid:visit(-60, -60, 60, 60, function(cell)
        for _, one in ipairs(cell.seats) do seat = seat or one.form == "quay" and one end
    end)
    assert(seat, "No bench on the quay")
    player.x, player.z = seat.x - math.sin(seat.yaw) * 0.9, seat.z - math.cos(seat.yaw) * 0.9
    assert(not take(player, 7) and not player.state.pose, "Changed the pose on foot")
    local x, z = player.x, player.z
    for _, id in ipairs(Postures.seat) do
        assert(Game.action(world, player, {player}, "use") and player.state.sitting and not player.state.pose)
        assert(take(player, id) and player.state.pose, "Refused " .. id)
        assert(player.x == seat.x and player.z == seat.z and player.standing)
        assert(Postures.fits(player.state.pose, Postures.support(world, player)))
        assert(not take(player, 33) and not take(player, 99) and Postures.active(player.state))
        player.economy = player.economy or Game.spawn(2, "Emil").economy
        assert(Game.action(world, player, {player}, "emote:3") and player.state.pose, "A gesture ended the pose")
        player.state.wave, player.state.emote = 0, nil
        assert(Game.action(world, player, {player}, id % 2 == 0 and "use" or "cancel"))
        assert(not player.state.sitting and not player.state.pose and player.x == x and player.z == z)
    end
    assert(Game.action(world, player, {player}, "use") and take(player, 13) and take(player, 0) and not player.state.pose)
    assert(take(player, 7) and Game.action(world, player, {player}, "seat:3"))
    assert(player.state.legPose == 3 and not player.state.pose)
end

local function abed()
    local player = Game.spawn(1, "Nora")
    for _, model in ipairs({"motel_einzelbett", "krankenhaus_liege"}) do
        local bed
        for _, one in ipairs(Beds.list(world)) do
            if not bed and one.item.shape.id == model then bed = one end
        end
        local _, edge = require("tests.rest_access")(world, bed)
        player.state.floor = (require("tests.rest_access")(world, bed))
        for _, id in ipairs(Postures.bed) do
            player.x, player.z = bed:point(edge(0.12))
            local x, z = player.x, player.z
            assert(require("games.linden.rest").use(world, player, {player}) and player.state.bed == bed.id)
            assert(take(player, id) and (model == "krankenhaus_liege" or player.state.pose == id))
            assert(not take(player, 5))
            local record = Game.profile.encode(player)
            if record then assert(not record:find("linden8")) end
            assert(Game.action(world, player, {player}, "use") and not player.state.bed and not player.state.pose)
            assert(player.x == x and player.z == z)
        end
        local couch = Support.bed(bed)
        assert(model == "motel_einzelbett" or not Postures.resolve(34, couch) and Postures.resolve(39, couch) == 33)
    end
end

-- Every step of the quick key leads to something the furniture carries, and round again.
local function cycle()
    local support = offers({front = true, far = true, back = true})
    for direction = -1, 1, 2 do
        local now, seen = {sitting = true}, 0
        repeat
            now.pose = Postures.next(now, support, false, direction)
            assert(not now.pose or Postures.fits(now.pose, support))
            seen = seen + 1
        until not now.pose
        assert(seen == 9, "Skipped a pose: " .. seen)
    end
end

-- Others bump into stretched legs, walk past crossed ones and aim at the head where it is.
local function outline()
    local Occupants = require("engine.world.occupants")
    local function blocked(pose, ahead)
        local sitter = {x = 0, z = 0, yaw = 0, state = {sitting = true, pose = pose}}
        local walker = {x = -2, z = -ahead, yaw = 0, state = {}}
        local crowd = Occupants.new(0.32, Postures.feet)
        crowd:begin({sitter, walker}, function() return 0 end)
        return crowd:occupied(walker, 0, -ahead, 0)
    end
    local plain, far = 0, 0
    for ahead = 0, 2, 0.01 do
        plain, far = blocked(nil, ahead) and ahead or plain, blocked(4, ahead) and ahead or far
        assert(blocked(7, ahead) == blocked(nil, ahead))
    end
    assert(far > plain + 0.05 and not blocked(11, plain) and not blocked(12, plain))
    assert(Postures.measure({sitting = true, pose = 5}, "height") < 1.4)
    assert(Postures.measure({bed = 1, pose = 39}, "height") > 0.9)
    assert(not Postures.measure({sitting = true, car = 1, pose = 5}, "height") and not Postures.feet({}))
end

-- Nothing of a changed pose reaches the saved record.
local function saved()
    local player = Game.spawn(1, "Nora")
    local plain = Game.profile.encode(player)
    player.state.pose = 9
    assert(Game.profile.encode(player) == plain)
end

catalogue()
codec()
places(furniture())
rules()
seated()
abed()
cycle()
outline()
saved()
