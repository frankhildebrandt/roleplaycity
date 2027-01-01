-- The number plate beside the door of a flat.
local Plates = {width=0.2,height=0.13,above=1.56}
local off,room = 0.23,0.45

-- The unbroken stretch of wall around a door that somebody in the hall sees, up to the next corner or window.
local function stretch(plan,d,hall)
    local from,to
    for _,e in ipairs(plan.walls) do
        if e.kind=="wall" and not e.upright and e.at==d.z and e[hall]==d.wall[hall] then
            if e.from~=to then
                if to and to>d.x then break end
                from = e.from
            end
            to = e.to
        end
    end
    for _,o in ipairs(plan.openings) do
        if not o.upright and math.abs(o.line-d.z)<0.01 then
            if o.at<d.x then from = math.max(from,o.at+o.width/2) else to = math.min(to,o.at-o.width/2) end
        end
    end
    return from,to
end

-- The plate hangs beside the latch, on the side of the visitor. Where that wall ends too soon, it moves over to the
-- hinges. Gives its middle and that side.
function Plates.place(plan,d)
    if d.style~="flat" or d.upright then return end
    local out = d.swing>0 and -1 or 1
    local from,to = stretch(plan,d,out<0 and "a" or "b")
    local side,half = -d.corner,d.width/2
    if (side<0 and d.x-from or to-d.x)<half+room then side = -side end
    return d.x+side*(half+off),d.z+(out<0 and d.near or d.far)+out*0.016,out
end

return Plates
