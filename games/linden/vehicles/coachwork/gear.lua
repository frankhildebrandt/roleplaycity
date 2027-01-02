local black, steel, glass = 0x1d2427, 0x6f7a7e, 0x3df2eddc
-- Equipment for rough country. A model only gets what it names.
local Gear = {}

-- A hoop of tubes behind the cab that keeps the load off the window and carries two lamps: half its width at the foot
-- and at the top, both heights, its place and how far back its braces stand.
function Gear.hoop(body, h)
    local g, n = body.g, body:steps(10, 5)
    for side = -1, 1, 2 do
        g:tube(side*h.foot,h.low,h.z, side*h.top,h.high,h.z-0.03, 0.03,0.03,n,black)
        g:tube(side*h.foot,h.low,h.z+h.brace, side*(h.top+0.02),h.high-0.06,h.z-0.03, 0.024,0.024,n,black)
        if body.near then
            g:oval(side*h.top,h.high,h.z-0.03, 0.033,0.033,0.033,8,black)
            for _, z in ipairs({h.z, h.z+h.brace}) do g:box(side*h.foot,h.low+0.006,z, 0.1,0.02,0.13, black) end
            g:box(side*0.56*h.top,h.high+0.005,h.z+0.02, 0.2,0.1,0.07, black)
            g:box(side*0.56*h.top,h.high+0.005,h.z+0.057, 0.17,0.072,0.006, glass)
        end
    end
    g:tube(-h.top,h.high,h.z-0.03, h.top,h.high,h.z-0.03, 0.03,0.03,n,black)
end

-- The intake for deep water climbs along the right windscreen pillar.
function Gear.snorkel(body)
    local hull, g, n = body.hull, body.g, body:steps(10, 5)
    local function at(t) return hull:at("house", 1.62, t, -0.045) end
    local a, b = at(0.02), at(0.97)
    local foot = hull:at("crown", a[3] - 0.16, 0.3, -0.02)
    g:tube(foot[1],foot[2],foot[3], a[1],a[2],a[3], 0.036,0.034,n,black)
    g:tube(a[1],a[2],a[3], b[1],b[2],b[3], 0.034,0.032,n,black)
    g:box(b[1],b[2]+0.03,b[3]-0.02, 0.1,0.1,0.13, black)
end

-- Steps below the doors: their distance from the middle, both ends and the height.
function Gear.steps(body, s)
    local x, from, to, y = unpack(s)
    for side = -1, 1, 2 do
        body.g:box(side*x,y,(from+to)/2, 0.13,0.045,to-from, black)
        if body.near then
            body.g:box(side*x,y+0.024,(from+to)/2, 0.09,0.006,to-from-0.1, steel)
            for _, z in ipairs({from+0.14, to-0.14}) do body.g:box(side*(x-0.1),y+0.02,z, 0.2,0.03,0.05, black) end
        end
    end
end

function Gear.build(body)
    for name, size in pairs(body.shape.gear) do Gear[name](body, size) end
end

return Gear
