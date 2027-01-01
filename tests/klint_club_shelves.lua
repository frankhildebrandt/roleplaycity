-- Check the actual placements against the widest profile of each glass or bottle across all three LODs.
if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Objects = require("engine.world.objects")
local radii = {
    kneipe_kaigold=0.04,kneipe_roter_priel=0.04,shop_wasser=0.049,kneipe_wasserglas=0.045,restaurant_glas=0.046,
}

-- Only the transparent walls of tumblers and goblets need a second batch. L2 can omit the wall.
local function measure(cost,id,levels,count)
    assert(#levels==3,id)
    local glass = id=="kneipe_wasserglas" or id=="restaurant_glas"
    local batches = glass and levels[1].batches==2 and 2 or 1
    for lod,level in ipairs(levels) do
        assert(level.batches==batches or (lod==3 and level.batches==1),
            ("%s L%d batch count %d"):format(id,lod-1,level.batches))
        local total = cost[lod] or {triangles=0,batches=0}
        total.triangles = total.triangles+count*level.triangles
        total.batches = total.batches+count*level.batches
        cost[lod] = total
    end
end

-- Count the original stock of both dressers using the same manifests as today's placements.
local reference = {}
for _,id in ipairs({"kneipe_kaigold","kneipe_roter_priel","kneipe_sanddorn","kneipe_wasserglas"}) do
    measure(reference,id,require("assets.objects."..id..".manifest").levels,10)
end

local function supported(p,tops,r)
    for _,top in ipairs(tops) do
        local depth = p.x-top.x
        if math.abs(p.z-top.z)+r<0.9 and depth-r> -0.45 and depth+r<0.09 then
            return math.abs(p.y-top.y-1.056)<0.0001
        end
    end
end

local function check(club,glasses)
    local world = Objects.new(192,function() return 0 end)
    require("games.linden.klint.clubs."..club).furnish(world:group({x=0,z=0}))
    local drinks,tops,shelves,tap = {},{},{},nil
    for _,p in ipairs(world.all) do
        local id = p.shape.id
        if id=="kneipe_regal" then shelves[#shelves+1] = p end
        if id=="kneipe_tresen" then tops[#tops+1] = p end
        if id=="kneipe_zapfanlage" then tap = p end
        if radii[id] and p.x<0 and p.z> -8 and p.y<3 then drinks[#drinks+1] = p end
    end
    assert(#drinks==40+glasses and #shelves==2 and tap,club.." bar inventory")
    local cost,served,water,priel = {},0,0,0
    for i,p in ipairs(drinks) do
        local id,r = p.shape.id,radii[p.shape.id]
        local b = p.shape.bounds
        assert(math.max(math.abs(b.x)+b.w/2,math.abs(b.z)+b.d/2)<r+0.0001)
        assert(#p.shape.colliders==0 and p.scale==1)
        -- Check the serving glasses too, but charge only the stock on the shelves.
        measure(cost,id,p.shape.levels,p.y==tap.y and 0 or 1)
        for j=1,i-1 do
            local q = drinks[j]
            local gap = r+radii[q.shape.id]+0.02
            assert(p.y~=q.y or (p.x-q.x)^2+(p.z-q.z)^2>gap^2,club.." crowded drinks")
        end
        if p.y==tap.y then
            assert(supported(p,tops,r) and math.abs(p.z-tap.z)>tap.shape.bounds.w/2+r+0.03)
            served = served+1
        else
            if id=="shop_wasser" and p.y<1.1 then water = water+1 end
            if id=="kneipe_roter_priel" then priel = priel+1 end
        end
    end
    assert(served==glasses and water>0 and (priel>0)==(club=="ruby"))
    for lod,limit in ipairs(reference) do
        local used = cost[lod]
        assert(used.triangles<=limit.triangles and used.batches<=limit.batches,
            ("%s L%d uses %d/%d triangles and %d/%d batches"):format(club,lod-1,
                used.triangles,limit.triangles,used.batches,limit.batches))
    end

    -- Include the brass end fittings, back panel, front rail and room to lift a tumbler over it.
    for _,shelf in ipairs(shelves) do
        assert(math.abs(shelf.s-1)<0.0001)
        local levels,count,reserve = {0,0,0,0},0,0
        for _,p in ipairs(world.all) do
            local side,depth = math.abs(p.z-shelf.z),p.x-shelf.x
            if p~=shelf and side<0.9 and math.abs(depth)<0.3 then
                local r,h = assert(radii[p.shape.id],club.." unexpected stock "..p.shape.id),p.y-shelf.y
                local i = math.floor((h-0.98)/0.48+1.5)
                assert(levels[i] and math.abs(h-0.98-(i-1)*0.48)<0.0001)
                assert(side+r<0.686 and depth-r> -0.151 and depth+r<0.106,club.." shelf fitting clearance")
                assert(h+p.shape.bounds.h+0.086<(i==4 and 2.667 or h+0.42),club.." shelf headroom")
                local turn = math.abs(p.yaw-shelf.yaw)
                if depth>0 and i<4 then assert(turn<math.rad(45),club.." label faces away from the bar") end
                if depth< -0.04 and turn>math.rad(30) then reserve = reserve+1 end
                levels[i],count = levels[i]+1,count+1
            end
        end
        assert(count==20 and reserve>0 and math.min(unpack(levels))>0 and math.max(unpack(levels))>5)
    end
end

check("ruby",3)
check("aftercut",5)
print("Klint · 4 stocked dressers and 8 serving glasses clear the rails, taps and each other")
