local Decks = require("games.linden.klint.parking.decks")
local Markings = require("games.linden.klint.parking.markings")
local Sites = require("games.linden.klint.parking.sites")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local track = require("games.linden.vehicles.chassis").track
local mesh = {tube=function() end}

-- Use the unchanged LOD 1 blocks as reference frames, including the rotated Belmont lot.
function mesh:box(x,y,z,w,h,d,_,yaw)
    if w==1.57 and h==0.122 and d==0.19 then
        self.stops[#self.stops+1] = {x=x,y=y-h/2,z=z,c=math.cos(yaw),s=math.sin(yaw),faces=0,bands=0}
    end
end

function mesh:nearest(x,y,z)
    assert(self.detail==0)
    for _,stop in ipairs(self.stops) do
        local u,v = Sites.localPoint(stop,x,z)
        if math.abs(y-stop.y)<0.14 and math.abs(u)<1 and math.abs(v)<1.51 then return stop end
    end
    error("Unmatched stop at "..x..", "..z)
end

local function contact(stop,x,y,z)
    local u,v = Sites.localPoint(stop,x,z)
    local h = y-stop.y
    if h<0.02 then
        assert(h>0 and math.abs(math.abs(u)-track)<0.16)
        assert(v>-1.51 and v<-0.1,"Tyre mark crosses the accessible symbol or wheel stop")
        stop[u<0 and "left" or "right"] = true
    else
        local gap = -0.095+h*0.5-v
        assert(h<0.122 and gap>0 and gap<0.005,"Rub leaves the sloping face")
        assert(math.abs(u)>0.63 and math.abs(u)<0.785,"Rub overlaps a yellow reflector")
        stop[u<0 and "leftRub" or "rightRub"] = true
    end
end

-- Interpolate the rendered metre panels, including the flat pads beyond the ramp lips.
local function ramp(mesh,x,y,z)
    assert(mesh.detail==0 and math.abs(x)<16.7 and z>-15.7 and z<-8.8)
    local a = math.floor(x)
    local rise = Decks.rise(a)+(x-a)*(Decks.rise(a+1)-Decks.rise(a))
    local lift = y-mesh.site.y-rise
    local level = math.floor(lift/Decks.pitch)
    assert(level>=0 and level<mesh.site.floors-1)
    assert(lift%Decks.pitch>0 and lift%Decks.pitch<0.01,"Track leaves the ramp")
    if math.abs(x)>10 then return end
    local offset = math.abs(z+12.4)
    assert(offset>0.06 and offset<3.11,"Track crosses the divider or edge line")
    if math.abs(x)==10 then
        local lane = z<-12.4 and -14 or -10.8
        mesh.ends[("%d/%d/%g/%d"):format(level,x,lane,z<lane and -1 or 1)] = true
    end
end

function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    local material = color-color%0x1000000
    if material==M.wear then
        local stop = self:nearest(x,y,z)
        contact(stop,x,y,z)
        contact(stop,u,v,w)
        contact(stop,a,b,c)
        stop.faces = stop.faces+1
    elseif material==M.asphalt or material==M.lacquer then
        local stop = self:nearest(x,y,z)
        local nx = (v-y)*(c-z)-(w-z)*(b-y)
        local ny = (w-z)*(a-x)-(u-x)*(c-z)
        local nz = (u-x)*(b-y)-(v-y)*(a-x)
        assert(nx*(x-stop.x)+ny*(y-stop.y-0.061)+nz*(z-stop.z)>0,"Inverted wheel stop")
        stop.faces = stop.faces+1
        if material==M.lacquer then stop.bands=stop.bands+1 end
    elseif self.site.floors and material==0 then
        assert((w-z)*(a-x)-(u-x)*(c-z)>0)
        ramp(self,x,y,z)
        ramp(self,u,v,w)
        ramp(self,a,b,c)
        ramp(self,(x+u+a)/3,(y+v+b)/3,(z+w+c)/3)
    end
end

local worn,total,lips = 0,0,0
for _,site in ipairs(Sites) do
    mesh.site,mesh.stops,mesh.ends = site,{},{}
    for detail=1,0,-1 do
        mesh.detail = detail
        local draw = site.floors and Markings.garage or Markings.lot
        draw(Frame.new(mesh,site,site,detail),site)
    end
    local count,ends = 0,0
    for _,stop in ipairs(mesh.stops) do
        assert(stop.left==stop.right and stop.left==stop.leftRub and stop.right==stop.rightRub)
        assert(stop.bands==8 and stop.faces<=36)
        if stop.left then count=count+1 end
    end
    for _ in pairs(mesh.ends) do ends=ends+1 end
    assert(count>0 and count<#mesh.stops)
    assert(ends==8*((site.floors or 1)-1))
    worn,total,lips = worn+count,total+#mesh.stops,lips+ends
end
assert(total==191)
print(("Klint parking · %d tyre paths across ramp lips, %d of %d stops worn"):format(lips,worn,total))
