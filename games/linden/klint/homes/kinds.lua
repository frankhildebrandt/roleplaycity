-- What a space may be. Living spaces count as rooms, outdoor ones get a railing instead of a wall.
local Kinds = {
    living = {name="Wohnraum", habitable=true, glazed=true},
    bed = {name="Schlafraum", habitable=true, glazed=true},
    kitchen = {name="Küche", glazed=true},
    bath = {name="Bad", glazed=true},
    hall = {name="Diele"},
    dressing = {name="Ankleide"},
    store = {name="Abstellraum"},
    study = {name="Arbeitszimmer", glazed=true},
    garage = {name="Garage"},
    corridor = {name="Flur", common=true, glazed=true},
    entrance = {name="Hauseingang", common=true},
    stair = {name="Treppenhaus", common=true, glazed=true},
    lift = {name="Aufzug", common=true},
    laundry = {name="Waschküche", common=true, glazed=true},
    bins = {name="Müll- und Fahrradraum", common=true},
    cellar = {name="Kellerabteile", common=true},
    lounge = {name="Gemeinschaftsraum", common=true, glazed=true},
    balcony = {name="Balkon", outdoor=true},
    garden = {name="Garten", outdoor=true},
    gallery = {name="Laubengang", outdoor=true, common=true},
    terrace = {name="Dachterrasse", outdoor=true, common=true},
    landing = {name="Außentreppe", outdoor=true, common=true},
    solid = {closed=true, filled=true},
    void = {closed=true},
}

return Kinds
