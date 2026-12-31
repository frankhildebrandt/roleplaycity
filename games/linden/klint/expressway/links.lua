local Lane = require("games.linden.klint.expressway.auxiliary")
local Route = require("games.linden.klint.expressway.route")
local Frame = require("games.linden.scenery.city.frame")
local Mesh = require("games.linden.klint.expressway.mesh")
local Width = require("games.linden.klint.expressway.width")
local Deck = require("games.linden.klint.expressway.deck")
local Clover = require("games.linden.klint.expressway.clover")
local Buckets = require("engine.world.buckets")
local Links = {}
-- Close the end of the spur and taper the two loop barriers back into the median.
local nose = Clover.fork-Width.rail-Width.overhang
local function taper(emit)
    emit(24,12168-Lane.loop,0,2*nose)
    for sign=-1,1,2 do
        local dx = nose*sign
        emit(24+dx/2,12168-Lane.loop+9,math.atan2(-18,-dx),math.sqrt(dx*dx+18^2))
    end
end
local sections,bins = {},Buckets.new(48)
local function segment(x,a,b,height,open)
    while a<b do
        local z = math.floor((a+24)/48)*48
        local top = math.min(z+24,b)
        local p = {x=x,y=0,z=0,yaw=-math.pi/2,a=a,b=top,height=height,open=open}
        if open then
            for s=-1,1,2 do
                p[s] = Lane.new(a,top,0,0,s,Lane.spur(a),Lane.spur(top),height(a),height(top))
            end
            if top==12352-Lane.taper then p[1].arrow = "merge" end
            if a==12268 then p[-1].arrow = "exit" end
        end
        if z>=a and z<top and math.abs(z-12168)>12 then
            p.lamp = z
            if z>=12288 then p.pier = z end
        end
        sections[#sections+1] = p
        bins:add(p,x+24,z+24,x+24,z+24)
        a = top
    end
end

local cuts = {-Lane.loop,96,100,184-Lane.taper,184,336,408}
for i=2,#cuts do
    segment(24,12168+cuts[i-1],12168+cuts[i],Route.spur,i>=3 and i<=5)
end

function Links.draw(g,cell,detail)
    local origin = detail==3 and {x=0,z=0} or cell
    taper(function(x,z,yaw,length)
        if math.floor(x/48+0.5)*48==cell.x and math.abs(cell.z-z)<24 then
            local k = Frame.new(g,origin,{x=x,z=z,y=2,yaw=yaw},detail)
            k:box(0,0.54,0,length,1.08,0.39,0x78766f)
            if detail<2 then
                for u=1,length,2 do k:box(u-length/2,0.87,0,0.2,0.11,0.41,0x18e8a649) end
            end
        end
    end)
    local list = bins:at(cell.x,cell.z)
    if not list then return end
    for _,p in ipairs(list) do
        local k = Frame.new(g,origin,p,detail)
        Mesh.span(k,p.a,p.b,p.height,p.open,true)
        if p.open then for s=-1,1,2 do Lane.draw(k,p[s]) end end
        if p.lamp then Mesh.lamp(k,p.lamp,p.height(p.lamp)) end
        if p.pier then Mesh.marine(k:at(0,p.height(p.pier)-9,0),p.pier) end
    end
end

function Links.lights(cell,emit)
    for _,p in ipairs(bins:at(cell.x,cell.z) or {}) do
        if p.lamp then emit(p.x,p.height(p.lamp),p.lamp,p.yaw) end
    end
end

function Links.colliders(box)
    taper(function(x,z,yaw,length) box(x,z,length,0.39,2,1.08,yaw) end)
    for _,p in ipairs(sections) do
        if p.open then for s=-1,1,2 do Lane.colliders(box,p[s],p.x,0,0,-1) end end
        local n = math.ceil((p.b-p.a)/2)
        for i=1,n do
            local a,b = p.a+(p.b-p.a)*(i-1)/n,p.a+(p.b-p.a)*i/n
            local low,high = math.min(p.height(a),p.height(b)),math.max(p.height(a),p.height(b))
            local z = (a+b)/2
            box(p.x,z,Deck.width,b-a,low-1.08,0.72)
            for s=-1,1 do
                if s==0 or not p.open then box(p.x+s*Deck.rail,z,0.5,b-a,low,high-low+1.08) end
            end
        end
        if p.pier then box(p.x,p.pier,Deck.width-1.92,4.52,-12,p.height(p.pier)+11) end
    end
end
return Links
