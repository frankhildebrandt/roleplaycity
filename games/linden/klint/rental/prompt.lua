local Handle = require("games.linden.handle")
local Locations = require("games.linden.klint.rental.locations")
local Panel = require("games.linden.ui.panel")
local Assistance = require("games.linden.vehicles.assistance")

local function guidance(view)
    local p, inbox = view.me, view.inbox
    if not p or not p.state or not inbox or not view.world or not view.world.vehicles then return end
    local cars = view.world.vehicles.list
    local car = cars[inbox.rental]
    if p.state.car then
        local service = p.soloLab and Assistance.prompt(cars[p.state.car])
        if service then return service end
        if not car or p.state.car~=car.id then return end
        inbox.pickup = nil
        local closest,dist = Locations.desk,(car.x-124.1)^2+(car.z-13046.6)^2
        for _,s in ipairs(Locations.stations) do
            local d = (car.x-s.x)^2+(car.z-s.z)^2
            if d<dist then closest,dist=s,d end
        end
        if Locations.parked(car,closest) then
            return closest==Locations.desk and "F   Aussteigen   ·   Rückgabe bei Avery"
                or "F   Aussteigen   ·   E am Rückgabeautomaten"
        end
        if dist<12^2 then return "Conway   ·   In der goldenen Markierung parken" end
        local name = closest==Locations.desk and "Ironhook Field" or closest.name
        return ("Conway   ·   Rückgabe %s   ·   %d m Luftlinie   ·   E Tankkarte"):format(name,math.sqrt(dist))
    end
    local station = Locations.terminal(p)
    if station==Locations.desk then return "E   ·   Avery Cole   /   Conway Car Rental" end
    if station then return "E   ·   Conway   /   Rückgabe "..station.name end
    if car and (p.x-car.x)^2+(p.z-car.z)^2<24^2 then
        local nearest,seat = view.world.vehicles:nearest(p)
        if nearest==car and seat and Handle.at(view)=="ride" then return "F   ·   Einsteigen   /   "..car.spec.name end
        if inbox.pickup then return ("Conway   ·   Bay 0%d   /   %s"):format(inbox.pickup,car.spec.name) end
    end
end

return function(view,fonts)
    local text = guidance(view)
    if not text then return end
    local w,h = window.size()
    local width = math.min(w-24,fonts.bold:width(text,15,0)+36)
    local y = view.me.state.car and h-120 or h-64
    overlay.rect((w-width)/2,y,width,38,10,0xee142127)
    Panel.label(fonts.bold,text,w/2,y+19,15,0xffc16a,width-16,"center")
    return true
end
