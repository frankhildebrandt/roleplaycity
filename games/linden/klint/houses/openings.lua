-- The window openings of a street wall between its storeys, either as punched windows, as bands or as tall slots.
-- A cut names the columns of a floor that stay open for a real door.
local Masonry = require("games.linden.klint.houses.masonry")
local Openings = {}

-- The wall left of each opening, numbered from zero, may have a colour of its own. An opening without a colour stays open.
local function lane(face,low,high,bays,tone,glass)
    local k,z,y,h,left = face.kit,face.offset,(low+high)/2,high-low,-face.half
    for i=0,bays.count do
        local right = i==bays.count and face.half or (i-(bays.count-1)/2)*bays.gap-bays.width/2
        k:panel((left+right)/2,y,z,right-left,h,tone(i))
        if i==bays.count then return end
        local color = glass(i+1)
        if color then k:panel(right+bays.width/2,y,z,bays.width,h,color) end
        left = right+bays.width
    end
end

-- Windows and the fields between them stand in slots over the full height. A real door reaches down to its floor.
function Openings.slots(face,bays,low,pane,scheme,cuts)
    local k,z,count,w,h = face.kit,face.offset,bays.count,bays.width,bays.height
    local between,skin = bays.step-h,face.color
    local sill,head = low+between/2,low+bays.floors*bays.step-between/2
    face:fill(sill)
    lane(face,sill,head,bays,function(i)
        local pier = i==0 or i==count or not scheme.stripe or Masonry.stands(i,count,scheme)
        return pier and skin or scheme.stripe
    end,function() end)
    face.bottom = head
    for floor=1,bays.floors do
        local y = low+(floor-0.5)*bays.step
        for i=1,count do
            local x = (i-(count+1)/2)*bays.gap
            if not (cuts and cuts[floor] and cuts[floor][i]) then
                if floor>1 then k:panel(x,y-bays.step/2,z,w,between,scheme.field) end
                k:panel(x,y,z,w,h,pane(floor,i-(count+1)/2))
            end
        end
    end
end

-- Bricklayers closed a few stretches beside the windows anew. Their bricks never match.
local function mended(face,scheme,floor)
    local skin = face.color
    if not scheme.mends then return function() return skin end end
    local key = face.kit.b.seed+math.floor(face.offset*19)+floor*71
    return function(i)
        local pick = Masonry.roll(key+i*37)
        return pick<90 and Masonry.shade(skin,pick<45 and 0.8 or 1.17) or skin
    end
end

-- A floor without any opening joins the plain wall above it.
function Openings.rows(face,bays,low,pane,scheme,cuts,closed)
    local count,gap,w,h = bays.count,bays.gap,bays.width,bays.height
    local skin = face.color
    for floor=1,bays.floors do
        if not (closed and closed(floor)) then
            local y = low+(floor-0.5)*bays.step
            if scheme.ribbon then face.color = scheme.frame
            elseif not scheme.walls and bays.floors>=5 and floor==bays.floors then face.color = scheme.base end
            local open = cuts and cuts[floor]
            if open then
                local sill = y-h/2
                lane(face,face.bottom,sill,bays,function() return face.color end,function(i) return not open[i] and face.color end)
                face.bottom = sill
            end
            face:fill(y-h/2)
            lane(face,y-h/2,y+h/2,bays,mended(face,scheme,floor),function(i)
                return not (open and open[i]) and pane(floor,i-(count+1)/2)
            end)
            face.bottom = y+h/2
            if scheme.ribbon then face:fill(low+floor*bays.step,skin) end
        end
    end
end

return Openings
