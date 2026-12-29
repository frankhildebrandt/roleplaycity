-- Positions follow the building's local metre grid. Keep IDs and slot order stable across saves.
local function room(id, title, size, rent, color, edge, rear, window, bedroom)
    local side = edge < 0 and -1 or 1
    local x, z = side*2.05, rear and -17.55 or -3.05
    return {
        id = id, title = title, size = size, rent = rent, price = 10*rent, color = color,
        direction = (rear and "Gartenhaus" or "Vorderhaus") .. (side < 0 and " links" or " rechts"),
        door = {x = x, z = z, yaw = 90},
        exit = {x = side*.88, z = z},
        split = rear and -19.65 or -4.64, divider = side*5.38,
        bath = side*3.18, bedroom = side*6.66,
        left = math.min(edge, x), right = math.max(edge, x),
        front = rear and -14.2 or 0, back = rear and -23.8 or -8.4,
        slots = {
            {name = "Küche", x = side*2.66, z = rear and -15.95 or -1.68, yaw = side*90},
            {name = "Wohnfenster", x = window[1], z = window[2], yaw = 180},
            {name = "Schlafzimmer", x = bedroom[1], z = bedroom[2], yaw = bedroom[3]},
        },
    }
end

return {
    venue = "moewenhof", address = "Möwenhof 28", floor = .012,
    board = {left = -1.9, right = 1.9, front = -.30, back = -2.45},
    room("backbord", "01 Backbord", 53, 46500, 0x346d92, -9.75, false, {-8.10, -.90}, {-8.97, -5.31, 90}),
    room("bernstein", "02 Bernstein", 60, 64500, 0xb65936, 10.65, false, {8.56, -.91}, {6.00, -5.53, 90}),
    room("schilf", "03 Schilf", 78, 94000, 0x477759, -11.65, true, {-8.95, -15.08}, {-5.99, -20.57, -90}),
    room("weitblick", "04 Weitblick", 89, 138000, 0x336d78, 12.85, true, {10.20, -15.07}, {8.03, -20.27, 180}),
}
