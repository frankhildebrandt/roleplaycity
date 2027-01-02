-- Trees of one row or park differ in age. The place decides how tall one is drawn. Its stem still blocks the way like
-- that of a grown tree, and no crown reaches farther than the room that was kept free around it.
return function(tree, youngest)
    local roll = math.sin(tree.x * 12.9898 + tree.z * 78.233) * 43758.5453 % 1
    tree.tall = tree.h * (youngest + (1.06 - youngest) * roll)
end
