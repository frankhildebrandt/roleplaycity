local Game = require("games.linden")
local Routes = require("games.linden.klint.transit.routes")
local Menu = require("games.linden.klint.transit.menu")
local world = require("engine.world").new(Game.layout)
local rider = Game.spawn(1,"Robin")
local party = {rider}
local count = 0

for _,p in ipairs(Routes.points) do
    local x,z = p.x,p.z
    if not p.kind then x,z = x+math.sin(p.yaw)*0.72,z+math.cos(p.yaw)*0.72 end
    assert(not world:blocked(x,z,Game.radius),"Boarding point blocked at "..p.id)
    rider.x,rider.z = x,z
    assert(Routes.near(rider)==p)
    local menu = Menu.open({dismiss=function() end,dispatch=function(action)
        assert(Game.action(world,rider,party,action),action)
    end},p)
    for index,n in ipairs(p.lines) do
        menu:select(index)
        assert(menu.n == n)
        for i,id in ipairs(menu.options) do
            rider.x,rider.z = x,z
            if id ~= p.id then
                menu.row = i
                menu:ride()
                local dest = Routes.near(rider)
                assert(dest and dest==Routes.lines[n].stops[id],p.id.." -> "..id)
                assert(not world:blocked(rider.x,rider.z,Game.radius))
                count = count+1
            else
                assert(not Game.action(world,rider,party,"bus:"..n..":"..id))
            end
        end
    end
end

rider.x,rider.z = 94,13047.7
for _,action in ipairs({"bus:1:central","bus:3:ash","bus:3:klint","bus:3:field","bus:3:central:1"}) do
    assert(not Game.action(world,rider,party,action))
end
for _,key in ipairs({"car","floor","lift","bed","depth","climb","sitting","carry","ragdoll"}) do
    local old = rider.state[key]
    rider.state[key] = 1
    assert(not Game.action(world,rider,party,"bus:3:central"))
    rider.state[key] = old
end
rider.x,rider.z = 84,13059
assert(not Game.action(world,rider,party,"bus:3:central"))
print(("Klint Transit · %d directed trips"):format(count))

-- Travellers may change lines at Central, but cannot select another bay remotely.
for n,line in ipairs(Routes.lines) do
    assert(line.stops.field.platform == n%3+1 and line.stops.central.platform == n)
    assert(line.stops.field and line.stops.central and line.stops.hook)
    local p = line.stops.central
    rider.x,rider.z = p.x,p.z
    assert(not Game.action(world,rider,party,"bus:"..(n%6+1)..":field"))
    assert(Game.action(world,rider,party,"bus:"..n..":field"))
    assert(rider.z<13051)
end

-- A full curb must not spill onto the airfield or into a different boarding area.
local first = Routes.lines[1].stops.field
local filled = 0
for id=1,30 do
    local passenger = Game.spawn(id,"Rider"..id)
    passenger.x,passenger.z = 267,12028
    party[id] = passenger
    if not Game.action(world,passenger,party,"bus:1:field") then
        assert(passenger.x==267 and passenger.z==12028)
        break
    end
    assert(Routes.near(passenger)==first)
    filled = filled+1
end
assert(filled>1 and filled<30)

-- Walk straight up to each seat, sit facing the carriageway and return to the same spot.
local seats = 0
local bounds = require("games.linden.klint.plan").bounds
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    if not cell.transit then return end
    for _,seat in ipairs(cell.transit.seats) do
        local x,z = seat.x-math.sin(seat.yaw)*0.88,seat.z-math.cos(seat.yaw)*0.88
        rider.x,rider.z = x,z
        local where = ("seat at %.2f / %.2f"):format(seat.x,seat.z)
        assert(not world:blocked(x,z,Game.radius),where)
        assert(Game.action(world,rider,{rider},"use") and rider.state.sitting,where)
        assert(rider.x==seat.x and rider.z==seat.z and not Routes.near(rider),where)
        assert(Game.action(world,rider,{rider},"use") and rider.x==x and rider.z==z,where)
        seats = seats+1
    end
end)
assert(seats>=104)
print(("Klint Transit · %d seats"):format(seats))

-- Sample both sides of the airport loop approaches, including the bends by the quay.
for _,r in ipairs(require("games.linden.klint.transit.access")) do
    local x,z,u,v = unpack(r)
    local dx,dz = u-x,v-z
    local length = math.sqrt(dx*dx+dz*dz)
    for i=0,math.ceil(length) do
        local t = i/math.ceil(length)
        for side=-1,1,2 do
            local a,b = x+t*dx-side*1.7*dz/length,z+t*dz+side*1.7*dx/length
            assert(not world:blocked(a,b,1.1),("airport access at %.2f / %.2f"):format(a,b))
        end
    end
end

-- The middle airport stop uses the canopy fascia. Never plant a pole in front of it.
local bay = Routes.shelter
assert(bay.platform==2 and table.concat(bay.lines,",")=="1,4")
assert(not world:blocked(bay.x+1.42,bay.z,Game.radius))
for _,x in ipairs({99.41,103,106.59}) do
    assert(Routes.near({x=x,z=13047.1,state={}})==bay)
end

-- Switch devices on the open menu without losing the destination or clipping a stop name.
local saved = {window,overlay,input,pad,key}

-- The bindings and photo drawer capture key and overlay.rect when they load.
local modules = {"games.linden.gamepad.layouts","games.linden.gamepad",
                 "games.linden.photos.draw","games.linden.photos"}
local loaded = {}
for i,name in ipairs(modules) do loaded[i],package.loaded[name] = package.loaded[name],nil end
local Panel = require("games.linden.ui.panel")
local controller,pressed,labels,panel,w,h
local function noop() end
window = {size=function() return w,h end,focused=function() return true end}
overlay = {rect=function(...) panel=Panel.rect(...) end,line=noop,circle=noop}
input = {pressed=function(code) return code and code==pressed end,clicked=noop,position=function() return 0,0 end}
pad = {used=function() return controller end}
key = setmetatable({},{__index=function(_,name) return name end})
local buttons = require("games.linden.gamepad.layouts")
local Gamepad = require("games.linden.gamepad")
local font = {}
function font:width(text,size) return #text*size*0.52 end
function font:draw(text,x,y,size)
    assert(size>=13 and x>=0 and x+self:width(text,size)<=w and y>=0 and y+size<=h,text)
    if text:find("Bus ab ",1,true) then
        assert(panel.cx==w/2 and panel.h==38 and math.abs(panel.cy-y-size/2)<=0.5)
        assert(x>=panel.x and x+self:width(text,size)<=panel.x+panel.w)
    end
    labels[#labels+1] = text
    labels[text] = true
end

local view = {me=rider}
local closed,ride
local hud = {fonts={bold=font},dismiss=function() closed=true end,dispatch=function(action) ride=action end}
local photo = require("games.linden.photos").new(hud.fonts)
photo.toast = "Gespeichert   ·   3840 × 2160   ·   F6 Vorschau"

-- Check the stop prompt with the photo notice before drawing the open menu.
local function frame(menu,usePad)
    controller,labels = usePad,{}
    Menu.prompt(view,hud.fonts)
    assert(labels[1]:find(usePad and "Kreuz rechts" or "N ",1,true)==1,labels[1])
    local hint = panel
    photo:notice()
    local gap = hint.y-(panel.y+panel.h)
    assert(gap>=7 and hint.y+hint.h==h-16,"Photo gap: "..gap)
    menu:draw()
    assert(labels[usePad and "B" or "Esc"])
    assert(labels[#labels]:match(usePad and "^Kreuz .* A +Fahren$" or "^Links/rechts .* Enter +Fahren$"),labels[#labels])
    for _,id in ipairs(menu.options) do assert(labels[Routes.stops[id].name],id) end
end

local function trip(line,from,direction,steps,to)
    local stop = Routes.lines[line].stops[from]
    rider.x,rider.z = stop.x,stop.z
    assert(buttons[Gamepad.stance(rider)].dpright==string.byte("N"))
    controller,labels,rider.state.weapon = true,{},4
    assert(buttons[Gamepad.stance(rider)].dpright==string.byte("0"))
    Menu.prompt(view,hud.fonts)
    assert(#labels==0, "The gamepad is cycling weapons at this stop")
    controller = false
    Menu.prompt(view,hud.fonts)
    assert(labels[1]:find("N ",1,true)==1)
    rider.state.weapon = nil
    local menu = Menu.open(hud,stop)
    frame(menu,false)
    controller,pressed,closed,ride = true,direction,nil,nil
    for _=1,steps do menu:control(view) end
    frame(menu,true)
    frame(menu,false)
    assert(menu.options[menu.row]==to and not closed)
    controller,pressed = true,buttons.menu.a
    menu:control(view)
    assert(closed and ride=="bus:"..line..":"..to)
    closed,ride,pressed = nil,nil,buttons.menu.b
    Menu.open(hud,stop):control(view)
    assert(closed and not ride)
end

assert(buttons.foot.dpright==string.byte("0"))
for _,size in ipairs({{560,420},{800,600},{1280,800},{3840,2160}}) do
    w,h = unpack(size)
    trip(5,"pier",buttons.menu.dpup,1,"park")
    trip(5,"park",buttons.menu.dpup,2,"central")
    trip(2,"central",buttons.menu.dpdown,1,"crown")
    trip(3,"central",buttons.menu.dpdown,2,"slate")
end
window,overlay,input,pad,key = unpack(saved,1,5)
for i,name in ipairs(modules) do package.loaded[name] = loaded[i] end
