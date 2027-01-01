-- Visible rectangles of wall, as the masonry leaves them between doors and windows. Each one knows its room, the wall it
-- lies on, its span along that wall and how deep the wall reaches into the room.
local Faces = {}
-- Paint and joints this thin show no edge, two triangles are enough for them.
local skin = 0.013

local function sheet(mesh,f,low,high,from,to,thick,color)
    local across = f.wall.at+f.side*(f.depth+thick)
    if (f.side>0)==f.wall.upright then from,to = to,from end
    if f.wall.upright then
        mesh:triangle(across,low,from,across,low,to,across,high,to,color)
        mesh:triangle(across,low,from,across,high,to,across,high,from,color)
    else
        mesh:triangle(from,low,across,to,low,across,to,high,across,color)
        mesh:triangle(from,low,across,to,high,across,from,high,across,color)
    end
end

-- A flat strip on one rectangle. It is cut where the rectangle ends and wraps around free corners.
function Faces.strip(mesh,f,low,high,thick,color,from,to)
    low,high = math.max(low,f.low),math.min(high,f.high)
    from,to = math.max(from or -math.huge,f.from-(f.before and thick or 0)),math.min(to or math.huge,f.to+(f.after and thick or 0))
    if high-low<0.004 or to-from<0.004 then return end
    if thick<skin then return sheet(mesh,f,low,high,from,to,thick,color) end
    local along,across = (from+to)/2,f.wall.at+f.side*(f.depth+thick/2)
    if f.wall.upright then mesh:box(across,(low+high)/2,along,thick,high-low,to-from,color)
    else mesh:box(along,(low+high)/2,across,to-from,high-low,thick,color) end
end

-- Upright strips with the same rhythm on every rectangle of a wall, so a pattern runs on above doors and windows.
function Faces.upright(mesh,f,low,high,thick,color,pitch,width,offset)
    local first = math.ceil((f.from-(offset or 0))/pitch)
    for i=first,math.floor((f.to-(offset or 0))/pitch) do
        local along = i*pitch+(offset or 0)
        Faces.strip(mesh,f,low,high,thick,color,along-width/2,along+width/2)
    end
end

return Faces
