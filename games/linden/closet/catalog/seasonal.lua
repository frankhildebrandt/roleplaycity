-- Goods for a part of the year. Once bought they stay in the closet for good.
local winter = {from = "11-15", to = "02-28"}
local spring = {from = "03-01", to = "05-31"}
local summer = {from = "06-01", to = "08-31"}
local autumn = {from = "09-01", to = "11-14"}

return {
    {"fundstueck", "Lichterfest-Kapuze", {coat = 27, coatColor = 9, coatPrint = 34}, winter},
    {"wind", "Eisgang · Steppweste", {coat = 9, coatColor = 17, coatPrint = 88}, winter},
    {"seide", "Silvesterkleid Mitternacht", {dress = 12, dressColor = 23, dressPrint = 61}, winter},
    {"klintcutler", "Winterbleistift in Tweed", {skirt = 10, skirtColor = 40, skirtPrint = 87}, winter},
    {"airwear", "Kirschblütenhemd", {top = 24, topColor = 18, topPrint = 98}, spring},
    {"zweitfaden", "Tulpenkleid vom Speicher", {dress = 6, dressColor = 15, dressPrint = 97}, spring},
    {"wind", "Regattastreifen am Steg", {top = 39, topColor = 30, topPrint = 107}, summer},
    {"airwear", "Seerosenkaftan", {dress = 14, dressColor = 84, dressPrint = 103}, summer},
    {"seide", "Erntedank in Bouclé", {skirt = 12, skirtColor = 40, skirtPrint = 86}, autumn},
    {"havn", "Nebelcape", {coat = 20, coatColor = 20, coatPrint = 3}, autumn},
    {"fundstueck", "Spinnennetz zur Spuknacht", {top = 21, topColor = 3, topPrint = 13}, {from = "10-01", to = "11-02"}},
}
