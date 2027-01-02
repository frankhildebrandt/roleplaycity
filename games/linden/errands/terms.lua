-- What a delivery for Bulkhead Freight is worth, in cents and seconds. Whoever takes as many parcels as allowed earns
-- 108 euros on top of the basic pay in the time of one basic pay. Both ends read the same terms.
return {
    pay = 3600,
    -- How many parcels somebody gets within the time that one of them may take.
    most = 3, time = 30 * 60,
    -- How many of the recipients hang on the board at once.
    offers = 4,
}
