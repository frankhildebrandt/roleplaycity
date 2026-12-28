-- Posters and the wardrobe share these IDs, colours and transparent marks.
local function brand(id, name, ink, accent, slogan, story)
    return {
        id = id, name = name, colors = {ink, accent}, logo = "assets/brands/" .. id .. ".png",
        slogan = slogan, story = story,
    }
end

return {
    brand("kaimetrik", "Kaimetrik", 0x183a50, 0xe58938, "Die Kimm im Blick.",
          "Am Werftlauf reparierte Jette Riek die Ferngläser der Lotsen. Aus zwei Messingringen und " ..
          "einem Stück Federdraht bog sie ihre erste Brille."),
    brand("bogenkoje", "Bogenkoje", 0x7d293b, 0xefab61, "Runde Ecken. Eigener Kopf.",
          "Im Seilerhof entwarf das Geschwisterpaar Sohl Brillen für die Skatrunde. Die geschwungenen " ..
          "Brauen der ersten Serie folgen dem Torbogen zum Hof."),
    brand("flutlauf", "Flutlauf", 0x073f55, 0x00bca3, "Gegen die Gischt.",
          "Nach einem verlorenen Rennen am Oststrand baute die Surferin Kaja Holm eine Brille mit " ..
          "griffigen Bügelenden. Zum nächsten Start trug die halbe Bucht ihr Modell."),
    brand("faltlicht", "Faltlicht", 0x421f54, 0xe44c86, "Mach die Nacht an.",
          "Für einen Nachtdreh im Studio Lichtflut schnitt Remi Voss eine Schmetterlingsbrille aus " ..
          "gefalteter Farbfolie. Tags darauf bestellte das Filmteam die erste Auflage."),
}
