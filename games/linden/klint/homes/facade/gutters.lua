local M = require("games.linden.scenery.materials")
local Stoop = require("games.linden.klint.homes.stoop")
local Gutters = {pipe=0.045,radius=0.09}
local metals = {M.iron+0x7a817f,M.iron+0x5d6468,M.iron+0x6f5a48}
local radius,pipe = Gutters.radius,Gutters.pipe

-- Downpipes keep off windows with their sills and off the canopy and steps of a street door.
local function free(b,x,side)
    local name = side>0 and "front" or "rear"
    for level=0,b.top do
        for _,o in ipairs(b.plans[level].openings) do
            if o.face==name and math.abs(o.at-x)<o.width/2+0.3 then return false end
        end
        for _,d in ipairs(b.plans[level].doors) do
            local reach = d.style=="house" and math.max(d.width/2+0.62,Stoop.width/2+0.28) or (d.wide or d.width)/2+0.3
            if not d.upright and math.abs(d.z-side*b.d/2)<0.01 and math.abs(d.x-x)<reach then return false end
        end
    end
    return true
end

-- Start at one corner of the house and take the first clear strip of wall from top to bottom.
function Gutters.position(b,side)
    local hand = b.seed%2==0 and 1 or -1
    for step=0,math.floor((b.w-0.4)/0.1) do
        local x = b.w/2-0.2-step*0.1
        if free(b,hand*x,side) then return hand*x end
    end
end

-- Hang an open half round below the eaves. Both sides of the sheet are visible from above.
local function trough(k,x,y,z,length,color)
    local n = k.detail==0 and 6 or 4
    local a,c = x-length/2,x+length/2
    local function rim(i)
        local angle = math.pi*i/n
        return y-radius*math.sin(angle),z+radius*math.cos(angle)
    end
    for i=0,n-1 do
        local h,u = rim(i)
        local l,v = rim(i+1)
        k:tri(a,h,u,c,h,u,c,l,v,color) k:tri(a,h,u,c,l,v,a,l,v,color)
        k:tri(a,h,u,c,l,v,c,h,u,color) k:tri(a,h,u,a,l,v,c,l,v,color)
        k:tri(a,y,z,a,h,u,a,l,v,color) k:tri(c,y,z,c,l,v,c,h,u,color)
    end
end

-- The swan neck leads from the eaves back to the wall. A shoe throws the water clear of the plinth.
local function downpipe(k,b,x,y,eave,side,color)
    local wall = side*(b.d/2+pipe+0.03)
    local sides = k.detail==0 and 6 or 5
    local function run(h,u,l,v) k:tube(x,h,u,x,l,v,pipe,pipe,sides,color) end
    run(y-radius+0.01,eave,y-0.16,eave)
    run(y-0.15,eave,y-0.42,wall)
    run(y-0.4,wall,0.2,wall)
    run(0.22,wall,0.09,wall+side*0.13)
    if k.detail>0 then return end
    for h=0.6,y-0.6,1.9 do k:box(x,h,wall-side*0.02,0.13,0.05,0.12,color) end
end

-- A pitched roof drains over its two eaves, which overhang the walls by the given depth.
function Gutters.draw(k,b,y,length,overhang)
    if k.detail>2 then return end
    local color = metals[math.floor(b.seed/7)%#metals+1]
    for side=-1,1,2 do
        local eave = side*(b.d/2+overhang+radius-0.01)
        if k.detail==2 then k:box(0,y-radius/2,eave,length,radius,2*radius,color)
        else
            trough(k,0,y,eave,length,color)
            local x = Gutters.position(b,side)
            if x then downpipe(k,b,x,y,eave,side,color) end
        end
    end
end

return Gutters
