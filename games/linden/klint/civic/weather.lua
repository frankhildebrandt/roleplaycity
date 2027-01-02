-- Traces of rain and soot on public walls. Every trace fades into the colour of the wall behind it, so none has a rim.
-- They are opaque and belong on closed masonry, never in front of a pane.
local Weather = {}

local function mix(k,a,b,c)
    return k.g.vertexColors and k.g:vertexColors(a,b,c) or b
end

-- A wash across the whole width, dark at one edge and gone at the other. A negative height lets it climb.
function Weather.wash(k,x,y,z,w,h,stain,wall)
    local a,b = x-w/2,x+w/2
    if h>0 then
        k:tri(a,y-h,z,b,y-h,z,b,y,z,mix(k,wall,wall,stain))
        k:tri(a,y-h,z,b,y,z,a,y,z,mix(k,wall,stain,stain))
    else
        k:tri(a,y,z,b,y,z,b,y-h,z,mix(k,stain,stain,wall))
        k:tri(a,y,z,b,y-h,z,a,y-h,z,mix(k,stain,wall,wall))
    end
end

-- Water runs down below one point of a ledge.
function Weather.streak(k,x,y,z,w,h,stain,wall)
    local foot = x+w*0.18
    k:tri(x-w/2,y,z,foot,y-h,z,x,y,z,mix(k,wall,wall,stain))
    k:tri(x,y,z,foot,y-h,z,x+w/2,y,z,mix(k,stain,wall,wall))
end

-- Uneven streaks below a long ledge. The seed decides the places, so some stretches stay clean. Neighbours may overlap and
-- take turns in two planes.
function Weather.runs(k,x,y,z,w,count,length,seed,stain,wall)
    for i=1,count do
        local n = (seed*7+i*i*5+i*3)%13
        if n>2 then
            Weather.streak(k,x+w*((i-0.5+(n%5-2)*0.14)/count-0.5),y,z+i%2*0.003,0.24+n*0.05,length*(0.35+n*0.06),stain,wall)
        end
    end
end

return Weather
