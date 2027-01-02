local Masonry = require("games.linden.klint.houses.masonry")
local Sills = require("games.linden.klint.homes.facade.sills")
local Clapboard = {}
-- A soft shadow as wide as this stays a line from across the street, where a dark and narrow one would break up and flicker.
local exposure,shadow,lift,dusk = 0.15,0.03,0.008,0.74
-- Share of the wall colour that is left where the shadows below the boards are too fine to be drawn.
local blend = 1-(1-dusk)*shadow/exposure

-- The shadow below every board gets lost with the distance, so the plain wall of the far stages takes its tone.
function Clapboard.tone(color,detail)
    return detail>0 and Masonry.shade(color,blend) or color
end

-- Calls draw with each stretch of wall beside the openings that cross this height.
local function stretches(list,y,from,to,draw)
    for _,o in ipairs(list) do
        if y>o.low-shadow and y<o.high then
            draw(from,o.from)
            from = o.to
        end
    end
    draw(from,to)
end

-- Splash water greys single boards above the ground.
local function splashed(row,list,y,from,to,key,color,panel)
    stretches(list,y+exposure/2,from,to,function(a,b)
        local at = a
        for n=1,8 do
            local roll = Masonry.roll(key+row*17+n*41+math.floor(a*9))
            local stop = math.min(b,at+0.5+roll%23*0.09)
            if roll>row*260 then panel(at,stop,y+shadow,y+exposure,Masonry.shade(color,0.74+row*0.06),lift) end
            at = stop
            if at>=b then return end
        end
    end)
end

-- Rain that drips from a sill washes the two boards below it.
local function washed(o,low,key,color,panel)
    local first = math.floor((o.low-Sills.height-0.01-low)/exposure)
    for n=0,1 do
        local y = low+(first-n)*exposure
        local trim = 0.05+n*0.16+Masonry.roll(key+n*31+math.floor(o.from*7))%5*0.03
        panel(o.from+trim,o.to-trim*0.7,y+shadow,math.min(y+exposure,o.low-Sills.height),Masonry.shade(color,0.9+n*0.04),lift)
    end
end

-- Boards cover the corners of the house. Their paint has gone where people and bins brush against them.
local function corners(k,face,low,high,colors,key,panel)
    local half = face.span/2
    for s=-1,1,2 do
        local at = s<0 and -half or half-0.16
        panel(at,at+0.16,low,high,colors.trim,0.03)
        if k.detail==0 and low<0 then
            local roll = Masonry.roll(key+s*53)
            panel(at,at+0.16,low,0.16+roll%5*0.05,Masonry.shade(colors.trim,0.72),0.036)
            panel(s<0 and at or at+0.1,s<0 and at+0.06 or at+0.16,0.5+roll%7*0.06,0.86+roll%11*0.05,Masonry.shade(colors.trim,0.8),0.036)
        end
    end
end

-- Narrow painted boards lie across one face of a storey. Panel takes both ends, the height, a colour and the distance from the wall.
function Clapboard.draw(k,b,face,list,low,high,colors,panel)
    local from,to = face.from or -face.span/2,face.to or face.span/2
    local key = b.seed+math.floor(face.at*13)
    corners(k,face,low,high,colors,key,panel)
    if k.detail>0 then return end
    local line = Masonry.shade(colors.wall,dusk)
    local rows = low<0 and 5 or 0
    for row=1,math.floor((high-low)/exposure) do
        local y = low+row*exposure
        stretches(list,y,from,to,function(a,c) panel(a,c,y,y+shadow,line,lift) end)
        if row>=2 and row<rows then splashed(row-2,list,y,from,to,key,colors.wall,panel) end
    end
    for _,o in ipairs(list) do
        if not o.door then washed(o,low,key,colors.wall,panel) end
    end
end

-- The boards go on across the gable, each row shorter than the one below.
function Clapboard.gable(k,length,depth,y,top,color)
    if k.detail>0 then return end
    local line = Masonry.shade(color,dusk)
    for row=1,math.floor((top-y)/exposure) do
        local at = y+row*exposure
        local span = depth*(1-(at+shadow-y)/(top-y))
        for s=-1,1,2 do k:panel(s*(length/2+lift),at+shadow/2,0,span,shadow,line,true) end
    end
end

return Clapboard
