-- Single surfaces of a wall that stands out in front of its glass. Each is two triangles and shows from one side only.
local Surface = {}

-- Turned frames pass their drawing on. Only the first one knows the mesh.
local function mesh(k)
    while k.parent do k = k.parent end
    return k.g
end

local function blend(k,a,b,c)
    local g = mesh(k)
    if (a==b and b==c) or not (g and g.vertexColors) then return a end
    return g:vertexColors(a,b,c)
end

-- A light or dark shade of a colour that keeps its material.
function Surface.shade(color,share)
    local rest,tone = color-color%0x1000000,0
    for _,unit in ipairs({0x10000,0x100,1}) do
        tone = tone+unit*math.min(255,math.floor(math.floor(color/unit)%256*share))
    end
    return rest+tone
end

-- A stain on a wall keeps the material below it.
function Surface.dye(color,stain)
    return color-color%0x1000000+stain
end

-- A standing field that may change its colour towards the top. It faces away from the middle of the house.
function Surface.sheet(k,x,y,z,w,h,low,high)
    local u,bottom,top = (z<0 and -w or w)/2,y-h/2,y+h/2
    high = high or low
    k:tri(x-u,bottom,z,x+u,bottom,z,x+u,top,z,blend(k,low,low,high))
    k:tri(x-u,bottom,z,x+u,top,z,x-u,top,z,blend(k,low,high,high))
end

-- A corner with a colour of its own at each end of its run, such as the trail of rust below a bolt.
function Surface.tip(k,x,y,z,u,v,a,b,from,to)
    local s = z<0 and -1 or 1
    if (u-x)*(b-y)-(v-y)*(a-x)<0 then s = -s end
    if s>0 then k:tri(x,y,z,u,v,z,a,b,z,blend(k,from,from,to))
    else k:tri(u,v,z,x,y,z,a,b,z,blend(k,from,from,to)) end
end

-- The side of a pier, seen along the wall from the left or the right.
function Surface.flank(k,x,way,z,out,low,high,color)
    local near,far = math.max(z,out),math.min(z,out)
    if way<0 then near,far = far,near end
    k:tri(x,low,near,x,low,far,x,high,far,color)
    k:tri(x,low,near,x,high,far,x,high,near,color)
end

-- The underside of a lintel, which may rise from one end to the other.
function Surface.soffit(k,left,low,right,high,z,out,color)
    local back,front = math.min(z,out),math.max(z,out)
    k:tri(left,low,back,right,high,back,right,high,front,color)
    k:tri(left,low,back,right,high,front,left,low,front,color)
end

function Surface.ledge(k,left,right,y,z,out,color)
    local back,front = math.min(z,out),math.max(z,out)
    k:tri(left,y,back,right,y,front,right,y,back,color)
    k:tri(left,y,back,left,y,front,right,y,front,color)
end

return Surface
