local cream = 0xffedc4

-- Turn the fabric back under the canopy so its hem is visible from the shop door too.
local function hem(k, a, b, front, color)
    local inset = (b-a)*0.231
    local z, top = front, 2.833
    if b < a then z, top = front-0.024, 2.794 end
    k:tri(a,2.681,front, b,2.681,front, b,top,z, color)
    k:tri(a,2.681,front, b,top,z, a,top,z, color)
    k:tri(a,2.681,front, a+inset,2.593,front, b-inset,2.593,front, color)
    k:tri(a,2.681,front, b-inset,2.593,front, b,2.681,front, color)
end

-- Cut the canvas into adjacent strips. Share every seam, including the scalloped lower edge.
local function strip(k, a, b, back, front, color)
    k:tri(a,3.126,back, a,2.833,front, b,2.833,front, color)
    k:tri(a,3.126,back, b,2.833,front, b,3.126,back, color)
    k:tri(a,3.08,back, b,2.787,front, a,2.787,front, color)
    k:tri(a,3.08,back, b,3.08,back, b,2.787,front, color)
    k:hem(2.794, function()
        hem(k, a, b, front, color)
        hem(k, b, a, front, color)
    end)
end

local function edge(k, x, a, bottom, b, top, color)
    k:tri(x,bottom,a, x,top,b, x,top+0.046,b, color)
    k:tri(x,bottom,a, x,top+0.046,b, x,bottom+0.046,a, color)
end

return function(k, x, z, width, paint, striped)
    local back, front = z+0.125, z+1.395
    if not striped or k.detail == 1 then
        k:box(x,2.962,z+0.761, width,0.076,1.31,paint,0,0.228)
        k:hem(2.829, function()
            k:box(x,2.725,front, width-0.014,0.208,0.055,paint)
            if k.detail == 0 then k:panel(x,2.66,front+0.042, width-0.04,0.044,cream) end
        end)
    else
        local n = 2*math.floor(width/0.61)+1
        for i = 1, n do
            local a, b = x+((i-1)/n-0.5)*width, x+(i/n-0.5)*width
            strip(k, a, b, back, front, i%2 == 0 and cream or paint)
        end
        edge(k, x-width/2, back, 3.08, front, 2.787, paint)
        edge(k, x+width/2, front, 2.787, back, 3.08, paint)
    end
    if k.detail > 0 then return end
    for s = -1, 1, 2 do
        local u = x + s*(width/2-0.08)
        k:tube(u,2.63,z+0.152, u,2.784,front-0.038, 0.026,0.026,4, k.iron)
    end
end
