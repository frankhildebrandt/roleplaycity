-- Leave the front of the deck open for the panorama between the two bridges.
return function(place)
    for _,x in ipairs({-1.42,2.1}) do
        place("eigenheim_duenenbeet",x,-5.51,0,0,0.96)
    end
    for _,x in ipairs({-1.37,2.03}) do
        for sign=-1,1,2 do
            place("eigenheim_terrassensessel",x+sign*0.88,-3.42,-sign*18)
        end
        place("klint_wohn_beistelltisch",x,-3.15)
        place("kneipe_windlicht",x,-3.15,0,0.56)
    end
    place("krankenhaus_gruenpflanze",3.9,-4.71,0,0,0.86)
    for _,x in ipairs({-2.77,7.23}) do
        place("eigenheim_wegleuchte",x,2.26)
        place("baudi_hof_lavendel",x,1.43,0,0,0.68)
    end
end
