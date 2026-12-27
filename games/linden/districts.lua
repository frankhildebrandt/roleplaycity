local rows = {
    {
        name = "Lindenkai",
        {"Atelier", "ATELIER", "KUNST"},
        {"Café Linde", "CAFÉ  LINDE", "LINDE", fitted = true},
        {"Buchladen", "BUCHLADEN", "BÜCHER"},
    },
    {
        name = "Speicherstraße",
        {"Druckerei", "DRUCKEREI", "DRUCK"},
        {"Rösterei", "RÖSTEREI", "KAFFEE"},
        {"Lesesaal", "LESESAAL", "LESEN"},
    },
}

return function(i, j)
    if j ~= 0 then return end
    if i == 0 then return rows[1] end
    if i == -1 then return rows[2] end
    if i == 1 then return {name = "Brunnenplatz", park = true} end
end
