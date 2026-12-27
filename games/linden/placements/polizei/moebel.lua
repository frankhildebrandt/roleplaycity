local Furniture = {upperLamp = 3.68 - .64}
local counterTop, deskTop = 1.04, 0.761
local seats = {
    polizei_stuhl = {{z = 0.0725}},
    polizei_drehstuhl = {{z = 0.0725}},
    polizei_pritsche = {{z = 0.195}},
    polizei_wc = {{z = .116}},
    polizei_umkleidebank = {{x = -.478, z = .08}, {x = .478, z = .08}},
    polizei_wartebank = {{x = -0.466, z = 0.0725}, {x = 0.466, z = 0.0725}},
}

-- The workshop may have discovered a GLB before the first full station is assembled.
function Furniture.register(objects)
    for id, points in pairs(seats) do
        if objects.library[id] then
            objects.library[id].seats = points
        else
            objects:define(id, {seats = points})
        end
    end
end

-- Keep loose items in the same frame as the table or cabinet that carries them.
function Furniture.mount(site, model, x, z, yaw, lift)
    local anchor = site:place(model, {x = x, z = z, yaw = yaw, lift = lift})
    return site.world:group({x = anchor.x, z = anchor.z, yaw = math.deg(anchor.yaw)})
end

function Furniture.counter(site, x, z, double)
    local start = double and x - 1.02 or x
    site:row("polizei_schalter", {x = start, z = z, count = double and 2 or 1, dx = 2.04})
    site:place("polizei_empfang", {x = start - 0.34, z = z + 0.21, lift = counterTop})
    site:place("polizei_formular", {x = start + 0.38, z = z + 0.08, lift = counterTop, yaw = -8})
    local radio = double and start + 2.78 or start + 0.76
    site:place("polizei_funkgeraet", {x = radio, z = z - 0.1, yaw = 192, lift = counterTop})
    if double then
        site:place("polizei_notebook", {x = x + 0.44, z = z - 0.096, yaw = 172, lift = counterTop})
        site:place("polizei_akten", {x = x + 1.19, z = z + 0.06, yaw = 15, lift = counterTop})
    end
end

function Furniture.desk(site, x, z, yaw, visitor)
    local desk = Furniture.mount(site, "polizei_schreibtisch", x, z, yaw)
    desk:place("polizei_drehstuhl", {z = 0.94, yaw = 180})
    desk:place("polizei_notebook", {x = -0.14, z = 0.04, lift = deskTop})
    desk:place("polizei_becher", {x = 0.26, z = 0.19, yaw = 9, lift = deskTop})
    desk:place("polizei_akten", {x = -0.64, z = 0.05, yaw = 15, lift = deskTop})
    desk:place("polizei_schreibtischlampe", {x = -0.773, z = -0.304, yaw = 42, lift = deskTop})
    desk:place("polizei_formular", {x = 0.597, z = 0.195, yaw = -7, lift = deskTop})
    if visitor then
        desk:place("polizei_stuhl", {z = -0.94})
    else
        desk:place("polizei_funkgeraet", {x = 0.56, z = -0.273, yaw = -9, lift = deskTop})
    end
end

function Furniture.meeting(site, x, z, count)
    local meeting = Furniture.mount(site, "polizei_besprechungstisch", x, z)
    for _, side in ipairs({-1, 1}) do
        meeting:row("polizei_stuhl", {x = side * 1.06, z = count == 2 and -0.53 or 0,
                                      count = count, dz = 1.06, yaw = -90 * side})
        meeting:place("polizei_becher", {x = side * 0.28, z = -side * 0.26, yaw = side * 90, lift = deskTop})
        meeting:place("polizei_formular", {x = side * 0.35, z = side * 0.39, yaw = side * 90, lift = deskTop})
    end
end

function Furniture.plant(site, x, z, flower)
    site:place("polizei_topf", {x = x, z = z})
    site:place(flower and "polizei_hortensie" or "polizei_gruenlilie", {x = x, z = z, lift = 0.532})
end

function Furniture.archive(site, x, z, yaw)
    local shelf = Furniture.mount(site, "polizei_regal", x, z, yaw)
    for i, count in ipairs({10, 5, 8, 4}) do
        shelf:row("polizei_ordner", {x = -0.53, z = 0.01, count = count, dx = 0.099,
                                    lift = 0.19 + (i - 1) * 0.42})
    end
    shelf:place("polizei_akten", {x = 0.34, z = 0.009, lift = 0.61, yaw = 90})
    shelf:place("polizei_akten", {x = 0.32, z = 0.009, lift = 1.45, yaw = 90})
end

function Furniture.lockers(site, x, first, count)
    site:row("polizei_schliessfach", {x = x, z = first, count = count, dz = -0.59, yaw = -90})
end

return Furniture
