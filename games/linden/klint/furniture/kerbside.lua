local Plan = require("games.linden.klint.plan")
local Belt = require("games.linden.klint.expressway.belt")
local Routes = require("games.linden.klint.transit.routes")
local doorstep = require("games.linden.klint.homes.doorstep")
local catalogue = {
    require("games.linden.klint.furniture.paper"), require("games.linden.klint.furniture.rails"),
    require("games.linden.klint.furniture.market"), require("games.linden.klint.furniture.refuse"),
    require("games.linden.klint.furniture.fixtures"),
}
local abs = math.abs
local Kerbside = {}
local passage,spacing = 0.72,0.38

function Kerbside.model(kind)
    for _,models in ipairs(catalogue) do
        if models[kind] then return models[kind] end
    end
end

-- The solid stop furniture is populated later. Reserve the boarding strip and map arrivals now.
-- Width and depth follow the world axes, and the passage lies across the kerb.
local function clear(cell,x,z,w,d,turned)
    local u,v,half = (x-cell.x)*cell.sx,(z-cell.z)*cell.sz,w/2
    if turned then u,half = v,d/2 end
    if abs(u)+half > 23.8 or u+half > 11.6 then return false end
    if (Belt.height(x,z) and (turned or abs(x-cell.x)<w/2+1.1)) or doorstep(x,z,w,d) then return false end
    for _,p in ipairs(Routes.points) do
        if abs(x-p.x)<w/2+5 and abs(z-p.z)<d/2+4.6 then return false end
    end
    for _,p in ipairs(Plan.stops) do
        if abs(x-p.x)<w/2+1.6 and abs(z-p.z)<d/2+1.7 then return false end
    end
    local gx,gz = spacing,passage
    if turned then gx,gz = passage,spacing end
    for _,b in ipairs(cell.solids) do
        if abs(x-b.x)<(w+b.w)/2+gx and abs(z-b.z)<(d+b.d)/2+gz then return false end
    end
    return true
end

-- A seated guest must have a clear sightline below the canvas.
local function seated(cell,item)
    local c,s = math.cos(item.yaw),math.sin(item.yaw)
    local box = {x=item.x,y=item.y,z=item.z,w=item.w,d=item.d,h=0.86,brittle=item.brittle,item=item}
    cell.solids[#cell.solids+1] = box
    for side = -1,1,2 do
        local reach = side*item.model.seat
        cell.seats[#cell.seats+1] = {x=item.x+reach*c,z=item.z-reach*s,yaw=item.yaw+side*math.pi/2,box=box}
    end
end

-- The yaw is a quarter turn. Pieces along an avenue swap width and depth.
function Kerbside.place(cell,kind,x,z,yaw,seed,trim)
    local model = Kerbside.model(kind)
    local w,d,h = unpack(model)
    local turned = math.abs(math.sin(yaw))>0.5
    if turned then w,d = d,w end
    if not clear(cell,x,z,w,d,turned) then return end
    local item = {
        x=x,y=0.15,z=z,w=w,d=d,h=h,kind=kind,model=model,seed=seed,
        yaw=yaw,trim=trim,brittle=model.brittle,
    }
    cell.furniture[#cell.furniture+1] = item
    if model.seat then seated(cell,item) else cell.solids[#cell.solids+1] = item end
    return true
end

return Kerbside
