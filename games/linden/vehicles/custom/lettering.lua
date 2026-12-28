-- Block lettering on a five-by-seven grid. The last coordinate shears diagonal strokes.
local left, right = {0,0,1.24,7}, {3.76,0,5,7}
local top, mid, foot = {0,5.8,5,7}, {0,2.9,5,4.1}, {0,0,5,1.2}
local upright, rise, fall = {3.76,3,5,7}, {0,0,1.44,7,3.56}, {3.56,0,5,7,-3.56}
local letters = {
    A = {{0,0,1.35,7,1.6}, {3.65,0,5,7,-1.6}, {0.91,2.1,4.09,3.28}},
    D = {left, {0,0,3.75,1.2}, {0,5.8,3.75,7}, {3.75,1,5,6},
         {2.42,0,3.75,1.2,1.25}, {3.67,5.8,5,7,-1.25}},
    E = {left, top, mid, foot},
    I = {{1.86,0,3.14,7}, {0.7,0,4.3,1.2}, {0.7,5.8,4.3,7}},
    K = {left, {0.41,2.9,2,7,3}, {3.34,0,5,4.2,-2.86}},
    L = {left, foot},
    N = {left, right, fall},
    O = {left, right, top, foot},
    P = {left, top, mid, upright},
    R = {left, top, mid, upright, {3.52,0,5,3,-2.39}},
    S = {top, mid, foot, {0,3,1.24,7}, {3.76,0,5,4}},
    T = {top, {1.86,0,3.14,7}},
    W = {left, right, {0,0,1.26,4,1.85}, {3.74,0,5,4,-1.85}},
    X = {rise, fall},
    Z = {top, foot, rise},
}

return function(panel, text, ink, width)
    local pitch = 6.54
    local scale = width/((#text-1)*pitch+5)
    for i = 1, #text do
        local x = (1-width)/2 + (i-1)*pitch*scale
        for _, line in ipairs(letters[text:sub(i,i)]) do
            panel:bar(ink, x+line[1]*scale,0.143+line[2]*0.102,
                      x+line[3]*scale,0.143+line[4]*0.102,(line[5] or 0)*scale)
        end
    end
end
