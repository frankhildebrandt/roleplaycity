-- Runs with plain LuaJIT. The real scene draws the club staff through shadows, mirror and main pass.
if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local stub = require("tests.skinned_double").stage()
window = setmetatable({},{__index=function() return function() end end})
local Scene = require("engine.client.scene")
local Shadows = require("engine.client.shadows")
local Avatar = require("games.linden.avatar")
local Fixtures = require("games.linden.scenery.fixtures")

local seen = {}
local animate = Avatar.animate
function Avatar:animate(...)
    seen.moved = seen.moved+1
    return animate(self,...)
end

-- A cone replaces the frustum of a camera, a box around the focus the one of a shadow layer. "queue" holds the
-- contacts until the next main pass takes them, like native/gpu/renderer.cpp.
local function machine()
    local pass,frustum,queue
    local calls = {}
    local function cone(x,y,z,tx,ty,tz)
        local dx,dy,dz = tx-x,ty-y,tz-z
        local length = math.sqrt(dx*dx+dy*dy+dz*dz)
        dx,dy,dz = dx/length,dy/length,dz/length
        return function(px,py,pz,radius)
            local u,v,w = px-x,py-y,pz-z
            local ahead = u*dx+v*dy+w*dz
            return math.sqrt(math.max(0,u*u+v*v+w*w-ahead*ahead))*math.cos(0.9)-ahead*math.sin(0.9)<radius
        end
    end
    function calls.visible(_,...) return frustum(...) end
    function calls.beginLayer(_,_,x,_,z,_,_,_,span)
        pass,frustum = "shadow",function(px,_,pz) return math.abs(px-x)<span/2+3 and math.abs(pz-z)<span/2+3 end
    end
    function calls.beginSpot() return 0,0,0,0,0 end
    function calls.beginLamp() return 0,0,0,0 end
    function calls.beginReflection()
        pass = "mirror"
        return true
    end
    function calls.endReflection() pass = nil end
    function calls.begin(_,...)
        frustum,seen.taken[pass or "main"] = cone(...),queue or 0
        pass,queue = pass or "main",0
    end
    function calls.finish() pass = nil end
    function calls.contact() queue = math.min(32,(queue or 0)+1) end
    function calls.pose() seen[pass] = seen[pass]+1 end
    return stub(calls)
end

local renderer = machine()
local world = {height=function() return 0 end}
local style = {fov=60,sky=0,horizon=0,sun={0.3,0.8,0.2},preview={seconds=0,stamp=9213,light={0.3,0.8,0.2},sun={0.3,0.8,0.2},weather={}},
    scenery={reflection=function() return -1 end}}
local silent = setmetatable({},{__index=function() return function() end end})
local scene = setmetatable({world=world,style=style,renderer=renderer,avatars={},tiles=silent,shadows=Shadows.new(),
    fixtures=Fixtures.new(),scenery=function() end},Scene)

local function frame(eye,target)
    seen = {moved=0,shadow=0,mirror=0,main=0,taken={}}
    style.preview.seconds = style.preview.seconds+1/60
    scene:render({id=0,x=eye.x,z=eye.z},{},{eye=eye,target=target,yaw=math.atan2(target.x-eye.x,eye.z-target.z)},style.preview.seconds)
    return seen
end

local function expect(label,moved,shadow,mirror,main,contacted)
    local text = ("%s: %d moved, %d in shadows, %d mirrored, %d in view, %d contacts"):format(label,seen.moved,
        seen.shadow,seen.mirror,seen.main,seen.taken.main)
    assert(seen.moved==moved and seen.shadow==shadow and seen.mirror==mirror and seen.main==main
        and seen.taken.main==contacted and seen.taken.mirror==0,text)
end

-- Ruby Rooms shows Milo at the bar and Jo at the decks from the same aisle.
local milo,jo = scene.fixtures.bartenders[1].actor,scene.fixtures.djs[1].actor
local aisle = {x=milo.x+3,y=1.6,z=milo.z-3}
local function at(actor) return {x=actor.x,y=1.2,z=actor.z} end

-- The first frame already darkens the floor under Milo. Jo stands well behind the camera.
frame(aisle,at(milo))
expect("bar",1,1,1,1,2)
frame(aisle,at(milo))
expect("bar again",1,1,1,1,2)
-- Milo is just out of view beside the camera, but his shadow may still fall into it.
frame(aisle,at(jo))
expect("decks",2,2,1,1,4)
-- Without a shadow pass nobody outside the picture moves at all.
seen = {moved=0,shadow=0,mirror=0,main=0,taken={}}
style.preview.seconds = style.preview.seconds+1/60
scene:colorPass({id=0},{},{eye=aisle,target=at(jo)},style.preview.seconds,style.preview)
assert(seen.moved==1 and seen.main==1)
renderer:finish()
frame({x=aisle.x,y=1.6,z=aisle.z-3},{x=aisle.x,y=1.6,z=aisle.z-6})
expect("facing the show",0,0,0,0,0)
frame({x=aisle.x,y=120,z=aisle.z},{x=aisle.x,y=0,z=aisle.z-1})
expect("above the roofs",0,0,0,0,0)
frame({x=aisle.x+400,y=1.6,z=aisle.z},at(milo))
expect("another street",0,0,0,0,0)
frame(aisle,at(milo))
expect("back again",1,1,1,1,2)

-- Every club in turn, and one full turn of the camera in the middle of each.
local start,frames,moved = os.clock(),0,0
for i,set in ipairs(scene.fixtures.bartenders) do
    local a,b = set.actor,scene.fixtures.djs[i].actor
    local eye = {x=(a.x+b.x)/2,y=1.6,z=(a.z+b.z)/2}
    for step=1,400 do
        local turn = step*math.pi/200
        frame(eye,{x=eye.x+math.sin(turn),y=1.5,z=eye.z-math.cos(turn)})
        assert(seen.moved<=2 and seen.main<=2 and seen.shadow<=2)
        frames,moved = frames+1,moved+seen.moved
    end
end
Avatar.animate = animate
print(("Klint clubs · staff in shadows, mirror and view moves once, %.2f of 2 people and %.3f ms per frame")
    :format(moved/frames,(os.clock()-start)/frames*1000))
