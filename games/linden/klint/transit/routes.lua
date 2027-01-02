local destinations = require("games.linden.klint.airport.destinations")
local Routes = {points={},lines={},stops={}}

-- Define boarding positions once for the street furniture, menu and server.
local function point(id,name,x,z,degrees,kind,platform)
    local p = {id=id,name=name,x=x,z=z,yaw=math.rad(degrees),degrees=degrees,lines={},kind=kind,platform=platform}
    local offset = kind and 0 or 0.79
    p.arrival = {x=x+offset*math.sin(p.yaw),z=z+offset*math.cos(p.yaw),yaw=p.yaw,limit=1.65}
    Routes.points[#Routes.points+1] = p
    if not Routes.stops[id] then Routes.stops[id] = p end
    return p
end

for bay=1,3 do
    local p = point("field","Ironhook Field",94+(bay-1)*9,13047.7,180,"bay",bay)
    if bay == 2 then Routes.shelter = p end
end
for n,x in ipairs({267,283,251,261,277,245}) do
    point("central","Klint Central",x,n<=3 and 12028 or 12020,n<=3 and 90 or -90,"island",n)
end

point("hook","Ironhook",-131,12713,0,"pole")
point("pier","Mist Wharf",401,11548.9,0,"pole")
point("slate","Slate Row",-198,11792.75,180)
point("works","Cinder Works",-197,12063.25,0)
point("press","Press Lane",246,11888.75,180)
point("park","Ravenmere Park",320.75,11946,-90)
point("market","Rook Market",355,11775.25,0)
point("crown","Crown Point",439,12351.25,0)
point("bank","Exchange Street",272,12272.75,180)
point("gilt","Gilt Terrace",565,11888.75,180)
point("east","East Cut",661,11871.25,0)
point("ash","Ashbank",1015,11888.75,180)
point("depot","Eastbank Depot",1050,12080.75,180)
point("yard","Spindle Yard",951,12176.75,180)
point("pilot","Pilot Bridge",665,12255.25,0)
point("breakers","The Breakers",834,12744.2,2)

local function line(...)
    local n = #Routes.lines+1
    local route = {name=destinations[n],path={...},bay=n%3+1,stops={}}
    Routes.lines[n] = route
    for _,id in ipairs(route.path) do
        for _,p in ipairs(Routes.points) do
            local platform = p.kind=="bay" and route.bay or n
            if p.id == id and (not p.platform or p.platform == platform) then
                p.lines[#p.lines+1] = n
                route.stops[id] = p
            end
        end
        assert(route.stops[id],id)
    end
end

line("field","hook","bank","central")
line("field","hook","central","bank","crown","breakers")
line("field","hook","central","press","works","slate")
line("field","hook","bank","central","pilot","depot","yard")
line("field","hook","central","press","park","market","pier")
line("field","hook","central","park","gilt","east","ash")

function Routes.near(player)
    local s = player and player.state
    if not s or player.z < 11540 or player.z > 13051 or s.car or s.bed or s.sitting or s.depth
        or s.carry or s.lift or s.ragdoll or s.climb or s.activity == 4 or (s.floor or 0) ~= 0
        or player.flight and not player.hidden then return end
    for _,p in ipairs(Routes.points) do
        local x,z = player.x-p.arrival.x,player.z-p.arrival.z
        if p==Routes.shelter and math.abs(x)<4.48 and math.abs(z)<=2.45 then return p end
        local reach = p.kind and 2.45 or 3.65
        if x*x+z*z <= reach*reach and (p.kind or math.abs(x*math.sin(p.yaw)+z*math.cos(p.yaw)) < 1.7) then
            return p
        end
    end
end

-- Accept only an advertised stop on a line served at this specific bay.
function Routes.destination(player,action)
    local n,id = action:match("^bus:([1-6]):(%l+)$")
    if not n then return end
    local from = Routes.near(player)
    n = tonumber(n)
    local route = Routes.lines[n]
    if not from or route.stops[from.id] ~= from or from.id == id then return end
    return route.stops[id]
end

return Routes
