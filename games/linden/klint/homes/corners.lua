local Corners = {}

-- Collect the walls around every node, in the order of the list so that every peer finds the same corners. A wall is
-- filed under 1 when its far end lies here and under -1 when it starts here.
local function nodes(walls)
    local list,known = {},{}
    local function put(e,along,sign)
        local x,z = e.upright and e.at or along,e.upright and along or e.at
        local key = x.."/"..z
        local node = known[key]
        if not node then
            node = {x=x,z=z,count=0,flat={},upright={}}
            known[key],list[#list+1] = node,node
        end
        node[e.upright and "upright" or "flat"][sign] = e
        node.count = node.count+1
    end
    for _,e in ipairs(walls) do
        if e.kind=="wall" then
            put(e,e.from,-1)
            put(e,e.to,1)
        end
    end
    return list
end

local function only(line)
    local sign = line[1] and 1 or -1
    return line[sign],sign
end

function Corners.reach(e,side)
    return side<0 and -e.near or e.far
end
local reach = Corners.reach

function Corners.beside(e,side)
    return side<0 and e.a or e.b
end

-- Two walls that meet at a right angle leave the quarter behind both ends open. It has no depth towards the street.
local function quarter(node)
    local flat,sx = only(node.flat)
    local upright,sz = only(node.upright)
    if not flat or not upright then return end
    local w,d = reach(upright,sx),reach(flat,sz)
    if w>0 and d>0 then return {x=node.x,z=node.z,w=w,d=d,flat=flat,upright=upright,sx=sx,sz=sz} end
end

-- A thick wall that goes on as a thinner one shows a strip of its end, unless another wall covers that side.
local function step(line,across,ends)
    if not line[1] or not line[-1] then return end
    for side=-1,1,2 do
        local before,behind = reach(line[1],side),reach(line[-1],side)
        local sign,thin,thick = before>behind and 1 or -1,math.min(before,behind),math.max(before,behind)
        if not across[-side] and thin>0 and thick>thin then
            local near,far = math.min(side*thin,side*thick),math.max(side*thin,side*thick)
            ends[#ends+1] = {wall=line[sign],sign=sign,space=Corners.beside(line[sign],side),
                near=near,far=far,before=side<0,after=side>0}
        end
    end
end

-- Return the open quarters of all corners and the wall ends that stay visible in a room.
function Corners.of(walls)
    local quarters,ends = {},{}
    for _,node in ipairs(nodes(walls)) do
        if node.count==1 then
            local e,sign = only(next(node.flat) and node.flat or node.upright)
            ends[#ends+1] = {wall=e,sign=sign,space=e.a,near=e.near,far=e.far,before=true,after=true}
        elseif node.count==2 then quarters[#quarters+1] = quarter(node) end
        step(node.flat,node.upright,ends)
        step(node.upright,node.flat,ends)
    end
    return quarters,ends
end

return Corners
