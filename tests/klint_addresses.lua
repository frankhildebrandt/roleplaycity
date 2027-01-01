local Plan = require("games.linden.klint.plan")
local Addresses = require("games.linden.klint.houses.addresses")
local dressing = require("games.linden.klint.oldtown.dressing")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local design = require("games.linden.klint.oldtown.design")
local brands = {["Ashvault"]=true,["Hotel Orwyn"]=true,Twinroll=true,Frostpin=true,["Rookfold Press"]=true}

-- Exercise every decoration without opening a graphics window.
local geometry = {}
function geometry:box(x,y,z,w,h,d)
    assert(w>0 and h>0 and d>0)
end
function geometry:triangle() end
function geometry:tube() end
function geometry:oval() end
function geometry:plant() assert(not self.root) self.root = true end
function geometry:still() assert(self.root) self.root = false end
function geometry:joint() end
function geometry:hem() end
function geometry:sheet() end
function geometry:flag() end
function geometry:vertexCount() return 0 end

return function(world)
    local grid,rows,seen = 0,0,{}
    local function register(b)
        assert(b.address and not seen[b.address],b.address)
        seen[b.address] = b
    end
    local bounds = Plan.bounds
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        for _,b in ipairs(cell.houses) do
            if b.shop or b.store or b.levels then
                assert(not b.frontage)
            else
                register(b)
                grid = grid+1
                local p = assert(b.frontage,b.address)
                if p.brand then
                    assert(brands[p.brand] and p.sign and p.sign.z>b.d/2,p.brand)
                    brands[p.brand] = nil
                end
                for detail=0,1 do Addresses.draw(Kit.new(geometry,b,detail),b) end
            end
        end
        for _,b in ipairs(cell.oldtown or {}) do
            register(b)
            if b.design and b.design.accent then
                assert(not (b.home or b.shop or b.shed))
                local _,profile = design(b)
                dressing(Frame.new(geometry,cell,b,0),b,profile)
                rows = rows+1
            end
        end
    end)
    assert(not next(brands))
    for _,name in ipairs({"china","italy","ireland","mexico","east","moscow"}) do
        for address in pairs(require("games.linden.klint.quarters."..name)) do
            local b = assert(seen[address],address)
            -- Casa del Sol draws its own neighbourhood mural on the replacement facade.
            assert(not b.rebuilt or b.homes or address=="1 Chain Street",address)
        end
    end
    grid = grid+#require("games.linden.klint.stores")
    assert(grid==324 and rows==894,("%d grid houses, %d old-town houses"):format(grid,rows))
end
