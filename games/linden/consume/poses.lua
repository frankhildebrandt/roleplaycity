local pi = math.pi
-- How each kind reaches the mouth. "tilt" turns the thing from upright towards the face, in radians with the first
-- mouthful and with the last one, and "aside" turns it in from the side. "lead" is where the fingers point, "elbow" where
-- the elbow leans, each to the right, up and back from the face. "back" is how far the head leans back with the first and
-- the last mouthful, "open" the jaw on the way and "chew" the jaw afterwards. "skin" leads
-- to the other arm instead: to a share of the way between two joints, how far the hand strokes along it and how far it
-- stays above and before the bone.
--
-- Timing and posture follow public footage below https://mixkit.co/free-stock-video/ : bottles from
-- woman-drinks-from-water-bottle-592 and a-man-drinks-water-from-a-bottle-in-the-woods-14639, cups from
-- woman-drinking-coffee-in-a-cafe-223, bites from man-eating-a-burger-sandwich-enthusiastically-47978, slices from
-- portrait-of-a-woman-eating-pizza-at-lunch-44000, spoons from pensive-woman-eating-a-dessert-in-a-cafeteria-41235,
-- straws from woman-drinking-a-soda-in-the-60s-41358 and a-woman-drinking-coconut-water-with-a-straw-979,
-- salve from beautician-applying-lotion-during-a-spa-session-6285,
-- tablets from elderly-man-takes-pills-to-control-his-illnesses-46792, cigarettes from man-smoking-a-cigarette-41329.
-- No public footage was at hand for drops and plasters. They are set by eye and still need a comparison.
return {
    bottle = {tilt = {1.62, 2.20}, aside = 0.16, lead = {-0.50, 0.80, -0.35}, elbow = {1, -0.55, -0.20}, back = {0.14, 0.30}, open = 0.14},
    cup = {tilt = {0.45, 1.00}, aside = 0.20, lead = {-0.50, 0.55, -0.60}, elbow = {0.85, -1, -0.20}, back = {0.02, 0.16}, open = 0.10},
    straw = {tilt = {0.34, 0.34}, aside = 0.10, lead = {-0.55, 0.45, -0.60}, elbow = {0.70, -1, -0.20}, back = {-0.12, -0.12}, open = 0.06},
    snack = {tilt = {0.95, 1.10}, aside = 0.25, lead = {-0.50, 0.70, -0.45}, elbow = {0.75, -1, -0.20}, back = {-0.07, -0.05}, open = 0.85, chew = 0.24},
    plate = {tilt = {1.50, 1.55}, aside = 0.75, lead = {-0.30, 1, -0.10}, elbow = {1, -0.75, -0.20}, back = {-0.10, -0.08}, open = 0.60, chew = 0.20,
             low = {tilt = 2.35, aside = pi / 2, lead = {0, 0.2, -1}, elbow = {1, -0.55, 0.15}}},
    pill = {tilt = {1.30, 1.30}, aside = 0.20, lead = {-0.55, 0.75, -0.20}, elbow = {0.80, -1, -0.20}, back = {0.24, 0.24}, open = 0.45},
    smoke = {tilt = {1.50, 1.50}, aside = 0.18, lead = {-0.50, 0.95, 0}, elbow = {0.75, -1, -0.15}, back = {0.03, 0.05}, open = 0.05},
    salve = {tilt = {pi / 2, pi / 2}, aside = 0, lead = {-1, 0, -0.1}, elbow = {1, -0.35, -0.60}, back = {-0.30, -0.30}, open = 0,
             skin = {from = "lowerarm", to = "hand", share = 0.88, stroke = 0.08, above = 0.050, before = 0}},
    patch = {tilt = {0.35, 0.35}, aside = 0, lead = {-0.70, 0.10, 0.70}, elbow = {0.90, -0.60, -1.30}, back = {-0.25, -0.25}, open = 0,
             skin = {from = "upperarm", to = "lowerarm", share = 0.50, stroke = 0.02, above = 0, before = 0.095}},
    drops = {tilt = {2.75, 2.75}, aside = 0.25, lead = {-0.60, 0.70, -0.30}, elbow = {1, -0.45, -0.20}, back = {0.42, 0.42}, open = 0.75},
}
