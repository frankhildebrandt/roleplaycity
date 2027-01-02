-- Tenements of the Lower East Side: red, buff and painted brick, brownstone or iron trim and a painted street floor.
local M = require("games.linden.scenery.materials")
local stone, render, brick = M.exterior(M.concrete), M.exterior(M.plaster), M.exterior(M.brick)
local iron = M.iron
local brownstone, limestone = stone+0x84604a, stone+0xbfb296

return {
    {walls={brick+0x855b48,brick+0x785141,brick+0x836a5c}, base=iron+0x2f4239, trim=brownstone, frame=brick+0x5a3a2e,
        metal=iron+0x2b3032, heads="arch", belt=3, mends=true},
    {walls={brick+0x7d5343,brick+0x83624f}, base=stone+0x8f8674, trim=limestone, frame=limestone,
        metal=iron+0x4f776a, heads="gable", courses=true, painted=true, mends=true},
    {walls={brick+0x694639,brick+0x57504c,brick+0x62463a}, base=brick+0x3f2b28, trim=iron+0x2c2b2a, frame=iron+0x2c2b2a,
        metal=iron+0x302c2b, heads="cap", belt=4, mends=true},
    {walls={brick+0xb5986f,brick+0xa78c6a,brick+0xbca684}, base=brick+0x5b4034, trim=brownstone, frame=brick+0x7d5c48,
        metal=iron+0x5e4436, heads="cap", belt=3, painted=true, mends=true},
    {walls={brick+0xbfb59d,brick+0x9aa3a0,brick+0xb8a98c}, base=iron+0x6b3731, trim=stone+0x80483c, frame=stone+0x80483c,
        metal=iron+0x6b3731, heads="arch", painted=true, mends=true},
    {walls={M.salt+0x7c5d43,brick+0x73563e}, base=iron+0x33414d, trim=limestone, frame=brick+0x54382d,
        metal=iron+0x49625a, heads="cap", piers=3, axes=3, painted=true, mends=true},
    {walls={brick+0x7f614f,brick+0x866f60}, base=render+0x6a6257, trim=stone+0xa3977f, frame=brick+0x663d2f,
        metal=iron+0x3a4a52, heads="arch", piers=1, field=iron+0x3c4c4a, mends=true},
}
