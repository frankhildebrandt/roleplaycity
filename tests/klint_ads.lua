local Blades = require("games.linden.klint.houses.blades")
local frontage = require("games.linden.klint.homes.frontage")
local bounds = require("games.linden.klint.plan").bounds

-- The casing must sit above the glazing, below the next floor and beside the name.
local function checkBlade(b,p)
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    local x,z = (p.x-b.x)*c-(p.z-b.z)*s,(p.z-b.z)*c+(p.x-b.x)*s
    if b.homes then x = x-frontage(b.homes) end
    assert(x>4 and x<math.min(6.5,b.w/2)-0.25,p.shop.name)
    assert(z>b.d/2+1 and z<b.d/2+1.4,p.shop.name)
    local top = b.yaw and 2.885 or 2.95
    assert(p.y-0.525>top and p.y+0.525<4.1,p.shop.name)
end

-- Check the actual object bounds against the fence, its posts and the central gate.
local function checkFence(p,sites)
    for _,b in ipairs(sites) do
        local x = (p.x-b.x)*b.facing
        local back = (p.z-b.z)*b.facing-p.shape.bounds.d*p.scale/2
        if math.abs(back-(b.d/2-0.08))<0.002 and math.abs(x)<b.w/2 then
            local bay = (x+(b.w-0.3)/2-0.2)%1.9
            assert(math.abs(bay-0.95)+p.shape.bounds.w*p.scale/2<0.89)
            assert(math.abs(x)>3.5 and p.y+p.shape.bounds.h*p.scale<1.83)
            assert(math.cos(p.yaw)*b.facing>0.99)
            return
        end
    end
    error("Unattached poster at "..p.x..", "..p.z)
end

return function(world)
    local sites,shops = {},{}
    local blades,lights,posters,ends = 0,0,0,0
    local renderer = {light=function() lights=lights+1 end}
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        for _,b in ipairs(cell.houses) do
            if b.levels then sites[#sites+1]=b end
            if b.shop then shops[b.shop]=b end
        end
        if not cell.blades then return end
        for _,b in ipairs(cell.oldtown or {}) do
            if b.shop then shops[b.shop]=b end
        end
        for _,p in ipairs(cell.blades) do
            checkBlade(assert(shops[p.shop],p.shop.name),p)
            shops[p.shop] = nil
            blades = blades+1
        end
        local before = lights
        Blades.lights(renderer,cell,0)
        assert(lights==before)
        Blades.lights(renderer,cell,1)
    end)
    for _,p in ipairs(world.objects.all) do
        if p.shape.id:match("^klint_ad_") then
            assert(p.fixed and #p.shape.colliders==0)
            if p.scale==0.9 or p.z==12168 then
                assert(not world:blocked(p.x+math.sin(p.yaw),p.z+math.cos(p.yaw),0.35))
            end
            if p.scale==0.9 then
                checkFence(p,sites)
                posters = posters+1
            elseif p.z==12168 then
                assert(math.abs(math.sin(p.yaw))>0.99)
                ends = ends+1
            end
        end
    end
    assert(blades==7 and lights==4 and posters==8 and ends==2,table.concat({blades,lights,posters,ends},","))
end
