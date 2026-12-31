-- Half section of the elevated through deck, measured from its centre divider.
-- Two lanes and a shoulder fit between the divider and the outer rail.
local Deck = {edge=9.4, column=8.35}
local divider = 0.49

Deck.width = 2*Deck.edge
Deck.rail = Deck.edge-0.25
Deck.girder = Deck.edge-0.62
Deck.stripe = Deck.edge-0.71
Deck.lane = (divider+Deck.stripe)/2

return Deck
