-- Five Points has a single centre on the map. The street meshes stop at the edge of its apron.
local Points = {x=40,z=12773.75,y=0,yaw=0,radius=18,star=true}

function Points.connect(lanes)
    for _,lane in ipairs(lanes) do
        if lane.name=="Anchor Street" or lane.name=="Dry Dock Lane" then
            local joined,points = false,{}
            for _,p in ipairs(lane.points) do
                if (p.x-Points.x)^2+(p.z-Points.z)^2>20^2 then
                    points[#points+1] = p
                elseif not joined then
                    points[#points+1],joined = Points,true
                end
            end
            lane.points = points
        end
    end
end

-- Keep the physical carriageway and the kerb sweep on the same trimmed segments.
function Points.split(lanes)
    local arms,streets = {},{}
    local function endPoint(p)
        local x,z = p.x-Points.x,p.z-Points.z
        local angle = math.atan2(z,x)
        arms[#arms+1] = angle
        return {x=Points.x+Points.radius*math.cos(angle),z=Points.z+Points.radius*math.sin(angle),mouth=true}
    end
    for _,lane in ipairs(lanes) do
        local path = {}
        local function finish()
            streets[#streets+1] = {points=path,style=lane.style,name=lane.name}
            path = {}
        end
        for i,p in ipairs(lane.points) do
            if p==Points then
                if i>1 then
                    path[#path+1] = endPoint(lane.points[i-1])
                    finish()
                end
                path[1] = endPoint(lane.points[i+1])
            else
                path[#path+1] = p
            end
        end
        finish()
    end
    assert(#arms==5)
    table.sort(arms)
    return streets,arms
end

return Points
