-- Five price levels. They may share a street, a house and even a landing.
-- The share is the planned part of the stock. One flat in so many stands bare and shows only kitchen and bathroom.
return {
    order = {"reich","gehoben","mittel","arm","slum"},
    reich = {name="Reich", share=0.08, bare=6},
    gehoben = {name="Gehobener Mittelstand", share=0.19, bare=9},
    mittel = {name="Mittelstand", share=0.48, bare=8},
    arm = {name="Arm", share=0.21, bare=7},
    slum = {name="Slum", share=0.04, bare=4},
}
