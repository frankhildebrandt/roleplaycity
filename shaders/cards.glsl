// A picture of a distant tree on two triangles that always face the eye. See native/gpu/portraits.hpp.
const int CARD = 0x2f;
const vec2 cardSize = vec2(0.66, 1.14);     // in heights of the tree
const vec2 cardViews = vec2(8.0, 3.0);      // around the tree and from level to straight above
const float firstFir = 42.0;                // pictures of firs follow those of the broadleaf trees

// Trees of one kind differ a little in light and warmth, by the place of their root. The waves are long enough that the
// rounding of a moving origin cannot be seen.
vec3 foliageTone(vec2 root) {
    vec2 wave = vec2(sin(1.3 * root.x + 0.7 * root.y), sin(0.9 * root.x - 1.7 * root.y));
    return 1.0 + vec3(0.09, 0.08, 0.06) * wave.x + vec3(0.04, 0.0, -0.04) * wave.y;
}

struct Card {
    vec3 middle, side, up;
    vec3 view;      // step around the tree, row of its elevation and layer of its picture
    float height;
};

// Lua gives the root, the height, the heading and the layer. The corner tells which end of the tree this vertex is.
Card cardFacing(vec3 point, vec3 shape, float corner, vec3 toward) {
    Card card;
    card.height = shape.x;
    card.middle = point + vec3(0.0, (0.49 - corner) * shape.x, 0.0);
    vec3 dir = normalize(toward);
    float level = length(dir.xz);
    card.side = level > 0.001 ? vec3(dir.z, 0.0, -dir.x) / level : vec3(1.0, 0.0, 0.0);
    card.up = cross(dir, card.side);
    float around = atan(dir.x, dir.z) - shape.y, above = degrees(asin(clamp(dir.y, 0.0, 1.0)));
    card.view = vec3(fract(around / 6.2831853) * cardViews.x, above < 30.0 ? above / 30.0 : 0.5 + above / 60.0, shape.z);
    return card;
}

vec3 cardCorner(Card card, vec2 corner) {
    vec2 at = (corner - 0.5) * cardSize * card.height;
    return card.middle + card.side * at.x + card.up * at.y;
}

// A kite is enough for the shadow, as wide as the crown and widest where the crown is. It moves behind the tree, so the
// picture itself stays in the light.
vec3 cardShadow(Card card, vec2 corner, vec2 crown, vec3 toward) {
    vec2 at = corner.y == corner.x ? vec2(0.0, corner.y - 0.5) : vec2(corner.x * 2.0 - 1.0, 0.0);
    if (corner.y != corner.x) at = vec2(at.x * crown.x, crown.y - 0.49) / cardSize;
    return cardCorner(card, at + 0.5) - 0.2 * card.height * normalize(toward);
}
