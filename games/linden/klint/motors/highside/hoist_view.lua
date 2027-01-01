local P = "games.linden.klint.motors.highside."
local Hoists,Lift,Machine,Ceiling = require(P.."hoists"),require(P.."lift"),require(P.."machine"),require(P.."ceiling")
local Frame = require("games.linden.scenery.city.frame")
-- The moving half of each lift. The deck carries its machine as one mesh, the linkage below follows the height.
local View = {}
View.__index = View
local origin = {x=0,y=0,z=0,yaw=0}
local near,far = 40,82

function View.new()
    return setmetatable({decks={},links={},shown={}},View)
end

local function mesh(detail,draw)
    local g = Geometry.new()
    draw(Frame.new(g,origin,origin,detail))
    g:upload()
    return g
end

local function deck(self,p,detail)
    local key = p.id*2+detail
    self.decks[key] = self.decks[key] or mesh(detail,function(k)
        Lift.deck(k)
        Machine.draw(k,0,0,p.paint,p.accent,p.off)
    end)
    return self.decks[key]
end

-- Few triangles and only redrawn on the way, so the arms and the hose need no joints of their own.
local function linkage(self,p,detail,height)
    local last = self.links[p.id]
    if last and last.height==height and last.detail==detail then return last.mesh end
    if last then last.mesh:release() end
    local g = mesh(detail,function(k)
        Lift.linkage(k,height)
        Ceiling.hose(k,-0.216,height+0.54,0.94)
    end)
    self.links[p.id] = {mesh=g,height=height,detail=detail}
    return g
end

-- Settle the lifts once per picture. All passes then draw the same ones.
function View:update(world,eye,time,lod)
    Hoists.advance(world,time)
    self.shown = {}
    for _,p in ipairs(Hoists) do
        local distance = math.max(math.abs(p.at.x-eye.x),math.abs(p.at.z-eye.z))
        if distance<far*lod then
            local detail,height = distance<near*lod and 0 or 1,Hoists.height(world,p)
            table.insert(self.shown,{p=p,y=height,deck=deck(self,p,detail),linkage=linkage(self,p,detail,height)})
        end
    end
end

function View:draw(renderer)
    for _,item in ipairs(self.shown) do
        local p = item.p
        renderer:draw(item.linkage,p.at.x,0,p.at.z,p.yaw,0,0)
        renderer:draw(item.deck,p.at.x,item.y,p.at.z,p.yaw,0,0)
    end
end

return View
