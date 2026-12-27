local rows = {
    {
        name = "Lindenkai",
        {"Atelier", "ATELIER", "KUNST"},
        {"Café Linde", "CAFÉ  LINDE", "LINDE"},
        {"Buchladen", "BUCHLADEN", "BÜCHER"},
    },
    {
        name = "Speicherstraße",
        {"Druckerei", "DRUCKEREI", "DRUCK"},
        {"Rösterei", "RÖSTEREI", "KAFFEE"},
        {"Lesesaal", "LESESAAL", "LESEN"},
    },
    {
        name = "Möwenstieg",
        {"Galerie", "GALERIE", "KUNST"},
        {"Café Möwe", "CAFÉ  MÖWE", "MÖWE"},
        {"Papierladen", "PAPIER", "PAPIER"},
    },
}

return function(i, j)
    if (i + 3 * j) % 5 == 1 then return {name = "Brunnenplatz", park = true} end
    return rows[(i + 2 * j) % #rows + 1]
end
