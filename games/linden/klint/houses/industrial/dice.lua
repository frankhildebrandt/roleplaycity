-- A share between zero and one that belongs to a house and a place on it, equal on every visit and from every distance.
return function(seed,a,b)
    local n = (seed+a*131+(b or 0)*797)%65521
    return (n*n*47+n*101)%65521/65521
end
