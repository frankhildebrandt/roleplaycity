local Surface = {}

-- Join neighbouring faces of one part. Test recorders without smoothing keep the flat faces.
function Surface.smooth(k,degrees,draw)
    local start = k.g.smooth and k.g:triangles()
    draw()
    if start then k.g:smooth(degrees,start) end
end

local function face(k,a,b,c,color)
    if a==b or b==c or a==c then return end
    k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
end

-- Rows share their points, so a closed row repeats its first one. The outside is column direction x row direction.
-- A table of colours paints each strip between two columns.
function Surface.skin(k,rows,color,flip)
    for i=2,#rows do
        local a,b = rows[i-1],rows[i]
        if flip then a,b = b,a end
        for j=2,#a do
            local tint = type(color)=="table" and color[j-1] or color
            face(k,a[j-1],a[j],b[j],tint)
            face(k,a[j-1],b[j],b[j-1],tint)
        end
    end
end

local function cap(k,row,color,up)
    for i=3,#row-1 do
        if up then face(k,row[1],row[i-1],row[i],color) else face(k,row[1],row[i],row[i-1],color) end
    end
end

-- A closed rounded rectangle, passed through the given placement.
local function outline(w,d,r,steps,place)
    local row = {}
    for corner=0,3 do
        local u = (corner==0 or corner==3) and w/2-r or r-w/2
        local v = corner<2 and r-d/2 or d/2-r
        for i=0,steps do
            local a = (corner+i/steps)*math.pi/2
            row[#row+1] = place(u+r*math.cos(a),v-r*math.sin(a))
        end
    end
    row[#row+1] = row[1]
    return row
end

-- A box with round corners and soft edges, for upholstery, moulded parts and luggage. The corner radius exceeds the
-- fold and lies in the horizontal plane, or in the XY plane for an upright part. A leaning part shifts along X with its
-- height. Small parts can be plain and bend in fewer steps.
function Surface.pad(k,x,y,z,w,h,d,color,r,fold,shape)
    if k.detail>1 then return k:box(x,y,z,w,h,d,color) end
    shape = shape or {}
    local steps = k.detail>0 and 1 or shape.plain and 2 or 3
    local turns = k.detail>0 and 1 or shape.plain and 1 or 2
    local lean,upright = shape.lean or 0,shape.upright
    local depth,height = upright and h or d,upright and d or h
    local rows = {}
    for side=-1,1,2 do
        for i=0,turns do
            local a = (side<0 and i or turns-i)/turns*math.pi/2
            local inset,t = fold*(1-math.sin(a)),side*(height/2-fold*(1-math.cos(a)))
            rows[#rows+1] = outline(w-2*inset,depth-2*inset,r-inset,steps,function(u,v)
                if upright then return {x+u-lean*v,y-v,z+t} end
                return {x+u+lean*t,y+t,z+v}
            end)
        end
    end
    Surface.smooth(k,50,function()
        Surface.skin(k,rows,color)
        cap(k,rows[1],color,false)
        cap(k,rows[#rows],color,true)
    end)
end

-- Turn a profile of depth, radius and colour around local +Z, from the back to the front. The lowest facet lies flat at
-- the full radius, so a wheel meets the ground with a contact patch at every level of detail.
function Surface.turn(k,x,y,z,profile,steps)
    local rows,colors,scale = {},{},1/math.cos(math.pi/steps)
    for j=2,#profile do colors[j-1] = profile[j][3] end
    for i=1,steps do
        local a = (2*i-1)*math.pi/steps-math.pi/2
        local row = {}
        for j,p in ipairs(profile) do
            local r = p[2]*scale
            row[j] = r==0 and rows[1] and rows[1][j] or {x+r*math.cos(a),y+r*math.sin(a),z+p[1]}
        end
        rows[i] = row
    end
    rows[steps+1] = rows[1]
    Surface.smooth(k,40,function() Surface.skin(k,rows,colors,true) end)
end

-- A square bar between two points. Its open ends disappear in the adjoining parts. The first side of the section lies
-- along X, or along Y for a bar that follows X itself.
function Surface.beam(k,x,y,z,u,v,w,a,b,color)
    local dx,dy,dz = u-x,v-y,w-z
    local ax,ay,az = math.abs(dx),math.abs(dy),math.abs(dz)
    local along = ay>=ax and ay>=az and dy or ax>=az and dx or dz
    if along<0 then x,y,z,u,v,w = u,v,w,x,y,z end
    local function ring(px,py,pz)
        local row = {}
        for i,s in ipairs({-1,1,1,-1}) do
            local t = i<3 and -1 or 1
            local p,q = s*a/2,t*b/2
            if along==dy then row[i] = {px+t*a/2,py,pz+s*b/2}
            elseif along==dx then row[i] = {px,py+p,pz+q}
            else row[i] = {px+p,py+q,pz} end
        end
        row[5] = row[1]
        return row
    end
    Surface.skin(k,{ring(x,y,z),ring(u,v,w)},color)
end

return Surface
