-- Brick slabs and towers of public housing. Every other scheme has ribbon windows, on which the flats behind them rely.
-- The rest stands in groups of bays between projecting piers, with stripes of another brick.
local M = require("games.linden.scenery.materials")
local stone, render, brick = M.exterior(M.concrete), M.exterior(M.plaster), M.exterior(M.brick)
local concrete = stone+0xaaa18d

return {
    {walls={brick+0x815b45,brick+0x754e3f}, base=concrete, trim=stone+0xada08b, frame=brick+0x4c352d, ribbon=true, piers=4, axes=4, mends=true},
    {walls={brick+0x7d5543,brick+0x724d3e}, base=concrete, trim=stone+0xa89d88, frame=stone+0x6f6658,
        piers=3, axes=3, stripe=brick+0x5f3a30, field=brick+0x5f3a30, mends=true},
    {walls={brick+0xa08a70,stone+0x878071}, base=M.salt+0x573832, trim=stone+0x948975, frame=M.iron+0x3e5554, ribbon=true, piers=4, axes=4, mends=true},
    {walls={brick+0xad9170,brick+0xa08768}, base=brick+0x553c32, trim=stone+0xb5a991, frame=brick+0x6a4439,
        piers=2, axes=2, stripe=brick+0x8d7358, field=brick+0x6c493a, painted=true, mends=true},
    {walls={brick+0xc0b8a8,brick+0xb3aa98}, base=stone+0x6e685c, trim=stone+0x9f9788, frame=brick+0x5d554c, ribbon=true, piers=4, axes=4, mends=true},
    {walls={brick+0x6a4939,brick+0x64483f}, base=concrete, trim=stone+0x9d927e, frame=brick+0x4b3630,
        piers=4, axes=4, stripe=brick+0x7d5849, field=brick+0x7d5849, mends=true},
    {walls={brick+0x82695b,brick+0x856b52}, base=brick+0x4a332c, trim=stone+0xada08b, frame=brick+0x66402f, ribbon=true, piers=4, axes=4, mends=true},
    {walls={brick+0x836350,brick+0x83624f}, base=stone+0x615849, trim=render+0xc2b59b, frame=stone+0x6f6658,
        piers=3, axes=3, stripe=brick+0x91684f, field=render+0xa69c89, painted=true, mends=true},
}
