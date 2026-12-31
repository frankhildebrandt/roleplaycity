local Plan = require("games.linden.klint.plan")
local Belt = require("games.linden.klint.expressway.belt")
local Routes = require("games.linden.klint.transit.routes")
local doorstep = require("games.linden.klint.homes.doorstep")
local Paper = require("games.linden.klint.furniture.paper")
local Rails = require("games.linden.klint.furniture.rails")
local Market = require("games.linden.klint.furniture.market")
local kerb = require("games.linden.klint.lanes.profile").furniture
local abs = math.abs
local passage = 0.72

local pieces = {
    tenement = {"phone","news","locks","clothing"},
    estate = {"news","clothing","locks","phone"},
    mill = {"phone","locks","news"},
    loft = {"clothing","locks","cafe","news"},
    quay = {"news","phone","cafe","locks"},
    finance = {"planter","news","locks","planter"},
    luxury = {"planter","cafe","locks","news"},
}
local trade = {
    rook="news", fork="cafe", lapel="clothing", stoop="clothing", grain="clothing", bloom="planter", heel="clothing",
    bowl="cafe", cup="cafe", loaf="cafe", wheel="locks", press="news", sheet="news",
}

-- The solid stop furniture is populated later. Reserve the boarding strip and map arrivals now.
local function clear(cell,x,z,w,d)
    if abs(x-cell.x)+w/2 > 23.8 or (x-cell.x)*cell.sx+w/2 > 11.6 then return false end
    if abs(x-cell.x)<w/2+1.1 and Belt.height(x,z) or doorstep(x,z,w,d) then return false end
    for _,p in ipairs(Routes.points) do
        if abs(x-p.x)<w/2+5 and abs(z-p.z)<5 then return false end
    end
    for _,p in ipairs(Plan.stops) do
        if abs(x-p.x)<w/2+1.6 and abs(z-p.z)<2.1 then return false end
    end
    for _,b in ipairs(cell.solids) do
        if abs(x-b.x)<(w+b.w)/2+0.38 and abs(z-b.z)<(d+b.d)/2+passage then return false end
    end
    return true
end

local function place(cell,b,kind,u,acrossShutter)
    local model = Paper[kind] or Rails[kind] or Market[kind]
    local w,d,h = unpack(model)
    if acrossShutter(b,u,w) then return end
    local x,z = b.x+u,cell.z+cell.sz*(24-kerb)
    if not clear(cell,x,z,w,d) then return end
    local shop = b.store or b.shop
    local item = {
        x=x,y=0.15,z=z,w=w,d=d,h=h,kind=kind,model=model,seed=b.seed,
        yaw=cell.sz>0 and math.pi or 0,trim=shop and shop.color,brittle=model.brittle,
    }
    cell.furniture[#cell.furniture+1] = item
    if model.seat then
        -- A seated guest must have a clear sightline below the canvas.
        local box = {x=x,y=item.y,z=z,w=w,d=d,h=0.86,brittle=model.brittle,item=item}
        cell.solids[#cell.solids+1] = box
        for s = -1,1,2 do
            cell.seats[#cell.seats+1] = {x=x+s*model.seat,z=z,yaw=s*math.pi/2,box=box}
        end
    else
        cell.solids[#cell.solids+1] = item
    end
    return true
end

-- Keep the central doors and loading bays clear, and face the displays towards the pedestrian.
return function(cell,b,acrossShutter)
    if b.levels or b.w < 16 then return end
    local row = pieces[b.style]
    local shop = b.store or b.shop
    local n = math.floor(b.seed/37)
    local kind = shop and trade[shop.mark] or row[n%#row+1]
    local side = b.seed%2==0 and 1 or -1
    local offset = b.w < 20 and 5.84 or math.min(b.w/2-2.65,8.35+n%4)
    if not place(cell,b,kind,side*offset,acrossShutter) then
        place(cell,b,kind,-side*offset,acrossShutter)
    elseif b.w >= 30 and (shop or n%3==0) then
        local other = row[(n+1)%#row+1]
        if other~=kind then place(cell,b,other,-side*offset,acrossShutter) end
    end
end
