local Controls = {}
local metal, black, lens = 0xc3cecb, 0x20292d, 0xadc4c5

-- Keep the horizontal grip centres in vehicle coordinates for the rider's hand targets.
function Controls.bar(g, spec, level, rise, sweep, color, trim)
    local x = spec.gripX
    local y, z = spec.gripY - spec.handleY, spec.gripZ - spec.handleZ
    if level == 2 then
        g:box(0, y, z, 2*x+0.09, 0.036, 0.036, black)
        if rise ~= 0 or sweep ~= 0 then g:tube(0,y-rise,z-sweep, 0,y,z, 0.025,0.021,4,color) end
        return
    end
    local n = level == 0 and 8 or 4
    g:tube(-0.09,y-rise,z-sweep, 0.09,y-rise,z-sweep, 0.017,0.017,n,color)
    for s = -1, 1, 2 do
        local side = s*(x-0.058)
        g:tube(s*0.082,y-rise,z-sweep, side,y,z, 0.017,0.014,n,color)
        g:tube(side,y,z, s*(x+0.041),y,z, 0.019,0.019,n,black)
        if level == 0 then
            g:tube(side,y,z, side+s*0.012,y,z, 0.022,0.022,8,trim)
            g:tube(s*(x+0.037),y,z, s*(x+0.047),y,z, 0.02,0.018,8,trim)
            g:box(side-s*0.012, y, z, 0.039, 0.047, 0.047, black)
            g:box(side-s*0.012, y+0.023, z+0.006, 0.021, 0.008, 0.017, s > 0 and 0xe3492b or trim)
            g:tube(side,y,z, side,y-0.019,z-0.067, 0.011,0.008,6,metal)
            g:tube(side,y-0.019,z-0.067, s*(x+0.059),y-0.025,z-0.05, 0.008,0.006,6,metal)
        end
    end
end

function Controls.mirrors(g, spec, level, paint, round)
    if level == 2 then return end
    local y, z = spec.gripY - spec.handleY, spec.gripZ - spec.handleZ
    for s = -1, 1, 2 do
        local x = s*(spec.gripX-0.076)
        local color = round and metal or black
        g:tube(x,y,z, x,y+0.08,z-0.073, 0.011,0.009,5,color)
        g:tube(x,y+0.08,z-0.073, s*0.364,y+0.154,z-0.111, 0.009,0.009,5,color)
        if round then
            g:tube(s*0.37,y+0.154,z-0.122, s*0.37,y+0.154,z-0.09, 0.046,0.061,12,paint)
            if level == 0 then
                g:tube(s*0.37,y+0.154,z-0.091, s*0.37,y+0.154,z-0.085, 0.055,0.055,12,lens)
            end
        else
            g:oval(s*0.36,y+0.154,z-0.11, 0.075,0.042,0.029,8,black)
            if level == 0 then g:oval(s*0.36,y+0.154,z-0.093, 0.066,0.035,0.016,10,lens) end
        end
    end
end

return Controls
