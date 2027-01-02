-- Floor plans of the towers as closed polygons around the middle of the house, clockwise as seen from above.
local Plan = {}

local function moved(plan,x,z)
    for _,p in ipairs(plan) do p[1],p[2] = p[1]+(x or 0),p[2]+(z or 0) end
    return plan
end

function Plan.rect(w,d,x,z)
    local u,v = w/2,d/2
    return moved({{-u,v},{u,v},{u,-v},{-u,-v}},x,z)
end

-- Corners cut off at an angle.
function Plan.chamfer(w,d,c)
    local u,v = w/2,d/2
    return {{-u+c,v},{u-c,v},{u,v-c},{u,-v+c},{u-c,-v},{-u+c,-v},{-u,-v+c},{-u,v-c}}
end

-- Square notches that turn every corner into three.
function Plan.notch(w,d,c,x,z)
    local u,v = w/2,d/2
    return moved({{-u+c,v},{u-c,v},{u-c,v-c},{u,v-c},{u,-v+c},{u-c,-v+c},
        {u-c,-v},{-u+c,-v},{-u+c,-v+c},{-u,-v+c},{-u,v-c},{-u+c,v-c}},x,z)
end

-- Corners rounded in three flat facets.
function Plan.round(w,d,r)
    local list = {}
    for i,corner in ipairs({{1,1},{1,-1},{-1,-1},{-1,1}}) do
        for step=0,3 do
            local a = math.rad(90-90*(i-1)-30*step)
            list[#list+1] = {corner[1]*(w/2-r)+r*math.cos(a),corner[2]*(d/2-r)+r*math.sin(a)}
        end
    end
    return list
end

-- How far an edge shortens at its first and last corner for every metre it moves inwards.
local function mitre(a,b,c)
    local ux,uz,vx,vz = b[1]-a[1],b[2]-a[2],c[1]-b[1],c[2]-b[2]
    local size = math.sqrt((ux*ux+uz*uz)*(vx*vx+vz*vz))
    return (uz*vx-ux*vz)/(size+ux*vx+uz*vz)
end

function Plan.edges(plan)
    local n,list = #plan,{}
    for i=1,n do
        local a,b = plan[i],plan[i%n+1]
        list[i] = {a=a,b=b,first=mitre(plan[(i-2)%n+1],a,b),last=mitre(a,b,plan[(i+1)%n+1])}
    end
    return list
end

-- The same plan with every side moved inwards.
function Plan.inset(plan,by)
    local list = {}
    for i,e in ipairs(Plan.edges(plan)) do
        local dx,dz = e.b[1]-e.a[1],e.b[2]-e.a[2]
        local length = math.sqrt(dx*dx+dz*dz)
        dx,dz = by*dx/length,by*dz/length
        list[i] = {e.a[1]+e.first*dx+dz,e.a[2]+e.first*dz-dx}
    end
    return list
end

-- Width and depth of the box around a plan.
function Plan.size(plan)
    local left,right,back,front = math.huge,-math.huge,math.huge,-math.huge
    for _,p in ipairs(plan) do
        left,right,back,front = math.min(left,p[1]),math.max(right,p[1]),math.min(back,p[2]),math.max(front,p[2])
    end
    return right-left,front-back
end

return Plan
