-- Match the public-facing panes to the trade. Keep the low byte within the old blue tint.
local stores = require("games.linden.brands.stores")
local stock = {
    ["Optik Lenz"]=1, ["Fernglasbau"]=1, ["Atelier Mertens"]=12,
    ["Bücher Ehlers"]=10, ["Leihbücherei"]=10, ["Lesezeichen"]=10, ["Archiv am Wall"]=10,
    ["Th. Lamprecht"]=10, ["Edition Lütjens"]=10, ["Papier & Feder"]=10,
    ["Sielräder"]=9, ["Korn & Kern"]=8, ["Backstube Mahn"]=8, ["Zimt & Korn"]=8, ["Landbrot"]=8,
    ["Kutterküche"]=11, ["Aal & Butt"]=11, ["Frischer Fang"]=11, ["Räucherei"]=11,
    ["Krämer"]=13, ["Frischemarkt"]=13, ["Zwei Höfe"]=13,
    ["Café Gold"]=6, ["Café Paasch"]=6, ["Kaffeehof"]=6, ["Lotsenkaffee"]=6,
    ["Café Fünf"]=6, ["Waldcafé"]=6, ["Teekontor Lübbe"]=6, ["Rahmkännchen"]=6,
    ["Faltboot"]=14, ["Schiffsbedarf"]=14, ["Jollenclub"]=14, ["Liek & Tau"]=14,
    ["Mietkontor"]=17, ["Galerie Rot"]=17, ["Feuerwache 7"]=17, ["Die Kanzlei"]=17,
}
for name, brand in pairs(stores) do stock[name] = brand.tile end
return stock
