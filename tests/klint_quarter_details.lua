local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Deck = require("games.linden.klint.homes.facade.deck")
local Moscow = require("games.linden.klint.quarters.moscow")
local Paper = require("games.linden.klint.quarters.paper")
local Patina = require("games.linden.klint.quarters.patina")
local quarters = require("games.linden.klint.quarters")
local origin = {x=0,y=0,z=0,yaw=0}
local mesh = {}
function mesh:tube() end
function mesh:oval() end
function mesh:hem() end
function mesh:plant() end
function mesh:still() end
function mesh:vertexCount() return 0 end
function mesh:triangle() end

-- Each folded rug rests on a real rail, even when the street faces the opposite way.
local supports,contacts = {},0
function mesh:box(x,y,z,w,h,d)
    if h==0.06 and d==0.07 or h==0.139 and d==0.45 then
        supports[#supports+1] = {x=x,y=y+h/2,z=z,w=w,d=d}
    end
end
function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    if color<M.wear or color>=M.wear+0x1000000 then return end
    if y~=v or y~=b or (w-z)*(a-x)>(u-x)*(c-z) then return end
    for _,r in ipairs(supports) do
        if math.max(math.abs(x-r.x),math.abs(u-r.x),math.abs(a-r.x))<=r.w/2
            and math.min(z,w,c)<r.z+r.d/2 and math.max(z,w,c)>r.z-r.d/2
            and y<=r.y and r.y-y<0.002 then
            contacts = contacts+1
            return
        end
    end
    error("Cloth lining lost contact with its support")
end
local folds = 0
for _,b in ipairs(require("games.linden.klint.homes.stock").all()) do
    if Moscow[b.address] then
        local cell = {x=b.x,z=b.z,houses={{address=b.address,homes=b}}}
        supports,contacts = {},0
        Deck.draw(Frame.new(mesh,cell,b,0),b,1)
        quarters(mesh,cell,0)
        assert(contacts>0,b.address)
        folds = folds+1
        contacts = 0
        quarters(mesh,cell,1)
        assert(contacts==0,b.address)
    end
end
assert(folds==3)

-- The kitchen towels fold over the lip of the stone shelf, on both sides of the street.
for _,number in ipairs({12,14,23}) do
    local address = number.." East Cut Avenue"
    local draw = require("games.linden.klint.quarters.italy")[address]
    for detail=0,1 do
        supports,contacts = {},0
        draw(Frame.new(mesh,origin,origin,detail),{w=17.9})
        assert((contacts>0)==(detail==0),address)
    end
end

-- The Anchor Street workshop has a side entrance. Find the pane under the stencil.
local shop
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.address=="126 Anchor Street" then shop=b end
end
assert(shop)
local pane
function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    if M.isPane(color) and math.min(x,u,a)<0 and math.max(x,u,a)>0 then
        pane = {left=math.min(x,u,a),right=math.max(x,u,a),bottom=math.min(y,v,b),top=math.max(y,v,b),z=z}
    end
end
local k = Frame.new(mesh,origin,origin,0)
k.b,k.panel = shop,Kit.panel
local _,profile = require("games.linden.klint.oldtown.design")(shop)
require("games.linden.klint.oldtown.portals")(k,shop,profile,shop.w,0,0)
assert(pane)
local marks = 0
function mesh:triangle(x,y,z,u,v,w,a,b,c)
    if math.min(y,v,b)>pane.top or math.max(y,v,b)<pane.bottom then return end
    assert(math.min(x,u,a)>pane.left and math.max(x,u,a)<pane.right)
    assert(math.min(y,v,b)>pane.bottom and math.max(y,v,b)<pane.top)
    assert(z==w and z==c and z>pane.z and z-pane.z<0.015)
    assert((u-x)*(b-y)>(v-y)*(a-x))
    marks = marks+1
end
require("games.linden.klint.quarters.ireland")[shop.address](k,shop)
assert(marks==11, "Expected two four-triangle gulls and three paint runs")

-- A cup ring faces up and fits on the narrow stone shelf.
function mesh:triangle(x,y,z,u,v,w,a,b,c)
    assert(y==v and y==b and (w-z)*(a-x)>(u-x)*(c-z))
    assert(math.max(x,u,a)<1.045 and math.max(z,w,c)<0.357)
end
Patina.ring(k,0.83,1.052,0.222,0.106,0)

-- Poster ink stays behind the ribs. Only the curling torn edge may project between them.
local function artwork(draw)
    local faces = {}
    local function point(x,y,z)
        assert(math.abs(x)<2.4 and y>0.6 and y<2.23 and z>0.08)
        if z>0.11 then assert(y>1.17 and y<1.36 and z<0.17) end
    end
    function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
        point(x,y,z)
        point(u,v,w)
        point(a,b,c)
        if z==w and z==c then assert((u-x)*(b-y)>(v-y)*(a-x)) end
        faces[#faces+1] = table.concat({x,y,z,u,v,w,a,b,c,color},",")
    end
    draw(k)
    assert(#faces>0 and #faces<=32)
    return table.concat(faces,"/")
end
local seen = {}
for _,draw in ipairs({Paper.book,Paper.sound,Paper.plane}) do
    local art = artwork(draw)
    assert(not seen[art] and artwork(draw)==art)
    seen[art] = true
end
