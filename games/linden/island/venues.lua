-- Model origins are front thresholds in metres. Arrivals face the door from the pavement.
local function venue(id, name, description, x, z, distance, yaw, door, pitch)
    local angle = math.rad(yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    local offset = door or 0
    return {
        id = id, name = name, description = description, pitch = pitch,
        origin = {x = x, z = z, yaw = yaw or 0}, distance = distance,
        x = x + s * distance + c * offset, z = z + c * distance - s * offset, yaw = -angle,
    }
end

return {
    venue("shop", "Korn & Koje", "Laden am Brunnenplatz", 88, 1, 5.6),
    venue("restaurant", "Kutter & Klee", "Restaurant am Alten Markt", 18, -53, 5.8),
    venue("krankenhaus", "Klinik Lindenholm", "Klinik am Stadtring West", -140, -122, 6.5),
    venue("autohaus", "Autohaus", "Schauraum am Osttor", 252, -4, 10.6),
    venue("kneipe", "Kuttermond", "Hafenkneipe am Westhafen", -3551, -711, 5.5),
    venue("motel", "Motel Strandläufer", "Seestraße am Oststrand", 3116, -2118, 10),
    venue("stadt", "Stadtwache", "Polizei in der Altstadt Ost", 143, -59, 11.6, 0, 0, -0.225),
    venue("land", "Landwache", "Polizei in Mühlgrund", 657, -1480, 8, 90, -1.45),
    venue("posten", "Hafenposten", "Polizei am Südhafen", 438, 3553, 8, -90, -1.55),
}
