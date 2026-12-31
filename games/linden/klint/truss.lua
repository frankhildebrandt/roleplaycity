local Truss = {}
local chord,web,foot = 0.51,0.23,0.3
local tip,pier = 76,40

-- The upper chord rises over the river piers and bends only where a post or two diagonals hold it.
function Truss.height(x)
    return 8+7*math.max(0,1-math.abs(math.abs(x)-pier)/30)
end

-- The end post thins towards its foot, so it keeps clear of the pavement beside it.
local function raker(k,sign,z,color)
    local y = Truss.height(tip)
    k:tube(80*sign,foot,z,tip*sign,y,z,0.3,chord,6,color)
    k:box(tip*sign,y,z,1.12,1.12,1.06,color)
end

-- A post stands on every lower node. The heaviest ones carry the load down to the river piers.
local function post(k,x,z,color)
    k:rod(x,foot,z,x,Truss.height(x),z,math.abs(x)==pier and 0.3 or 0.15,color)
    if k.detail<3 then k:box(x,0.73,z,1.3,0.58,0.5,color) end
end

-- One panel spans four metres from x. Its left node belongs to it, so a panel at a tile border draws nothing twice.
function Truss.panel(k,x,z,color)
    local a,c = Truss.height(x),Truss.height(x+4)
    if x==-80 then return raker(k,-1,z,color) end
    if x==tip then return raker(k,1,z,color) end
    k:rod(x,a,z,x+4,c,z,chord,color,6)
    if x%8==0 then
        k:rod(x,foot,z,x+4,c,z,web,color)
        post(k,x,z,color)
    else k:rod(x,a,z,x+4,foot,z,web,color) end
end

-- Struts brace both sides against each other above every post and close the portal at each end.
function Truss.strut(k,x,width,color)
    if x%8==0 and x>-80 or math.abs(x)==tip then
        k:box(x,Truss.height(x),0,0.45,0.68,width,color)
    end
end

return Truss
