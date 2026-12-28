local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Motion = require("games.linden.doors.motion")
local Objects = require("engine.world.objects")
local Homes = require("games.linden.placements.lotsenreihe")
local world = require("engine.world").new(Game.layout)
local objects, radius = world.objects, Game.radius
local player, guest = Game.spawn(1, "Mira"), Game.spawn(2, "Emil")
local players = {player}
Game.prepare(world)
Game.updateDoors(world, players, 0, radius)

local function use(verb, item)
    local action, selected = Game.interaction(world, player, players)
    assert(action == verb and selected == item, verb)
    assert(Game.action(world, player, players, "use"))
end

local function models()
    local count = 0
    for id, shape in pairs(objects.library) do
        if id:match("^lotsen_") then
            local levels = shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, id)
            for _, level in ipairs(levels) do assert(level.batches <= 5, id) end
            count = count+1
        end
    end
    assert(count == 31, count)
end

-- Measure in site space. Rotating a world-aligned bounding box back would include empty corners.
local function footprint(id)
    local site = Objects.new(48, function() return 7 end)
    Homes[id](site, {x = 0, z = 0})
    for _, item in ipairs(site.all) do
        local box = Objects.volume(item, item.shape.bounds)
        assert(math.abs(box.x)+box.rx <= 19 and box.z-box.rz >= -26 and box.z+box.rz <= 1.8, item.shape.id)
        assert(item.y >= 7 and item.y <= 10.321, item.shape.id)
    end
end

local function visit(id, expected, outdoors)
    footprint(id)
    local target = assert(Atlas.targets[id])
    for _, site in ipairs(objects.venues) do
        if site.target == target then
            local n, open = 0, 0
            site.lights({light = function(_, x, y, z, range, colour, power, exterior)
                assert(math.abs(site.x-x) <= site.rx and math.abs(site.z-z) <= site.rz)
                local height = y-world:height(x, z)
                assert(height > .6 and height < 3.32 and range > 0 and colour and power > 0)
                n, open = n+1, open+(exterior and 1 or 0)
            end})
            assert(n == expected and open == outdoors, id)
            return target
        end
    end
    error("Missing " .. id)
end

-- Follow the normal approach, including both off-centre arrival slots, and wait for the leaf to close.
local function cross(target, door, slot)
    local walker = Game.spawn(slot or 1, "Alva")
    local people = {[walker.id] = walker}
    if slot then
        assert(Game.action(world, walker, people, "travel:" .. target.id))
        assert(Game.location(world, walker) == target.name)
    else
        walker.x, walker.z = door.x+door.sin*2.15, door.z+door.cos*2.15
    end
    walker.move = {x = -door.sin, z = -door.cos}
    for _ = 1, 420 do
        Game.updateDoors(world, people, 1/60, radius)
        Game.step(world, walker, walker.move, 1/60)
        if (door.x-walker.x)*door.sin+(door.z-walker.z)*door.cos > 2.12 then break end
    end
    assert((door.x-walker.x)*door.sin+(door.z-walker.z)*door.cos > 2.12, target.id .. " passage")
    assert(world.open[door.id] and not world:blocked(door.x, door.z, radius))
    walker.move = nil
    Game.updateDoors(world, people, 3, radius)
    assert(not world.open[door.id] and world:blocked(door.x, door.z, radius))
end

local function slider(door)
    local function side(k)
        return {x = door.x+k*door.sin, y = door.y+1.6, z = door.z+k*door.cos}
    end
    local a, b = side(.74), side(-.74)
    assert(not world:blocked(a.x, a.z, radius) and not world:blocked(b.x, b.z, radius))
    assert(world:trace(a, b) < 1)
    player.x, player.z = a.x, a.z
    use("open", door)
    Game.updateDoors(world, players, Motion.opening/2, radius)
    local pose = assert(world.poses[door])
    assert(math.abs((pose.x-door.x)^2+(pose.z-door.z)^2-(door.travel*.5)^2) < .001)
    Game.updateDoors(world, players, 1, radius)
    assert(world:trace(a, b) == 1)
    world:move(player, b.x-a.x, b.z-a.z, radius)
    assert(math.abs(player.x-b.x)+math.abs(player.z-b.z) < .001)
    use("close", door)
    Game.updateDoors(world, players, 1, radius)
    assert(world:trace(a, b) < 1)
    use("open", door)
    Game.updateDoors(world, players, 1, radius)
end

-- Walk a ten-centimetre grid from the pavement to the deck, never leaving this house's plot.
local function walk(id, point, belongs, width, depth, entry, seats, beds)
    local stride, free, seen, queue, head = 2*width+3, {}, {}, {}, 1
    for j = -21, depth+54 do
        for i = -width, width do
            local p = point(i/10, -j/10)
            if not world:blocked(p.x, p.z, radius) then
                p.inside = j > 0 and j < depth
                free[j*stride+i] = p
            end
        end
    end
    local function step(index)
        local p = free[index]
        if not p then return end
        free[index], queue[#queue+1] = nil, index
        player.x, player.z = p.x, p.z
        local verb, item = Game.interaction(world, player, players)
        if seen[item] or (verb ~= "sit" and verb ~= "rest") or not belongs(item) then return end
        seen[item] = true
        use(verb, item)
        guest.x, guest.z = p.x, p.z
        assert(select(2, Game.interaction(world, guest, {player, guest})) ~= item)
        if verb == "sit" then
            assert(player.seatObject == item.object and math.cos(player.yaw-item.object.yaw) < -.999)
            use("stand")
            seats = seats-1
        else
            assert(player.state.bed == item.id and item.item.scale == 1)
            use("rest")
            beds = beds-1
        end
        assert(player.x == p.x and player.z == p.z)
    end
    step(-20*stride + math.floor(entry*10+.5))
    while head <= #queue do
        local index = queue[head]
        step(index-1)
        step(index+1)
        step(index-stride)
        step(index+stride)
        head = head+1
    end
    for _, p in pairs(free) do
        assert(not p.inside, ("%s isolated floor at %.2f, %.2f"):format(id, p.x, p.z))
    end
    assert(seats == 0 and beds == 0, ("%s missed %d seats and %d beds"):format(id, seats, beds))
end

-- Check both the furnished rooms and the appointments on top of them at the actual terrain height.
local function inventory(id, belongs, beds)
    local counts = {}
    local function count(name) return counts[name] or 0 end
    for _, item in ipairs(objects.all) do
        if belongs(item) then
            local name, lift = item.shape.id, item.y-world:height(item.x, item.z)
            assert(lift >= -.001 and lift < 3.321, id .. " height " .. name)
            if item.shape.seats then assert(lift < .02, id .. " seat level " .. name) end
            if name == "motel_kissen" or name == "motel_zierkissen" then assert(math.abs(lift-.597)<.001, id) end
            counts[name] = count(name)+1
        end
    end
    for _, name in ipairs({"motel_waschtisch", "motel_spiegel", "polizei_wc", "motel_dusche", "motel_handtuchhalter"}) do
        assert(count(name) == 1, id .. " missing " .. name)
    end
    assert(count("lotsen_kombuese")+count("lotsen_einbaukueche") == 1, id)
    assert(count("lotsen_dreier")+count("lichtflut_sofa") >= 1 and count("lotsen_fernseher") >= 1, id)
    assert(count("motel_einzelbett")+count("motel_doppelbett") == beds, id)
    local pillows = count("motel_einzelbett")+2*count("motel_doppelbett")
    assert(count("motel_kissen") == pillows and count("motel_zierkissen") == pillows, id)
    if beds == 2 then
        assert(count("lotsen_insel") == 1 and count("lotsen_wanne") == 1 and count("lotsen_segeldach") == 1, id)
    end
end

local function house(target, id, centre, span, length, seats, beds, window)
    local origin = target.origin
    local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
    local function point(x, z)
        return {x = origin.x+(centre+x)*c+z*s, z = origin.z-(centre+x)*s+z*c}
    end
    local function belongs(item)
        local x = (item.x-origin.x)*c-(item.z-origin.z)*s-centre
        local z = (item.x-origin.x)*s+(item.z-origin.z)*c
        return math.abs(x) < span/2 and z < 1.8 and z > -length-5.4
    end
    local function solid(x, z)
        local p = point(x, z)
        assert(world:blocked(p.x, p.z, radius), ("%s leak at %.2f, %.2f"):format(id, x, z))
    end
    for i = -span*5+1, span*5-1 do
        solid(i/10, -.13)
        solid(i/10, .13-length)
    end
    for j = 1, length*10-1 do
        solid(.13-span/2, -j/10)
        solid(span/2-.13, -j/10)
    end
    inventory(id, belongs, beds)
    local a, b = point(window, .29), point(window, -.47)
    a.y, b.y = world:height(a.x, a.z)+1.55, world:height(b.x, b.z)+1.55
    assert(world:trace(a, b) == 1, id .. " daylight")
    a.y, b.y = a.y-1.41, b.y-1.41
    assert(world:trace(a, b) < 1, id .. " sill")
    local entrances, sliders, entry = {}, 0
    for _, door in pairs(objects.entrances) do
        if belongs(door) then
            entrances[#entrances+1] = door
            if door.object then
                entry = (door.x-origin.x)*c-(door.z-origin.z)*s-centre
                if math.abs(entry+centre) < .001 then
                    cross(target, door, 1)
                    cross(target, door, 2)
                else
                    cross(target, door)
                end
            else
                cross(target, door)
            end
        end
    end
    for _, door in ipairs(objects.slidingDoors) do
        if belongs(door) then
            assert(door.object.shape.id == "lotsen_schiebetuer")
            slider(door)
            sliders = sliders+1
        end
    end
    assert(#entrances == 2 and entry and sliders == beds+1, id)
    for _, door in ipairs(entrances) do
        world.open[door.id] = true
        assert(Motion.advance(world, door, 1, {}, radius))
    end
    player = Game.spawn(1, "Mira")
    players = {player}
    walk(id, point, belongs, span*5, length*10, entry, seats, beds)
end

models()
local row = visit("lotsenreihe", 25, 6)
house(row, "Kutter", -8.4, 8, 10.6, 9, 1, -1.279)
house(row, "Boje", 0, 8.8, 11.6, 9, 1, 2.403)
house(row, "Brise", 9.2, 9.6, 13.2, 13, 1, -.314)
local twins = visit("zwillingshaus", 28, 4)
house(twins, "Fjord", -4.5, 13.8, 14.6, 24, 2, -2.536)
house(twins, "Sund", 9.3, 13.8, 15.6, 21, 2, 4.172)
print("Checked five homes, ten entrances, twelve sliders, seven beds, 76 seats and 53 lights")
