-- The curves and places of the city bus. Its hull is the same as that of the cars, see docs/karosserie.md, with one
-- wall from the sill to the gutter. Places on the side count Z and the height, on both ends X and the height.
return {
    width = 1.165, front = -4.21, rear = 4.2, corner = 0.27, low = 0.25, plastic = 0x3d262f35, dense = true,
    bow = {front = 0.075, rear = 0.03},
    flank = {{0.25,0.03}, {0.42,0}, {1.02,0}, {1.7,0.012}, {2.46,0.05}},
    nose = {{0.25,0.055}, {0.36,0.006}, {0.5,0}, {0.8,0.008}, {1.04,0.026}, {1.7,0.078}, {2.46,0.17}},
    tail = {{0.25,0.06}, {0.42,0.008}, {0.6,0}, {1.2,0.006}, {2.46,0.075}},
    taper = {{-4.21,0}, {4.2,0}}, crease = {{-5,9}, {5,9}}, top = {{-5,2.46}, {5,2.46}},
    ledge = {{-4.21,0.34}, {-3.4,0.3}, {3.4,0.3}, {4.2,0.34}},
    hood = {{-4.1,2.68}, {-3.75,2.745}, {-3.2,2.795}, {-2.7,2.8}, {3.3,2.8}, {3.75,2.77}, {4.1,2.72}},
    eaves = {{-5,2.46}, {5,2.46}}, camber = {{-5,0}, {5,0}},
    shoulder = {lean = 0, bend = 0},
    -- The line where the rounded edge of the roof arrives on top.
    edge = {half = 0.83, front = -3.72, rear = 3.8, round = 0.24},
    arch = {radius = 0.482, flare = 0, reach = 0.1, inner = 0.53},
    bonnet = {rear = -99}, boot = {front = -99, heel = 0, half = 1.165, crown = 0.03}, gate = {}, roof = {},
    -- The windows lie between both edges of this band, the skirt ends at its hem. A bright line runs below the windows.
    band = {1.04, 2.46}, hem = 0.445, line = {0.972, 1.022},
    -- Borders of the windows on each side from front to rear, with the two entrances on the right.
    left = {{-3.93,-2.833}, {-2.833,-1.642}, {-1.642,-0.035}, {-0.035,1.546}, {1.546,2.73}, {2.73,3.6}},
    right = {{-2.732,-1.642}, {-1.642,0.171}, {1.617,2.73}, {2.73,3.6}},
    portals = {{-3.876,-2.732}, {0.171,1.617}},
    leaf = {0.41, 2.42},
    -- The sheets below the windows with the joints of their flaps, and the way of the bright line.
    panels = {
        left = {{-3.93,-2.662, joints = {}}, {-1.698,1.698, joints = {-0.85,0,0.85}, dunes = true}, {2.662,3.93, joints = {3.3}, dunes = true}},
        right = {{-2.732,-2.662}, {-1.698,0.171, joints = {-0.85}, dunes = "open"}, {1.617,1.698}, {2.662,3.93, joints = {3.3}, dunes = true}},
    },
    lines = {left = {{-3.93,3.93}}, right = {{-2.732,0.171}, {1.617,3.93}}},
    windscreen = {x = 1.07, low = 1.1, high = 2.41, round = 0.11, from = 1.0},
    rearlight = {x = 0.98, low = 1.45, high = 2.36, round = 0.1, from = 1.24},
    bumper = {low = 0.25, high = 0.59, painted = true},
    headlamp = {corners = {{0.5,0.69}, {1.12,0.7}, {1.14,0.865}, {0.57,0.84}}, round = 0.03, dark = true,
                units = {{0.665,0.768,0.056}, {0.815,0.77,0.056}}, pieces = {7,3,7,3},
                line = {{0.53,0.705}, {1.1,0.714}, {1.102,0.728}, {0.537,0.719}},
                amber = {{0.91,0.745}, {1.09,0.75}, {1.1,0.835}, {0.915,0.825}}},
    taillamp = {frame = {{0.93,0.66}, {1.16,0.66}, {1.16,1.2}, {0.93,1.2}}, ribs = 3,
                red = {0.945,0.955,1.145,1.185}, amber = {0.945,0.825,1.145,0.94}, white = {0.945,0.675,1.145,0.81}},
    lid = {half = 0.86, low = 0.62, high = 1.2},
    -- Number and name of the line behind the glass: from, to, lower and upper edge.
    boards = {front = {-0.93,0.93,2.13,2.37}, side = {-1.58,0.11,2.15,2.37}, rear = {0.5,0.88,2.1,2.32}},
    seats = {cloth = 0x1f5f80, leather = 0x17384a},
}
