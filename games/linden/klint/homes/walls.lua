local Kinds = require("games.linden.klint.homes.kinds")
local Walls = {}

function Walls.indoor(space)
    local kind = space and Kinds[space.kind]
    return kind and not kind.outdoor and not kind.closed
end

local function outdoor(space)
    return space and Kinds[space.kind].outdoor
end

-- Split every line where a neighbour begins or ends, then look at both sides of each piece.
local function edges(spaces,upright)
    local lines = {}
    local near,far = upright and "x1" or "z1",upright and "x2" or "z2"
    local low,high = upright and "z1" or "x1",upright and "z2" or "x2"
    local function put(at,space,side)
        local line = lines[at] or {marks={},[1]={},[2]={}}
        lines[at] = line
        line.marks[space[low]],line.marks[space[high]] = true,true
        table.insert(line[side],space)
    end
    for _,space in ipairs(spaces) do
        put(space[near],space,2)
        put(space[far],space,1)
    end
    local function find(list,middle)
        for _,space in ipairs(list) do
            if space[low]<middle and space[high]>middle then return space end
        end
    end
    local result = {}
    for at,line in pairs(lines) do
        local marks = {}
        for mark in pairs(line.marks) do marks[#marks+1] = mark end
        table.sort(marks)
        local previous
        for i=2,#marks do
            local middle = (marks[i-1]+marks[i])/2
            local a,b = find(line[1],middle),find(line[2],middle)
            if previous and previous.a==a and previous.b==b and previous.to==marks[i-1] then previous.to=marks[i]
            else
                previous = {upright=upright,at=at,from=marks[i-1],to=marks[i],a=a,b=b}
                result[#result+1] = previous
            end
        end
    end
    return result
end

-- A stair is only open at its foot. Beside the flight there is always a wall.
local function flank(e)
    return e.upright and (e.a.kind=="stair")~=(e.b.kind=="stair")
end

-- A wall between two flats is thicker than a partition. Outer walls stand entirely on the indoor side.
local function classify(e)
    local a,b = Walls.indoor(e.a),Walls.indoor(e.b)
    if a and b then
        if e.a.open and e.a.open==e.b.open and not flank(e) then return end
        local thick = e.a.unit==e.b.unit and 0.12 or 0.22
        return "wall",-thick/2,thick/2
    elseif a then return "wall",-0.26,0
    elseif b then return "wall",0,0.26
    elseif outdoor(e.a) or outdoor(e.b) then
        if e.a and e.b and (e.a.open and e.a.open==e.b.open or not outdoor(e.a) or not outdoor(e.b)) then return end
        return "rail",-0.04,0.04
    end
end

-- Pair order in a table differs between machines. Sort the pieces so every peer builds the same list.
function Walls.of(plan)
    local result = {}
    for _,upright in ipairs({false,true}) do
        for _,e in ipairs(edges(plan.spaces,upright)) do
            e.kind,e.near,e.far = classify(e)
            if e.kind then result[#result+1] = e end
        end
    end
    table.sort(result,function(p,q)
        if p.upright~=q.upright then return q.upright end
        if p.at~=q.at then return p.at<q.at end
        return p.from<q.from
    end)
    return result
end

function Walls.holds(e,point)
    if (point.upright or false)~=e.upright then return false end
    local on = point.line or e.upright and point.x or not e.upright and point.z
    local along = point.at or e.upright and point.z or not e.upright and point.x
    return math.abs(on-e.at)<0.01 and along>e.from and along<e.to,along
end

-- Both ends of the wall that a door stands in, across all the rooms beside it.
function Walls.run(plan,d)
    local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
    local from,to
    for _,e in ipairs(plan.walls) do
        if e.kind=="wall" and e.upright==d.upright and e.at==on then
            if to==e.from then to = e.to
            elseif not to or to<along then from,to = e.from,e.to end
        end
    end
    return from,to
end

-- How far the walls along one line reach into a space, at most between two marks.
function Walls.depth(plan,space,upright,at,low,high)
    local deep = 0
    for _,e in ipairs(plan.walls) do
        if e.kind=="wall" and e.upright==upright and e.at==at and e.to>(low or -math.huge) and e.from<(high or math.huge) then
            if e.a==space then deep = math.max(deep,-e.near) elseif e.b==space then deep = math.max(deep,e.far) end
        end
    end
    return deep
end

return Walls
