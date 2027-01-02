local Game = require("games.linden")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local Record = require("games.linden.economy.record")
local Cart = require("games.linden.economy.cart")
local Actions = require("games.linden.economy.actions")
local assortments = {}

local function offers(site)
    local products = {}
    for i,article in ipairs(site.stock) do
        local wallet,cart = Record.new(),{[article]=1}
        local before = wallet.bank
        assert(Actions.apply(wallet,site.id,Cart.order(site.id,cart,"bank"))=="bought",article)
        assert(wallet.bank==before-Cart.total(cart))
        products[i] = article
    end
    table.sort(products)
    local key = table.concat(products,",")
    assert(not assortments[key],site.name)
    assortments[key] = site.id
    assert(Actions.apply(Record.new(),site.id,"buy locker cash")=="unavailable")
end

-- Enter from the sales floor, close each sliding door from inside and try its seat.
return function(world,player,walk,site,counter)
    offers(site)
    assert(world:blocked(counter.x,counter.z,Game.radius))
    local players = {player}
    local z = -Rooms.seam-1.84
    walk(0,z)
    assert(Game.location(world,player)==site.name)
    local function visit(side,model,seat)
        local function use(verb,id)
            local action,item = Game.interaction(world,player,players)
            assert(action==verb and item.object.shape.id==id,site.id.." "..verb.." "..id)
            assert(Game.action(world,player,players,"use"))
            Game.updateDoors(world,players,0.8,Game.radius)
            if verb~="sit" then assert(world:blocked(item.x,item.z,Game.radius)==(verb=="close")) end
        end
        walk(side*0.67,z)
        use("open",model)
        walk(side*2.11,z)
        use("close",model)
        if side<0 then walk(-3.55,z)
        else
            walk(2.72,z)
            walk(2.72,z-1.3)
        end
        use("sit",seat)
        assert(player.state.sitting and Game.action(world,player,players,"use"))
        if side>0 then walk(2.72,z) end
        walk(side*2.11,z)
        use("open",model)
        walk(side*0.67,z)
        use("close",model)
        walk(0,z)
    end
    visit(-1,"klintshop_buerotuer","polizei_drehstuhl")
    visit(1,"klintshop_wctuer","polizei_wc")
    walk(0,-9)
end
