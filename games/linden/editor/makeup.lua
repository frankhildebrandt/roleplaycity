local Cosmetics = require("games.linden.character.cosmetics")
local Dyes = require("games.linden.character.dyes")
local labels = Cosmetics.labels

-- Sections of the face for make-up. Every part has its own rows, so each one can be mixed, coloured or left out.
local function range(name, first, last)
    local ids = {}
    for i = first, last do ids[#ids + 1] = i end
    return {name = name, ids = ids}
end

local function pigment(key, name, soft, bold)
    return {key, name, "swatches", Cosmetics.pigments[key], labels[key], groups = {range(soft, 1, 8), range(bold, 9, 16)}}
end

local function dyed(key, name)
    return {key, name, "swatches", Dyes.colors, labels[key], groups = Dyes.families}
end

-- The tiles show each style on the face itself.
local function style(key, name, view, groups)
    return {key, name, "stepper", labels[key], view = view, groups = groups or {range(name, 1, #labels[key])}}
end

local function stepper(key, name)
    return {key, name, "stepper", labels[key]}
end

local function section(title, ...)
    return {area = "Make-up", title = title, reset = 1, makeup = true, ...}
end

return {
    section("Schatten",
        pigment("eyeshadow", "Lidschatten", "Dezent", "Auffällig"),
        style("eyeStyle", "Technik", "eyes", {
            {name = "Alltag", ids = {1, 5, 14, 17, 18, 19, 20, 22}},
            {name = "Glamour", ids = {6, 7, 8, 9, 10, 13, 15, 16, 21, 24}},
            {name = "Smokey", ids = {2, 3, 4, 11, 12, 23}},
        }),
        dyed("eyeAccent", "Zweite Farbe"),
        stepper("shadowFinish", "Finish")),
    section("Liner",
        style("eyeliner", "Form", "eyes", {
            {name = "Klassisch", ids = {1, 2, 3, 5, 12, 10, 11, 29, 30}},
            {name = "Schwung", ids = {4, 6, 7, 8, 9, 13, 14, 15, 16, 32}},
            {name = "Trend", ids = {17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 31}},
        }),
        dyed("linerColor", "Farbe")),
    section("Wimpern",
        style("lashes", "Wimpern", "eyes", {
            {name = "Eigene", ids = {5, 1, 2, 3, 4}},
            {name = "Aufgeklebt", ids = {6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}},
        }),
        dyed("lashColor", "Mascara"),
        style("browStyle", "Augenbrauen stylen", "eyes")),
    section("Lippen",
        pigment("lipstick", "Lippenstift", "Klassisch", "Auffällig"),
        style("lipStyle", "Auftrag", "lips")),
    section("Teint",
        style("complexion", "Grundierung", "face"),
        style("contour", "Kontur", "face"),
        style("highlighter", "Highlighter", "face"),
        {"freckles", "Sommersprossen", "stepper", {"Keine", "Dezent", "Leicht", "Deutlich", "Viele"}}),
    section("Rouge",
        pigment("blush", "Rouge", "Warm und klassisch", "Kräftig und kühl"),
        style("blushStyle", "Platzierung", "face")),
    section("Motive",
        style("facePaint", "Motiv", "face", {
            {name = "Festival", ids = {1, 2, 3, 4, 5, 6, 20, 23}},
            {name = "Maskerade", ids = {9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 21}},
            {name = "Akzente", ids = {7, 8, 19, 22, 24}},
        }),
        dyed("paintColor", "Farbe")),
}
