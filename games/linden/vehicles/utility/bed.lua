local Panels = require("games.linden.vehicles.utility.panels")
local quad = require("games.linden.vehicles.surfaces").quad
local liner, rubber, steel = 0x333e43, 0x202c32, 0x6b787b
local front, rear, floor, rim = 0.656, 2.466, 0.711, 1.197

-- Rise over the rear wheels without lifting the whole load floor.
local function tub(g, s, axle, w)
    local last
    for _, p in ipairs({{front-axle,floor}, {-0.439,floor}, {-0.33,0.896}, {-0.188,0.983},
                        {0.188,0.983}, {0.33,0.896}, {0.439,floor}, {rear-axle,floor}}) do
        local z,y = axle+p[1],p[2]
        local row = {{w,rim,z}, {w,y,z}, {0.618,y,z}, {0.618,0.676,z}}
        if last then Panels.join(g, s, last, row, {liner,liner,rubber}) end
        last = row
    end
end

local function guard(g, level, accent)
    local n = level == 0 and 7 or 4
    for s = -1, 1, 2 do
        g:tube(s*0.861,1.178,0.689, s*0.734,1.779,0.61, 0.049,0.045,n,rubber)
        g:tube(s*0.861,1.193,1.215, s*0.738,1.748,0.622, 0.043,0.042,n,rubber)
        if level == 0 then
            g:box(s*0.86,1.207,1.191, 0.119,0.057,0.183, accent)
            g:box(s*0.517,1.785,0.628, 0.184,0.092,0.086, rubber)
            g:box(s*0.517,1.785,0.669, 0.151,0.063,0.016, 0xe9e5d3)
        end
    end
    g:tube(-0.75,1.779,0.61, 0.75,1.779,0.61, 0.045,0.045,n,rubber)
end

return function(g, car, level, accent)
    local w, x = 0.842, level == 2 and 0.842 or 0.618
    local y = level == 2 and 0.906 or floor
    quad(g, {-x,y,front}, {-x,y,rear}, {x,y,rear}, {x,y,front}, liner)
    quad(g, {-w,y,front}, {w,y,front}, {w,rim,front}, {-w,rim,front}, rubber)
    quad(g, {w,y,rear}, {-w,y,rear}, {-w,rim,rear}, {w,rim,rear}, liner)
    for s = -1, 1, 2 do
        if level == 2 then
            Panels.side(g, s, {w,y,rear}, {w,rim,rear}, {w,rim,front}, {w,y,front}, liner)
        else
            tub(g, s, car.axle, w)
        end
        Panels.side(g, s, {0.924,rim,front}, {w,rim,front}, {w,rim,rear}, {0.924,rim,rear}, rubber)
    end
    if level == 2 then return end
    guard(g, level, accent)
    g:box(0,1.016,0.583, 1.842,0.418,0.166, rubber)
    g:box(0,1.201,2.503, 1.734,0.028,0.106, rubber)
    if level == 1 then return end
    for s = -1, 1, 2 do
        g:box(s*0.891,1.206,1.552, 0.111,0.042,1.832, rubber)
        for _, z in ipairs({0.79, 2.289}) do
            g:box(s*0.832,1.065,z, 0.034,0.073,0.118, steel)
            g:box(s*0.811,1.066,z, 0.013,0.038,0.071, rubber)
        end
    end
    for i = -4, 4 do
        local x = i*0.132
        quad(g, {x-0.017,floor+0.009,0.7}, {x-0.017,floor+0.009,2.422},
                {x+0.017,floor+0.009,2.422}, {x+0.017,floor+0.009,0.7}, rubber)
    end
end
