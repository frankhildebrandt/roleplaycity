local Corners = require("games.linden.klint.homes.corners")
local Finish = require("games.linden.klint.homes.finish")
local Walls = require("games.linden.klint.homes.walls")
-- The last tread lies level with the top of the wall beside it. The collider stands out so that nobody steps into the wall.
local Masonry = {sill=0.1}

-- Place one box along a wall, either as a visible part or as a collider.
function Masonry.onto(self,e,from,to,low,high,near,far,method,color)
    if to-from<0.005 or high-low<0.005 then return end
    local along,across = (from+to)/2,e.at+(near+far)/2
    if method=="solid" then
        if e.upright then self:solid(across,low,along,far-near,high-low,to-from)
        else self:solid(along,low,across,to-from,high-low,far-near) end
    elseif e.upright then self:part(across,(low+high)/2,along,far-near,high-low,to-from,color)
    else self:part(along,(low+high)/2,across,to-from,high-low,far-near,color) end
end
local onto = Masonry.onto

-- Remember a visible rectangle of wall for whoever dresses the room in front of it.
local function face(self,space,e,from,to,side,depth,low,high,before,after)
    if not self.parts or to-from<0.005 or high-low<0.005 then return end
    self.faces[#self.faces+1] = {space=space,wall=e,from=from,to=to,side=side,depth=depth,low=low,high=high,before=before,after=after}
end

local function interval(at,sign,length)
    return math.min(at,at+sign*length),math.max(at,at+sign*length)
end

-- Skirting and dado on the face that lies this deep on one side of a wall. A lap wraps them around the end.
local function trims(self,space,e,from,to,side,depth,low,high,before,after)
    local _,_,trim,dado = Finish.of(self.building,space)
    local function strip(bottom,above,thick,color)
        local near,far = interval(side*depth,side,thick)
        onto(self,e,from-(before and thick or 0),to+(after and thick or 0),bottom,above,near,far,"part",color)
    end
    strip(low,low+0.09,0.014,trim)
    if dado then
        strip(low+0.09,math.min(high,low+1.18),0.005,dado)
        strip(low+1.18,math.min(high,low+1.21),0.009,trim)
    end
end

-- Each half of a partition shows the finish of its own room, and a skirting board where it meets the floor.
function Masonry.span(self,e,from,to,low,high,floor)
    for side,space in pairs({[-1]=e.a,[1]=e.b}) do
        if Walls.indoor(space) then
            local _,wall = Finish.of(self.building,space)
            local near,far = e.near,e.far
            if e.near<0 and e.far>0 then
                if side<0 then far=0 else near=0 end
            end
            onto(self,e,from,to,low,high,near,far,"part",wall)
            face(self,space,e,from,to,side,Corners.reach(e,side),low,high)
            if floor then trims(self,space,e,from,to,side,Corners.reach(e,side),low,high) end
        end
    end
end

local function corner(self,c,low,high)
    local left,right = interval(c.x,c.sx,c.w)
    local back,front = interval(c.z,c.sz,c.d)
    local ahead,aside = Corners.beside(c.flat,c.sz),Corners.beside(c.upright,c.sx)
    local _,wall = Finish.of(self.building,ahead)
    onto(self,c.flat,left,right,low,high,back-c.z,front-c.z,"part",wall)
    onto(self,c.flat,left,right,low,high+Masonry.sill,back-c.z,front-c.z,"solid")
    trims(self,ahead,c.flat,left,right,c.sz,c.d,low,high,c.sx<0,c.sx>0)
    trims(self,aside,c.upright,back,front,c.sx,c.w,low,high)
    face(self,ahead,c.flat,left,right,c.sz,c.d,low,high,c.sx<0,c.sx>0)
    face(self,aside,c.upright,back,front,c.sx,c.w,low,high)
end

local function cap(self,p,low,high)
    local e = p.wall
    local line = {upright=not e.upright,at=p.sign<0 and e.from or e.to}
    trims(self,p.space,line,e.at+p.near,e.at+p.far,p.sign,0,low,high,p.before,p.after)
    face(self,p.space,line,e.at+p.near,e.at+p.far,p.sign,0,low,high,p.before,p.after)
end

-- Fill the outer quarter where two walls meet and lead the skirting around every end. Top returns the height of a wall.
function Masonry.join(self,walls,top)
    local quarters,ends = Corners.of(walls)
    for _,c in ipairs(quarters) do corner(self,c,self.y,math.max(top(self,c.flat),top(self,c.upright))) end
    for _,p in ipairs(ends) do cap(self,p,self.y,top(self,p.wall)) end
end

return Masonry
