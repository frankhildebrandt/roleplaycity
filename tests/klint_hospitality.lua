local Game = require("games.linden")
local Sites = require("games.linden.klint.hospitality.sites")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local Interior = require("games.linden.klint.hospitality.interior")
local seats = {
    pier={2,-2,"bugholzstuhl"}, lowell={-2,-2.14,"kneipe_barhocker"},
    sideb={2.5,-2.12,"kneipe_barhocker"}, ninth={-2.85,-1.28,"restaurant_stuhl"},
    cutler={2,-2.14,"bugholzstuhl"}, blue={2.78,-1.45,"restaurant_stuhl"},
    moon={-1.93,-2.23,"kneipe_barhocker"},
}

-- Lowell shares its lighting cells with Ruby Rooms. Keep the other six circuits unchanged.
local function lighting(p)
    for power=0,1 do
        local lamps,inside,outside = {},0,0
        function lamps:light(x,y,z,r,color,level,open)
            assert(r>0 and level>0)
            if (x-p.x)*p.s+(z-p.z)*p.c>0 then
                assert(open and color==p.light and level==1.5,p.name)
                outside=outside+1
            else
                assert(open==(p.id~="lowell"),p.name)
                inside=inside+1
            end
        end
        Interior.lights(lamps,p,power)
        assert(inside==7 and outside==power,p.name)
    end
end

-- The leaves end just above the pavement, whatever its height at the house.
local function threshold(world,p)
    local pavement = world:height(Sites.point(p,0,0.17))
    for _,door in ipairs(world.objects.klintDoors) do
        if door.id==p.door then return assert(math.abs(door.y-pavement)<0.02,p.name.." threshold") end
    end
    error(p.name.." has no entrance")
end

-- Approach from the street, sit down and operate the two service rooms from both sides.
local function visit(world,p)
    lighting(p)
    threshold(world,p)
    local player = Game.spawn(1,"Nora")
    local players = {player}
    local function blocked(u,v)
        local x,z = Sites.point(p,u,v)
        return world:blocked(x,z,Game.radius)
    end
    local function walk(u,v)
        local x,z = Sites.point(p,u,v)
        world:move(player,x-player.x,z-player.z,Game.radius)
        assert(math.abs(player.x-x)+math.abs(player.z-z)<0.001,p.name.." blocked at "..u.." / "..v)
    end
    local function cross(s)
        player.move = {x=p.s*s,z=p.c*s}
        Game.updateDoors(world,players,0.5,Game.radius)
        assert(world.open[p.door] and not blocked(0,0.17),p.name)
        player.move = nil
    end
    local function use(verb,id)
        local action,item = Game.interaction(world,player,players)
        assert(action==verb and item.object.shape.id==id,p.name.." "..verb.." "..id)
        assert(Game.action(world,player,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        if verb=="sit" then
            assert(player.state.sitting and Game.action(world,player,players,"use"))
            assert(not player.state.sitting)
        else
            assert(world:blocked(item.x,item.z,Game.radius)==(verb=="close"))
        end
    end
    assert(blocked(0,0.17) and blocked(-4,0) and blocked(4,0) and blocked(0,-Rooms.back),p.name)
    if p.id=="sideb" then
        player.x,player.z = 303,11889
        walk(11,2)
        walk(0,2)
    else player.x,player.z = Sites.point(p,0,1.8) end
    assert(not world:blocked(player.x,player.z,Game.radius),p.name)
    walk(0,1.05)
    cross(-1)
    local seat = seats[p.id]
    walk(0,seat[2])
    assert(Game.location(world,player)==p.name,p.name)
    walk(seat[1],seat[2])
    use("sit",seat[3])
    walk(0,seat[2])
    local z = -Rooms.seam-1.84
    walk(0,z)
    assert(Game.location(world,player)==p.name,p.name)
    for s=-1,1,2 do
        local door = s<0 and "klintshop_buerotuer" or "klintshop_wctuer"
        walk(s*0.67,z)
        use("open",door)
        walk(s*2.11,z)
        use("close",door)
        if s<0 then
            walk(-3.55,z)
            use("sit","polizei_drehstuhl")
        else
            walk(2.72,z)
            walk(2.72,z-1.3)
            use("sit","polizei_wc")
            walk(2.72,z)
        end
        walk(s*2.11,z)
        use("open",door)
        walk(s*0.67,z)
        use("close",door)
        walk(0,z)
    end
    walk(0,-0.87)
    cross(1)
    walk(0,1.8)
    Game.updateDoors(world,players,3,Game.radius)
    assert(blocked(0,0.17),p.name)
end

return function(world)
    assert(#Sites==7)
    for _,p in ipairs(Sites) do visit(world,p) end
    print("Klint · 7 furnished venues with guest seating, office and WC")
end
