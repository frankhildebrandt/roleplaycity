local satin, burnt, soot = 0x3db4bcc0, 0x3d6a7fc4, 0x0c1013
-- "reach" is how far the mouth lies behind the "ends" of a mount.
local Tailpipe = {reach = 0.092}

-- A tube with a rolled lip and a dark mouth. It reaches through the skin of a kit.
local function pipe(g, x, y, z, radius, tint)
    local rows = {{-0.16,radius*0.94}, {0.07,radius*0.96,tint}, {0.084,radius,tint}, {Tailpipe.reach,radius*0.96,tint},
                  {0.090,radius*0.86,tint}, {0.075,radius*0.82,tint}, {0.054,radius*0.80,soot}, {0.054,0,soot}}
    local last
    for i = 0, 20 do
        local a, ring = i*math.pi/10, {}
        for j, p in ipairs(rows) do
            ring[j] = {x + p[2]*math.cos(a), y + p[2]*math.sin(a), z + p[1]}
            if last and j > 1 then
                local u, v, w, t = last[j-1], ring[j-1], ring[j], last[j]
                g:triangle(u[1],u[2],u[3], v[1],v[2],v[3], w[1],w[2],w[3], p[3])
                if p[2] > 0 then g:triangle(u[1],u[2],u[3], w[1],w[2],w[3], t[1],t[2],t[3], p[3]) end
            end
        end
        last = ring
    end
end

-- One on each side, one big one on the right, or a burnt pair on each side.
function Tailpipe.build(g, mount, choice)
    local x, y = unpack(mount.pipe)
    if choice == 2 then return pipe(g, x, y, mount.ends, 0.07, satin) end
    for side = -1, 1, 2 do
        if choice == 1 then
            pipe(g, side*x, y, mount.ends, 0.05, satin)
        else
            for i = -1, 1, 2 do pipe(g, side*x + i*0.056, y, mount.ends, 0.046, burnt) end
        end
    end
end

return Tailpipe
