local rubber, groove, wall, rib = 0x262a2d, 0x0d1012, 0x1f2326, 0x2b3033
local white = 0xf6ebd0
local Tyre = {steps = 32, width = 0.33}

-- The closed back of the wheel, the inner flank, a tread with three grooves and the shoulder. The crown is a little higher than both edges.
local tread = {
    {-0.1,0}, {-0.1,0.5,groove}, {-0.24,0.6,groove}, {-0.315,0.80,wall}, {-0.265,0.962,wall}, {-0.21,0.988,rubber},
    {-0.155,0.995,rubber}, {-0.135,0.972,groove}, {-0.115,0.997,groove},
    {-0.018,1,rubber}, {0,0.975,groove}, {0.018,1,groove},
    {0.115,0.997,rubber}, {0.135,0.972,groove}, {0.155,0.995,groove},
    {0.21,0.988,rubber}, {0.265,0.962,rubber}, {0.298,0.925,rubber},
}

-- The flank bulges between shoulder and rim. A raised rib protects the edge of the rim.
local function flank(rows, edge, whitewall)
    local span = 0.925 - edge
    local function row(share, x, colour) rows[#rows+1] = {x, edge+share*span, colour} end
    row(0.78, 0.319, wall)
    row(0.52, Tyre.width, whitewall and white or wall)
    row(0.27, 0.327, whitewall and white or wall)
    row(0.24, 0.322, groove)
    row(0.10, 0.322, rib)
    row(0, 0.302, rib)
end

-- Cuts across the shoulder, where a real tyre drains its tread to the side.
local function sipes(w, steps)
    local half = 0.17*math.pi/steps
    for i = 1, steps do
        local a = (2*i-1)*math.pi/steps
        w:quad(w.point(0.212,0.9895,a-half), w.point(0.212,0.9895,a+half),
               w.point(0.283,0.948,a+half+0.03), w.point(0.283,0.948,a-half+0.03), groove)
    end
end

-- "edge" is the radius where the rubber meets the rim.
function Tyre.build(w, edge, whitewall)
    local rows = {unpack(tread)}
    flank(rows, edge, whitewall)
    w:turn(Tyre.steps, rows)
    sipes(w, Tyre.steps)
end

-- From a distance the tyre keeps its silhouette only. Its back stays closed, as it shows under the car.
function Tyre.simple(w, steps, edge)
    w:turn(steps, {{-0.3,0}, {-0.3,1,groove}, {0.28,1,rubber}, {0.325,edge,wall}})
end

return Tyre
