local Collision = require("engine.world.collision")
local Mesh = require("tests.nature_mesh")
local Plan = require("games.linden.klint.plan")
local Trees = require("games.linden.klint.trees")

-- Check the actual crowns and cached model keys at all three street distances.
local function crowns(cell,detail)
    local mesh = Mesh.new()
    function mesh:box() assert(not self.root) end
    Trees.draw(mesh,cell,detail)
    assert(#mesh.roots==#cell.streetTrees)
    for i,root in ipairs(mesh.roots) do
        local tree = cell.streetTrees[i]
        assert(root.key==1+tree.variant+detail*64 and root.crown>=2.08)
        assert(root.x==tree.x-cell.x and root.z==tree.z-cell.z and root.y==tree.y)
    end
end

return function(world)
    local bounds, districts, count = Plan.bounds, {}, 0
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        if not cell.streetTrees then return end
        for detail=0,2 do crowns(cell,detail) end
        for _,tree in ipairs(cell.streetTrees) do
            local x,z = tree.x,tree.z
            districts[Plan.district(x,z)] = true
            count = count+1
            assert(world:blocked(x,z,0.32))
            assert(math.abs(world.terrain.height(x,z)-tree.y)<0.05)
            for _,b in ipairs(cell.solids) do
                if b~=tree then assert(not Collision.overlaps(b,x,z,1)) end
            end
            if cell.style then
                local u,v = 24+(cell.x-x)*cell.sx,24+(cell.z-z)*cell.sz
                assert(math.max(u,v)>=15 and math.min(u,v)>6.5)
                if u<v then x=x-1.05*cell.sx else z=z-1.05*cell.sz end
                assert(not world:blocked(x,z,0.35))
            end
        end
    end)
    for _,name in ipairs({"Slate Row","Cinder Works","Ashbank","Spindle Yard","Mist Wharf",
                         "Crown Point","Gilt Terrace","Press Lane","Ironhook","The Breakers"}) do
        assert(districts[name],name)
    end
    print(("Klint · %d street trees"):format(count))
end
