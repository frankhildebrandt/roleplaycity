local M = require("games.linden.scenery.materials")
-- Use one thin pane even in deep transoms so litWindows merges its two faces.
local Glass = {thickness=0.038}

-- clearPane uses only luminance. Two small, balanced chroma offsets mark the
-- pane's role for windows.vs independently of how clear the glass looks.
local function pane(tone,kind)
    assert(type(tone)=="number" and tone>=kind and tone<=255-2*kind and tone%1==0,"Invalid glass tone")
    return M.pane+(tone+2*kind)*0x10000+(tone-kind)*0x100+tone
end

-- A balustrade or partition can pass an existing view but has no sky of its own.
function Glass.screen(tone)
    return pane(tone,1)
end

-- Solar control glazing on a full-height facade admits a share of the sky.
function Glass.solar(tone)
    return pane(tone,2)
end

-- Recess the glass and its channels inside the full frame used for collision.
-- The sill spans both 12 mm rebates where the two storeys meet.
function Glass.framed(k,part)
    local x,y,z,w,h,d,color = unpack(part)
    local side = w<d
    local function strip(at,height,depth,finish)
        k:box(x,at,z,side and depth or w,height,side and d or depth,finish)
    end
    for sign=-1,1,2 do strip(y+sign*h/2,0.048,0.06,part.channel) end
    strip(y,h,Glass.thickness,color)
end

return Glass
