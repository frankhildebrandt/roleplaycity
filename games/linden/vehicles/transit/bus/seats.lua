local Seats = {}
local shell, frame, cloth, stripe, yellow = 0x1b3c50, 0x2a363b, 0x1f5f80, 0x63b3ab, 0xf2b01e
-- Passenger seats: an upholstered shell on one foot, with a handle at the top. Places match the saloon in seating.lua.

-- The line of the seat from the front edge of the cushion to the top of the back: height, half width, depth and the
-- colour up to the next row.
local profile = {
    {0.395,0.19,-0.235}, {0.452,0.2,-0.215}, {0.455,0.205,-0.02}, {0.47,0.205,0.085}, {0.6,0.204,0.128},
    {0.83,0.204,0.158}, {0.868,0.202,0.163,stripe}, {0.945,0.185,0.172,shell}, {0.985,0.13,0.18,shell},
}

local function back(p) return math.max(0.03, 0.055 - 0.02*math.max(0, p[1]-0.6)) end

local function seat(body, x, y, z)
    local front, rear = {}, {}
    for i, p in ipairs(profile) do
        local low = p[3] < 0.1
        local w, t = p[2], back(p)
        front[i] = {{x-w,y+p[1]-0.006,z+p[3]}, {x-0.6*w,y+p[1]+(low and 0.006 or 0),z+p[3]+(low and 0 or 0.006)},
                    {x+0.6*w,y+p[1]+(low and 0.006 or 0),z+p[3]+(low and 0 or 0.006)}, {x+w,y+p[1]-0.006,z+p[3]}}
        rear[i] = {{x+w,y+p[1]-(low and t or 0),z+p[3]+(low and 0.01 or t)}, {x-w,y+p[1]-(low and t or 0),z+p[3]+(low and 0.01 or t)}}
    end
    body:grid(front, function(i, k) return k == 2 and (profile[i+1][4] or cloth) or shell end, true)
    body:grid(rear, shell, true)
    for i = 1, #profile-1 do
        body:quad(front[i][1], front[i+1][1], rear[i+1][2], rear[i][2], shell)
        body:quad(front[i+1][4], front[i][4], rear[i][1], rear[i+1][1], shell)
    end
    local a, b = front[#front], rear[#rear]
    body:quad(a[1], a[4], b[1], b[2], shell)
    body.g:tube(x,y,z+0.01, x,y+0.41,z+0.01, 0.045,0.035,8,frame)
    body.g:box(x,y+0.012,z+0.01, 0.16,0.024,0.16,frame)
    for side = -1, 1, 2 do body.g:tube(x+side*0.1,y+0.97,z+0.2, x+side*0.1,y+1.03,z+0.205, 0.011,0.011,5,yellow) end
    body.g:tube(x-0.105,y+1.03,z+0.205, x+0.105,y+1.03,z+0.205, 0.012,0.012,6,yellow)
end

-- From afar a seat is its back.
local function simple(body, x, y, z, width)
    local function at(side, h, d) return {x+side*width/2, y+h, z+d} end
    body:quad(at(-1,0.45,0.08), at(1,0.45,0.08), at(1,0.96,0.17), at(-1,0.96,0.17), cloth)
    body:quad(at(1,0.4,0.13), at(-1,0.4,0.13), at(-1,0.96,0.21), at(1,0.96,0.21), shell)
    body:quad(at(-1,0.45,-0.22), at(1,0.45,-0.22), at(1,0.45,0.08), at(-1,0.45,0.08), cloth, false)
end

function Seats.build(body)
    local function row(x, y, z) if body.near then seat(body, x, y, z) else simple(body, x, y, z, 0.4) end end
    for i = 0, 3 do
        local z = -1.12 + i*0.777
        row(-0.864, 0.399, z)
        row(-0.428, 0.399, z)
        if i < 2 then row(0.857, 0.399, z) end
    end
    for side = -1, 1, 2 do
        for i = 0, 2 do row(side*0.826, 0.945, 2.179 + i*0.734) end
        row(side*0.277, 0.945, 3.647)
    end
end

return Seats
