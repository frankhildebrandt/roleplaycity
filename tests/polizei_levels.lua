-- Real 60 Hz movement from the forecourt to the top floor, including both landings.
local Game = require("games.linden")
local Pace = require("tests.pace")
local Levels = require("games.linden.levels")
local Floors = require("games.linden.placements.polizei.etagen")
local Walk = require("tests.polizei_walk")
local Conference = require("tests.polizei_conference")
local Test = {}

local function ground(world, player)
    return Levels.view(world, player.state.floor):height(player.x, player.z)
end

local function route(world, site, player, run)
    return function(x, depth, floor)
        local tx = site.x + x*site.c - depth*site.s
        local tz = site.z - x*site.s - depth*site.c
        for _ = 1, Pace.ticks(tx-player.x, tz-player.z, run) do
            local dx, dz = tx - player.x, tz - player.z
            local distance = math.sqrt(dx*dx + dz*dz)
            if distance < 1e-5 then break end
            local divisor = math.max(distance, (run and Pace.run or Pace.walk)/60)
            local before = ground(world, player)
            Game.step(world, player, {x = dx/divisor, z = dz/divisor, run = run}, 1/60)
            local after = ground(world, player)
            assert(math.abs(after-before) < .09, "Step discontinuity")
            assert(player.speed > .0001, ("Blocked going to %.2f / %.2f at %.3f m"):format(x, depth, after))
        end
        assert(math.abs(player.x-tx) + math.abs(player.z-tz) < .001)
        assert(player.state.floor == floor, "Wrong storey")
        local state = Game.state.decode(Game.state.encode(player.state))
        assert(state.floor == floor and state.look == player.state.look)
    end
end

function Test.stairs(world, site, run, visitor)
    local p = visitor or Game.spawn(1, "Nora")
    if not visitor then p.x, p.z = site.x + 2.5*site.s, site.z + 2.5*site.c end
    local go = route(world, site, p, run)
    go(0, .92, 0)
    go(-5.18, .92, 0)
    local base = ground(world, p)
    for i = 0, 1 do
        go(-5.18, 5.18, 3+i)
        assert(math.abs(ground(world, p) - base - (i+.5)*Floors.pitch) < .001)
        go(-6.90, 5.18, 3+i)
        go(-6.90, .92, i+1)
        go(-3.13, .92, i+1)
        assert(math.abs(ground(world, p) - base - (i+1)*Floors.pitch) < .001)
        if i == 0 then go(-5.18, .92, 1) end
    end
    for i = 1, 0, -1 do
        go(-6.90, .92, i+1)
        go(-6.90, 5.18, 3+i)
        go(-5.18, 5.18, 3+i)
        go(-5.18, .92, i)
    end
    go(0, .92, 0)
    go(0, -2.5, 0)
    assert(ground(world, p) == base)
end

local function checkVoice(world, inside, outer, mode)
    assert(inside.state.mode == mode)
    local distance = math.sqrt((inside.x - outer.x)^2 + (inside.z - outer.z)^2)
    local audible = distance < Game.voice.modes[mode].range
    assert((Game.voice.gain(world, inside, outer) > 0) == audible)
    assert((Game.voice.gain(world, outer, inside) > 0) == audible)
end

local function washrooms(world, site)
    local outer, inside = Game.spawn(1, "Nora"), Game.spawn(2, "Emil")
    local actors = {outer, inside}
    local staff = Levels.view(world, 1)
    for i = 5, 6 do
        local gate = world.objects.polizeiDoors[i]
        assert(gate.floor == 1 and gate.object.shape.id == "polizei_wc_tuer")
        outer.state.floor, inside.state.floor = 1, 0
        outer.x, outer.z = gate.x + gate.sin*.84, gate.z + gate.cos*.84
        inside.x, inside.z = gate.x, gate.z
        assert(Game.interaction(world, outer, actors) == "open")
        assert(Game.action(world, outer, actors, "use") and world.open[gate.id])
        assert(Game.action(world, outer, actors, "use") and not world.open[gate.id])
        inside.state.floor = 1
        assert(staff:blocked(gate.x, gate.z, Game.radius))
        assert(Game.action(world, outer, actors, "use") and world.open[gate.id])
        assert(not Game.action(world, outer, actors, "use") and world.open[gate.id])
        inside.x, inside.z = gate.x - gate.sin*.94, gate.z - gate.cos*.94
        assert(Game.action(world, inside, actors, "use") and not world.open[gate.id])
        local x = 3.425 + (i-5)*2.71
        Walk.to(staff, site, inside, x, -1.571)
        for mode in ipairs(Game.voice.modes) do
            inside.state.mode, outer.state.mode = mode, mode
            checkVoice(world, inside, outer, mode)
            assert(Game.action(world, inside, actors, "use") and inside.state.sitting)
            assert(not world.open[gate.id])
            checkVoice(world, inside, outer, mode)
            assert(Game.action(world, inside, actors, "use") and not inside.state.sitting)
            checkVoice(world, inside, outer, mode)
        end
        Walk.to(staff, site, inside, x+.915, -3.4)
        assert(Game.action(world, inside, actors, "use") and world.open[gate.id])
        Walk.door(staff, site, x+.915, -4.08, 1.2, 2.42)
    end
end

local function openings(staff, top, site)
    local function side(view, x, depth, width)
        local frame = view.objects:group({x = site.x + x*site.c - depth*site.s,
            z = site.z - x*site.s - depth*site.c, yaw = math.deg(site.yaw) + 90})
        Walk.door(view, frame, 0, 0, width, 2.42)
    end
    for floor, view in ipairs({staff, top}) do
        Walk.perimeter(view, site, {half = 8, depth = 11.2, shell = "floor " .. floor})
    end
    Walk.door(staff, site, -3.10, -6.05, 1.54, 2.42)
    Walk.door(staff, site, 1.74, -6.05, 1.74, 2.42)
    side(staff, -2.18, 2.34, 1.43)
    Walk.door(top, site, -3.27, -6.05, 1.51, 2.42)
    side(top, -2.25, 2.76, 1.62)
end

function Test.rooms(world, site)
    local staff, top = Levels.view(world, 1), Levels.view(world, 2)
    openings(staff, top, site)
    local interactive = world.objects.polizeiDoors
    if interactive then
        Walk.seats(staff, Walk.from(staff, site, -3.13, nil, true), 8, Game, 1)
        washrooms(world, site)
    end
    local queue = Walk.from(staff, site, -3.13, nil, true)
    Walk.seats(staff, queue, 10, interactive and Game or nil, 1)
    local lockers = 0
    for _, item in ipairs(world.objects.all) do
        local lift = item.y - world:height(item.x, item.z)
        if item.shape.id == "polizei_deckenlicht" and lift > Floors.pitch then
            local cap = lift % Floors.pitch + item.shape.bounds.h
            assert(math.abs(cap - 3.68) < .001, "Pendant light does not touch ceiling")
        end
        if math.abs(lift - Floors.pitch) < .001 then
            if item.shape.id == "polizei_schliessfach" then
                lockers = lockers + 1
                Walk.access(queue, item, .82)
            elseif item.shape.id == "polizei_schalter" then
                Walk.access(queue, item, .91)
                Walk.access(queue, item, -.91)
            elseif item.shape.id == "polizei_kuechenblock" or item.shape.id == "polizei_waffenschrank" then
                Walk.access(queue, item, .81)
            end
        end
    end
    assert(lockers == 15)
    Walk.seats(top, Walk.from(top, site, -3.13, nil, true), 17, interactive and Game or nil, 2)
    if interactive then
        Conference.test(world, site)
        for i = 5, 6 do assert(world:toggle(interactive[i], {}, Game.radius)) end
    end
end

return Test
