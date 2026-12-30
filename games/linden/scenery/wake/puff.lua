-- Send one cloud of a kind. The place holds position and speed, tail the light of the red lamps right beside it.
return function(renderer, kind, place, amount, size, tail)
    place.color, place.life, place.rise = kind.color, kind.life, kind.rise
    place.cover, place.grit, place.puddle = kind.cover * amount, kind.grit or 0, kind.puddle or 0
    place.size, place.growth = kind.size * size, kind.growth * size
    if tail > 0 then place.glow, place.shine = 0xec3225, 1.6 * tail end
    renderer:puff(place)
end
