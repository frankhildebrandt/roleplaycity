local Walkable = {}
Walkable.__index = Walkable
local ceil,floor,max,min = math.ceil,math.floor,math.max,math.min
local shoulder,beside = 0.32,0.065
-- Half the way between two pieces and the raster to measure it. Small working rooms are planned more tightly.
local usual,grains = {body=0.44,cell=0.15,step=0.05},{bath={body=0.40,cell=0.08,step=0.03},kitchen={body=0.4,cell=0.1,step=0.05}}

function Walkable.grain(kind) return grains[kind] or usual end

-- The raster only holds places that are far enough from the walls. One stamp per question saves clearing it.
function Walkable.new(x1,x2,z1,z2,grain)
    local left,front = x1+shoulder,z1+shoulder
    local columns = max(0,floor((x2-shoulder-left)/grain.cell)+1)
    local rows = max(0,floor((z2-shoulder-front)/grain.cell)+1)
    local self = setmetatable({x=left,z=front,columns=columns,rows=rows,grain=grain,stamp=0,closed={},seen={},queue={}},Walkable)
    for at=1,columns*rows do self.closed[at],self.seen[at] = 0,0 end
    return self
end

-- Mark every place where somebody would touch this piece of furniture.
function Walkable:block(r)
    local cell,body,rows = self.grain.cell,self.grain.body-0.0001,self.rows
    local first,last = max(0,ceil((r.x-r.w/2-body-self.x)/cell)),min(self.columns-1,floor((r.x+r.w/2+body-self.x)/cell))
    local low,high = max(0,ceil((r.z-r.d/2-body-self.z)/cell)),min(rows-1,floor((r.z+r.d/2+body-self.z)/cell))
    for i=first,last do
        for at=i*rows+low+1,i*rows+high+1 do self.closed[at] = self.stamp end
    end
end

-- The free place next to a point, no further away than this squared distance.
function Walkable:nearest(p,distance)
    local cell,rows,span,best = self.grain.cell,self.rows,math.sqrt(distance),nil
    for i=max(0,ceil((p.x-span-self.x)/cell)),min(self.columns-1,floor((p.x+span-self.x)/cell)) do
        for j=max(0,ceil((p.z-span-self.z)/cell)),min(rows-1,floor((p.z+span-self.z)/cell)) do
            local dx,dz = self.x+i*cell-p.x,self.z+j*cell-p.z
            local d,at = dx*dx+dz*dz,i*rows+j+1
            if d<distance and self.closed[at]~=self.stamp then best,distance = at,d end
        end
    end
    return best
end

-- Every group needs one free place, otherwise nobody has to walk.
function Walkable:targets(groups,distance,list)
    for _,points in ipairs(groups) do
        local places = {}
        for _,p in ipairs(points) do places[#places+1] = self:nearest(p,distance) end
        if #places==0 then return false end
        list[#list+1] = places
    end
    return true
end

function Walkable:flood(start)
    local rows,stamp,closed,seen,queue = self.rows,self.stamp,self.closed,self.seen,self.queue
    local total,head,count = rows*self.columns,1,1
    queue[1],seen[start] = start,stamp
    while head<=count do
        local at = queue[head]
        head = head+1
        local column = (at-1)%rows
        for side=1,4 do
            local to = side==1 and at+rows or side==2 and at-rows or side==3 and (column<rows-1 and at+1 or 0) or (column>0 and at-1 or 0)
            if to>0 and to<=total and seen[to]~=stamp and closed[to]~=stamp then
                count = count+1
                queue[count],seen[to] = to,stamp
            end
        end
    end
    return count
end

-- Walk between all gates and to every piece somebody wants to use.
function Walkable:connects(rects,gates,goals)
    if #gates==0 then return true end
    self.stamp = self.stamp+1
    for _,r in ipairs(rects) do
        if not r.gate then self:block(r) end
    end
    local list = {}
    if not self:targets(gates,self.grain.step,list) or not self:targets(goals,beside,list) then return false end
    if self:flood(list[1][1])<4 then return false end
    for _,places in ipairs(list) do
        local met
        for _,at in ipairs(places) do met = met or self.seen[at]==self.stamp end
        if not met then return false end
    end
    return true
end

-- Whether the last walk came to this point.
function Walkable:reaches(p)
    local at = self:nearest(p,self.grain.step)
    return at and self.seen[at]==self.stamp
end

return Walkable
