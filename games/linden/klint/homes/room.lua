local Room = {}
Room.__index = Room
local cell,body,shoulder = 0.15,0.44,0.32

-- Free floor of one space without its walls. Everything is measured in the frame of the house.
function Room.new(level,space)
    local self = setmetatable({space=space,rects={},gates={},walls={}},Room)
    local b = level.building
    local function margin(at,outer,open) return open and 0 or math.abs(at-outer)<0.01 and 0.28 or 0.13 end
    self.sides = {
        {name="z1",at=space.z1,low=space.x1,high=space.x2,nx=0,nz=1,yaw=0,outer=-b.d/2},
        {name="z2",at=space.z2,low=space.x1,high=space.x2,nx=0,nz=-1,yaw=math.pi,outer=b.d/2},
        {name="x1",at=space.x1,low=space.z1,high=space.z2,nx=1,nz=0,yaw=math.pi/2,outer=-b.w/2,upright=true},
        {name="x2",at=space.x2,low=space.z1,high=space.z2,nx=-1,nz=0,yaw=-math.pi/2,outer=b.w/2,upright=true},
    }
    for _,side in ipairs(self.sides) do
        side.open = self:neighbours(level.plan,side)
        side.margin = margin(side.at,side.outer,#side.open>0)
        self[side.name] = side.at+(side.nx+side.nz)*side.margin
    end
    self:doors(level.plan)
    self:windows(level.plan)
    return self
end

-- Where a neighbour shares the open key there is no wall to lean against, only a way through.
function Room:neighbours(plan,side)
    local list,space = {},self.space
    if not space.open then return list end
    for _,other in ipairs(plan.spaces) do
        if other~=space and other.open==space.open then
            local touch = side.name=="z1" and other.z2 or side.name=="z2" and other.z1 or side.name=="x1" and other.x2 or other.x1
            local low = math.max(side.low,side.upright and other.z1 or other.x1)
            local high = math.min(side.high,side.upright and other.z2 or other.x2)
            if touch==side.at and high-low>0.2 then list[#list+1] = {low=low,high=high} end
        end
    end
    return list
end

function Room:gate(x,z,w,d)
    self.gates[#self.gates+1] = {x=x,z=z}
    self.rects[#self.rects+1] = {x=x,z=z,w=w,d=d,gate=true}
end

function Room:doors(plan)
    for _,side in ipairs(self.sides) do
        side.taken = {}
        for _,o in ipairs(side.open) do
            local middle = (o.low+o.high)/2
            local x = side.upright and side.at+side.nx*0.3 or middle
            local z = side.upright and middle or side.at+side.nz*0.3
            self:gate(x,z,side.upright and 0.5 or math.min(1.1,o.high-o.low),side.upright and math.min(1.1,o.high-o.low) or 0.5)
            side.taken[#side.taken+1] = {low=o.low,high=o.high}
        end
        for _,d in ipairs(plan.doors) do
            local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
            if (d.upright or false)==(side.upright or false) and math.abs(on-side.at)<0.01 and along>side.low and along<side.high then
                local half,deep = d.width/2+0.08,d.style=="terrace" and 0.8 or d.style=="house" and 1.2 or 1.02
                local x = side.upright and side.at+side.nx*deep/2 or along
                local z = side.upright and along or side.at+side.nz*deep/2
                self:gate(x,z,side.upright and deep or 2*half,side.upright and 2*half or deep)
                side.taken[#side.taken+1] = {low=along-half,high=along+half}
            end
        end
    end
end

function Room:windows(plan)
    for _,side in ipairs(self.sides) do
        side.windows = {}
        for _,o in ipairs(plan.openings) do
            if o.space==self.space and (o.upright or false)==(side.upright or false) and math.abs(o.line-side.at)<0.01 then
                side.windows[#side.windows+1] = {low=o.at-o.width/2,high=o.at+o.width/2}
            end
        end
    end
end

function Room:free(x,z,w,d,ignore)
    if x-w/2<self.x1-0.001 or x+w/2>self.x2+0.001 or z-d/2<self.z1-0.001 or z+d/2>self.z2+0.001 then return false end
    for _,r in ipairs(self.rects) do
        if not (ignore and r.soft) and math.abs(r.x-x)*2<r.w+w-0.002 and math.abs(r.z-z)*2<r.d+d-0.002 then return false end
    end
    return true
end

function Room:clear(side,low,high,tall)
    for _,span in ipairs(side.taken) do
        if low<span.high and high>span.low then return false end
    end
    for _,span in ipairs(tall and side.windows or {}) do
        if low<span.high and high>span.low then return false end
    end
    return true
end

-- Mark every grid point where nobody can stand, because a wall or a piece of furniture is too close.
function Room:raster()
    local columns,rows = math.floor((self.x2-self.x1)/cell)+1,math.floor((self.z2-self.z1)/cell)+1
    local closed,stride = {},rows+1
    for i=0,columns do
        local x = self.x1+i*cell
        local wall = x<self.x1+shoulder or x>self.x2-shoulder
        for j=0,rows do
            local z = self.z1+j*cell
            closed[i*stride+j] = wall or z<self.z1+shoulder or z>self.z2-shoulder
        end
    end
    for _,r in ipairs(self.rects) do
        if not r.gate and not r.soft then
            local w,d = r.w/2+body,r.d/2+body
            for i=math.max(0,math.ceil((r.x-w-self.x1)/cell)),math.min(columns,math.floor((r.x+w-self.x1)/cell)) do
                if math.abs(r.x-self.x1-i*cell)<w then
                    for j=math.max(0,math.ceil((r.z-d-self.z1)/cell)),math.min(rows,math.floor((r.z+d-self.z1)/cell)) do
                        if math.abs(r.z-self.z1-j*cell)<d then closed[i*stride+j] = true end
                    end
                end
            end
        end
    end
    return closed,columns,rows
end

-- The free grid point next to a door, no further away than one step.
function Room:threshold(gate,closed,columns,rows)
    local best,distance = nil,0.16
    local u,v = (gate.x-self.x1)/cell,(gate.z-self.z1)/cell
    for i=math.max(0,math.floor(u-3)),math.min(columns,math.ceil(u+3)) do
        for j=math.max(0,math.floor(v-3)),math.min(rows,math.ceil(v+3)) do
            local dx,dz = self.x1+i*cell-gate.x,self.z1+j*cell-gate.z
            local d = dx*dx+dz*dz
            if d<distance and not closed[i*(rows+1)+j] then best,distance = i*(rows+1)+j,d end
        end
    end
    return best
end

-- Walk a coarse grid between all doors. A piece that cuts one of them off is not placed.
function Room:passable()
    if #self.gates<1 then return true end
    local closed,columns,rows = self:raster()
    local start = self:threshold(self.gates[1],closed,columns,rows)
    if not start then return false end
    local stride,seen,queue,head = rows+1,{[start]=true},{start},1
    local function visit(at)
        if not seen[at] and not closed[at] then seen[at],queue[#queue+1] = true,at end
    end
    while queue[head] do
        local at = queue[head]
        local i,j = math.floor(at/stride),at%stride
        head = head+1
        if i<columns then visit(at+stride) end
        if i>0 then visit(at-stride) end
        if j<rows then visit(at+1) end
        if j>0 then visit(at-1) end
    end
    for g=2,#self.gates do
        local goal = self:threshold(self.gates[g],closed,columns,rows)
        if not goal or not seen[goal] then return false end
    end
    return #queue>3
end

return Room
