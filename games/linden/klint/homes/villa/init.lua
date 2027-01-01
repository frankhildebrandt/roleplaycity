local Draft = require("games.linden.klint.homes.villa.draft")
local estate = require("games.linden.klint.homes.villa.estate")
local Form = require("games.linden.klint.breakers.form")
local glazing = require("games.linden.klint.homes.villa.glazing")
local ground = require("games.linden.klint.homes.villa.ground")
local upper = require("games.linden.klint.homes.villa.upper")
local Villa = {}
local well,climb = 2.3,4.4

local function mirrored(box,side)
    return side*box.x-box.w/2,side*box.x+box.w/2
end

-- The upper storey of each type in the mirrored frame, with its sun deck and the hollow tower.
local function storey(b,level)
    local form = b.form
    local m,s = form[level],form.side
    local u1,u2 = mirrored(m,s)
    local k = form.decks[level]
    local a,c = mirrored(k,s)
    local list = {level=level,u1=u1,u2=u2,rear=m.z1,front=m.z2,deck={u1=a+0.05,u2=c-0.05,front=k.z2-0.02}}
    local block = form.blocks[1]
    if form.name=="tower" then
        local _,out = mirrored(block,s)
        list.tower = {u1=u2,u2=out,front=block.z2}
        list.deck.u2 = u2
    elseif form.name=="gable" then
        local low,high = mirrored(block,s)
        list.deck.beside,list.block = block.z2,{u1=low,u2=high,z1=block.z1,z2=block.z2}
    elseif form.name=="pier" and level==2 then list.deck.u2 = (mirrored(block,s))
    elseif form.name=="frame" then
        list.deck.u1,list.deck.u2 = -b.host.w/2+0.66,b.host.w/2-0.66
    end
    return list
end

-- One stairwell fits into every storey. It stays near the front door unless a pavilion ends beside it.
-- The estate brings a stair of its own that lands towards the street.
local function stairwell(b)
    if b.form.stair then return b.form.stair end
    local low,high,rear = -math.huge,math.huge,-math.huge
    for level=1,#b.form do
        local m = b.form[level]
        local u1,u2 = mirrored(m,b.form.side)
        low,high,rear = math.max(low,u1),math.min(high,u2),math.max(rear,m.z1)
    end
    local u = -well/2
    if u-low<1.6 then u = low elseif high-u-well<1.6 then u = high-well end
    return {u1=u,u2=u+well,z=rear+climb}
end

function Villa.storey(b,plan,_,above)
    local d = Draft.new(b,plan)
    local stair,level = b.stairwell,plan.level
    if b.form.name=="estate" then estate[level](b,d,stair)
    elseif level==0 then ground(b,d,stair)
    else upper(b,d,stair,storey(b,level)) end
    if above then
        local side = stair.side or 1
        local length = side==1 and stair.z-b.form[above].z1 or b.form[above].z2-stair.z
        plan:flight(d.side*(stair.u1+stair.u2)/2,stair.z,side,well/2-0.14,length,above,d.unit)
    end
end

-- The house keeps its foundation, glass line and storeys. The rooms stand behind the glass.
function Villa.measure(b,host)
    b.host,host.residents = host,b
    b.form = Form.of(host)
    b.w,b.d,b.h = b.form[0].w,b.form[0].d,host.h
    b.x,b.z,b.y = host.x,host.z,host.y+0.135
    b.cos,b.sin,b.yaw = host.cos,host.sin,math.atan2(host.sin,host.cos)
    b.garage,b.level,b.style,b.sash = host.garage,host.y==0,"villa",host.palette.metal
    b.pitch,b.slab,b.glass,b.open = Form.pitch,0.485,2.84,true
    b.heights = {}
    for n=0,#b.form do b.heights[n] = n*Form.pitch end
    b.stairwell = stairwell(b)
    b.hearth = b.d/2-3.1
    b.glazing = glazing.fit
    b.outline = function(level) return glazing.outline(b,level) end
end

return Villa
