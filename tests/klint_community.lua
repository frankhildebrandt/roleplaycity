local Game = require("games.linden")
local Community = require("games.linden.klint.community")
local venue = require("games.linden.character.venues")
-- The changing rooms flank the aisle. Their doors sit at this distance from it.
local cabins = {
    ["27 Chain Street"]=4.92, ["3 Civic Avenue"]=3.42, ["35 Civic Avenue"]=3.42,
}
local sites = {
    {"35 East Cut Avenue",533,11869,6.6,-2.7,-19},
    {"31 Civic Avenue",917,11965,7.6,-2.7,-20},
    {"15 Blackwater Boulevard",571,12061,6.6,-2.7,-12},
    {"19 Chain Street",475,11773,2.6,-15.3,-15.3},
    {"21 Chain Street",533,11773,1.6,-13.3,-13.3},
    {"25 Chain Street",629,11773,5.6,-23.3,-23.3},
    {"15 Chain Street",245,11773,1.6,-15.3,-15.3},
    {"29 Civic Avenue",667,11965,2.6,-15.3,-15.3},
    {"27 Chain Street",667,11773,3.6,-15.3,-15.3},
    {"3 Civic Avenue",-200,11965,2.1,-15.3,-15.3},
    {"35 Civic Avenue",1016,11965,2.1,-15.3,-15.3},
    {"45 East Cut Avenue",952,11869,2.1,-13.3,-13.3},
    {"5 Blackwater Boulevard",-136,12061,2.1,-19.3,-19.3},
    {"19 Blackwater Boulevard",952,12061,2.1,-19.3,-19.3},
    {"23 Civic Avenue",533,11965,2.1,-13.3,-13.3},
}

-- Exercise the full facade, near interior and distant meshes without a graphics context.
local geometry = {}
function geometry:box(x,y,z,w,h,d) assert(w>0 and h>0 and d>0) end
function geometry:triangle() end
function geometry:tube(x,y,z,u,v,w,r,tip) assert(r>0 and tip>=0) end
function geometry:oval(x,y,z,rx,ry,rz) assert(rx>0 and ry>0 and rz>0) end
function geometry:joint() end
function geometry:plant() end
function geometry:still() end
function geometry:hem() end
function geometry:sheet() end
function geometry:flag() end
function geometry:vertexCount() return 0 end
function geometry:wallUV() end

local function visit(world,site)
    local address,x,z,side,rooms,aisle = unpack(site)
    local cell = world.grid:at(x,z)
    assert(cell.communityBlock and cell.communityBlock.address==address,address)
    for detail=0,3 do Community.draw(geometry,cell,detail) end
    local p = Game.spawn(1,"Robin")
    local players = {p}
    p.x,p.z,p.state.floor = x,z+2.8,0
    local function walk(u,v)
        world:move(p,x+u-p.x,z+v-p.z,Game.radius)
        assert(math.abs(p.x-x-u)+math.abs(p.z-z-v)<0.001,
            ("%s blocked at %.2f / %.2f toward %.2f / %.2f"):format(address,p.x-x,p.z-z,u,v))
    end
    local function blocked(u,v)
        return world:blocked(x+u,z+v,Game.radius)
    end
    local function entry(direction)
        walk(0,-direction*1.1)
        p.move = {x=0,z=direction}
        Game.updateDoors(world,players,0.8,Game.radius)
        p.move = nil
        assert(not blocked(0,0),address)
        walk(0,direction*2.8)
        Game.updateDoors(world,players,3,Game.radius)
        assert(blocked(0,0),address)
    end
    local function toggle(u,v,verb)
        local action,door = Game.interaction(world,p,players)
        assert(action==verb and door.x==x+u and door.z==z+v,address.." "..tostring(action))
        assert(Game.action(world,p,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        assert(blocked(u,v)==(verb=="close"))
    end
    local function sit(model,yaw)
        local verb,seat = Game.interaction(world,p,players)
        assert(verb=="sit" and (not model or seat.object.shape.id==model),address.." "..tostring(verb))
        if yaw then assert(seat.yaw==yaw) end
        assert(Game.action(world,p,players,"use") and p.state.sitting)
        assert(Game.action(world,p,players,"use") and not p.state.sitting)
    end
    local function visitRooms(w,v)
        walk(0,v)
        for s=-1,1,2 do
            local u = s*w
            walk(u-s,v)
            assert(blocked(u,v) and blocked(u,v+1.15))
            toggle(u,v,"open")
            walk(u+s*1.17,v)
            toggle(u,v,"close")
            if w==side then
                if s<0 then
                    walk(u-1.17,v+1.39)
                    walk(u-3.98,v+1.39)
                    sit("polizei_drehstuhl")
                    walk(u-1.17,v+1.39)
                else
                    walk(u+3.68,v)
                    sit("polizei_wc")
                end
                walk(u+s*1.17,v)
            end
            toggle(u,v,"open")
            walk(u-s,v)
            toggle(u,v,"close")
            walk(0,v)
        end
    end
    assert(blocked(0,0) and blocked(3,0))
    entry(-1)
    assert(math.abs(world:height(x,z-2)-0.02)<0.001)
    visitRooms(side,rooms)
    if address=="19 Chain Street" then visitRooms(3.92,-10.9) end
    if cabins[address] then visitRooms(cabins[address],-10.9) end
    if address=="15 Chain Street" then visitRooms(3.9,-11.1) end
    if address=="25 Chain Street" then
        for _,v in ipairs({-14.9,-18.7}) do visitRooms(7.6,v) end
    end
    if address=="23 Civic Avenue" then
        walk(0,-6.4)
        walk(4,-6.4)
        assert(require("games.linden.economy.places").at(world,p)=="tansy")
        walk(0,-6.4)
        walk(-3.2,-6.4)
        walk(-3.2,-5.99)
        sit("kneipe_barhocker")
        -- Staff reach the soda fountain and the shelves behind the prescription counter.
        walk(0,-5.99)
        walk(0,-9.1)
        walk(-5.9,-9.1)
        walk(-5.9,-3.4)
        walk(-5.9,-9.1)
        walk(0,-9.1)
        walk(2.05,-9.1)
        walk(2.05,-9.4)
        walk(7,-9.4)
        walk(2.05,-9.4)
        walk(0,-9.4)
    end
    if address=="35 East Cut Avenue" or address=="15 Blackwater Boulevard" then
        local v = address=="35 East Cut Avenue" and -9.16 or -8.37
        walk(0,v)
        walk(2.35,v)
        sit()
        walk(0,v)
    elseif address=="31 Civic Avenue" then
        -- Face the open vestibule when changing shoes.
        for s=-1,1,2 do
            for i=-1,1 do
                local u = s*5.15+i*0.88
                walk(u,-2.83)
                sit(nil,math.pi)
                walk(0,-2.83)
            end
        end
        walk(0,-6.41)
        for s=-1,1,2 do
            walk(s*10.1,-6.41)
            walk(s*10.1,-7.42)
            sit()
            walk(s*10.1,-6.41)
            walk(0,-6.41)
        end
    end
    walk(0,aisle)
    walk(0,-2.8)
    entry(1)
end

-- Clothes are sold on the shop floor and in the cabins, but not in the passage at the back.
-- The pawnshop and the clubhouses offer no clothes at all.
local function trade(store)
    local function service(x,z)
        return venue({x=store.origin.x+x,z=store.origin.z+z,state={floor=0}})
    end
    local name,site = service(0,-5)
    assert(name==store.service and site==(store.service and store),store.id)
    assert(service(0,-0.2)==nil and service(0,store.id=="corvane" and -23 or -15)==nil,store.id)
end

return function(world)
    for _,store in ipairs(require("games.linden.klint.community.stores")) do trade(store) end
    for _,site in ipairs(sites) do visit(world,site) end
end
