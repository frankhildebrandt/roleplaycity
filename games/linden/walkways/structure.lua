local Plan = require("games.linden.walkways.plan")

-- Section tops are measured from the quay. Footings, rails and deck share the same stations.
return function(site, box)
    local half, h, deck = site.half, site.height, site.deck
    local function floor(kind, v, length, y, depth)
        box(kind, 0, y - depth/2, v, 2*half, depth, length)
    end
    local function rail(v, length, y, climb)
        for side = -1, 1, 2 do
            box("rail", side*half, y + 0.54, v, 0.10, 1.08, length, climb)
        end
    end
    local function support(v, top)
        for side = -1, 1, 2 do
            local u = side*(half - 0.14)
            box("pier", u, top/2, v, 0.22, top, 0.22)
            box("base", u, 0.19, v, 0.42, 0.38, 0.42)
        end
        box("beam", 0, top - 0.13, v, 2*half + 0.24, 0.26, 0.26)
    end
    local board = site.board
    box("board", board.x, board.y, board.z, 1.96, 0.57, 0.14)
    for side = -1, 1, 2 do box("stake", board.x + side*0.81, 0.94, board.z, 0.12, 1.88, 0.12) end
    local run, landing = site.run, Plan.landing
    for flight = 0, 1 do
        local start = -site.length + flight*(run + landing)
        for i = 1, site.steps do
            local v = start + (i - 0.5)*Plan.tread
            floor("step", v, Plan.tread + 0.004, Plan.rise(site, v), 0.18)
        end
        rail(start + run/2, run, Plan.rise(site, start + run/2), h/2)
    end
    local middle = -deck - run - landing/2
    floor("landing", middle, landing, h/2, 0.18)
    rail(middle, landing, h/2)
    support(middle, h/2 - 0.18)
    floor("deck", -deck/2, deck, h, 0.22)
    rail(-deck/2, deck, h)
    for i = 0, 4 do support(Plan.pier(site, i), h - 0.22) end

    for side = -1, 1, 2 do
        box("end", side*(half + Plan.grip)/2, h + 0.54, 0, half - Plan.grip, 1.08, 0.10)
        box("stile", side*Plan.grip, (h + 1.11)/2, Plan.ladder, 0.065, h + 1.11, 0.08)
        box("grip", side*Plan.grip, h + 1.07, -0.08, 0.074, 0.076, 0.54)
        if site.timber then
            for i = 1, 2 do
                box("post", side*(half + 0.025), h + 1.39, -i*site.bay, 0.15, 2.78, 0.15)
            end
        end
    end
    if site.timber then
        local first, last = Plan.pier(site, 1), Plan.pier(site, 2)
        box("roof", 0, h + 3.23, -1.5*site.bay, 2*half + 0.68, 1.35, site.bay + 0.72)
        box("net", -half + 0.14, 1.44, (first + last)/2, 0.17, 1.92, first - last - 0.18)
    else
        local span = deck - 3.36
        box("pipes", -half + 0.36, h - 0.82, -deck/2, 0.24, 0.54, span)
        for side = -1, 1, 2 do
            box("riser", -half + 0.23, (h - 0.55)/2, -deck/2 + side*(span/2 + 0.61),
                0.62, h - 0.55, 1.22, nil, side)
        end
    end
    box("ladder", 0, h/2, Plan.ladder, Plan.grip*2, h, 0.06)
    box("sill", 0, h + 0.045, -0.035, Plan.grip*2, 0.09, 0.07)
end
