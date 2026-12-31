local M = require("games.linden.scenery.materials")
local signalHead = require("games.linden.klint.signal_head")
local kerb = require("games.linden.klint.lanes.profile").lamp
local Signals = {}
local iron,case,black = M.iron+0x353c3b,M.iron+0xd49126,0x191f20
local green,white = M.iron+0x145044,0xf5f2db
local colors = {red=0x01ff3419,amber=0x01ffae0c,green=0x0112f590}
-- Baked tiles need a fixed order from the red lens down to the green one.
local rows = {5.69,5.31,4.93}
local heights = {red=rows[1],amber=rows[2],green=rows[3]}
local centre,pitch = rows[2],rows[2]-rows[3]
local heads, corners = {},{}

-- Each approach has one far-side mast on its right. Local +Z points into oncoming traffic.
local function crossing(x,z,street,offset)
    for i,axis in ipairs({{1,0},{0,1},{-1,0},{0,-1}}) do
        local yaw = (i-1)*math.pi/2
        local c,s = unpack(axis)
        local sx,sz = s-c,c+s
        local along = s==0
        local u,v = x-kerb*sx,z-kerb*sz
        local head = {
            x=u,z=v,yaw=yaw,c=c,s=s,street=along and street,
            lensX=u-4.5*c+0.26*s,lensZ=v+4.5*s+0.26*c,
            offset=offset+(along and 24 or 0),
        }
        heads[#heads+1] = head
        corners[x-24*sx+(z-24*sz)*2048] = head
    end
end

-- Stagger the green along the bridge corridors by one block of driving time.
for _,row in ipairs({
    {11688,"Mason St",312,408,504},
    {11784,"Chain St",-168,-72,120,216,312,504,600},
    {11880,"East Cut Ave",216,600,696,888,984},
    {11976,"Civic Ave",216,600},
    {12072,"Blackwater Blvd",-168,-72,120,216,984},
    {12168,"Ravenmere Dr",312,504},
    {12264,"Pilot Ave",312,408,504},
    {12360,"Crown St",408},
}) do
    for i=3,#row do
        local x,z = row[i],row[1]
        crossing(x,z,row[2],(z-11784)/96*5-(x-216)/96*8)
    end
end

function Signals.at(x,z)
    return corners[x+z*2048]
end

-- Twenty seconds of green, three of amber and one of all-red before cross traffic starts.
function Signals.phase(head,seconds)
    local t = (seconds+head.offset)%48
    if t<20 then return "green" end
    if t<23 then return "amber" end
    return "red"
end

-- Plain boxes carry the same silhouette beyond the nearest tiles.
local function distant(k)
    k:box(-4.5,centre,0,0.51,1.36,0.4,case)
    k:box(-4.5,centre,0.2,0.438,1.26,0.05,black)
    if k.detail>1 then return end
    for _,y in ipairs(rows) do
        k:rod(-4.5,y,0.22,-4.5,y,0.255,0.158,0x303638,12)
        k:box(-4.5,y+0.168,0.325,0.355,0.03,0.23,black)
    end
end

function Signals.draw(k,head)
    k:box(-2.39,6.04,0,4.78,0.135,0.135,iron)
    k:rod(0,4.88,0,-2.36,6.04,0,0.062,iron,6)
    if k.detail==0 then signalHead(k:at(-4.5,centre,0),pitch) else distant(k) end
    if k.detail>1 then return end
    if not head.street then return end
    k:box(-2.2,5.78,0.145,3.54,0.65,0.16,green)
    for side=-1,1,2 do
        k:box(-2.2,5.78+side*0.282,0.23,3.46,0.023,0.015,white)
        k:box(-2.2+side*1.72,5.78,0.23,0.023,0.56,0.015,white)
    end
end

function Signals.label(fonts,head)
    if not head or not head.street then return end
    local size = math.min(0.37,3.21/fonts.bold:width(head.street,1,0.02))
    fonts.bold:sign(head.street,head.x-2.2*head.c,5.78,head.z+0.25*head.c,size,head.yaw,white,0.02)
end

-- Only the lit lens changes. Reuse three small meshes across tiles and reflection passes.
local function lens(color)
    local g = Geometry.new()
    g:tube(0,0,0,0,0,0.018,0.145,0.145,12,color)
    g:upload()
    return g
end

function Signals.lenses(meshes,renderer,eye,seconds)
    if eye.z<11590 or eye.z>12460 then return end
    for _,p in ipairs(heads) do
        local dx,dz = eye.x-p.lensX,eye.z-p.lensZ
        if dx*dx+dz*dz+(eye.y-centre)^2<72^2 and dx*p.s+dz*p.c>0 then
            local phase = Signals.phase(p,seconds)
            meshes[phase] = meshes[phase] or lens(colors[phase])
            renderer:draw(meshes[phase],p.lensX,heights[phase],p.lensZ,p.yaw,0,0)
        end
    end
end

return Signals
