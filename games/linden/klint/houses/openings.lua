-- The window openings of a street wall between its storeys, either as punched windows, as bands or as tall slots.
-- A cut names the columns of a floor that stay open for a real door.
local Openings = {}

local function column(bays,col)
    return math.floor(col+(bays.count+1)/2+0.5)
end

-- Windows and the fields between them stand in slots over the full height. A real door reaches down to its floor.
function Openings.slots(face,bays,low,pane,scheme,cuts)
    local k,z,count,gap,w,h = face.kit,face.offset,bays.count,bays.gap,bays.width,bays.height
    local between = bays.step-h
    local sill,head = low+between/2,low+bays.floors*bays.step-between/2
    face:row((sill+head)/2,head-sill,count,gap,w,function() return false end)
    for floor=1,bays.floors do
        local y = low+(floor-0.5)*bays.step
        for i=1,count do
            local x = (i-(count+1)/2)*gap
            if not (cuts and cuts[floor] and cuts[floor][i]) then
                if floor>1 then k:panel(x,y-bays.step/2,z,w,between,scheme.field) end
                k:panel(x,y,z,w,h,pane(floor,i-(count+1)/2))
            end
        end
    end
end

function Openings.rows(face,bays,low,pane,scheme,cuts)
    local count,gap,w,h = bays.count,bays.gap,bays.width,bays.height
    local skin = face.color
    for floor=1,bays.floors do
        local y = low+(floor-0.5)*bays.step
        if scheme.ribbon then face.color = scheme.frame
        elseif bays.floors>=5 and floor==bays.floors then face.color = scheme.base end
        local open = cuts and cuts[floor]
        if open then
            local sill = y-h/2
            face:row((face.bottom+sill)/2,sill-face.bottom,count,gap,w,function(_,col)
                return not open[column(bays,col)] and face.color
            end)
        end
        face:row(y,h,count,gap,w,function(_,col)
            return not (open and open[column(bays,col)]) and pane(floor,col)
        end)
        if scheme.ribbon then face:fill(low+floor*bays.step,skin) end
    end
end

return Openings
