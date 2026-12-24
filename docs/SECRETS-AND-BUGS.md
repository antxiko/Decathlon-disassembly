# Secrets and bugs

## Two impossible bars

**2.40 in the high jump cannot be cleared.** The table calls for a speed of 127 (0x0435) and the athlete cannot go faster than 126 (`cambia_velocidad`, 0x07D8). And even if he could, the highest jump falls one dot short. The best in the event is 2.20.

**Nor can 5.20 in the pole vault.** Letting go at the best moment, the athlete ends up one row of dots below the bar. The best is 5.00.

Both have been checked by setting the bar at those heights and jumping flat out. The game has the points ready for whoever clears them, but nobody can win them.

## One key is enough

You are supposed to alternate left and right. But the program only checks that the stick has changed, and letting go does not bother it (`mira_mando`, 0x07C9). **With a single key, pressing and releasing**, you reach a speed of 106. Alternating, you reach 126.

## Just as fast in Europe

A Japanese MSX draws 60 frames a second, and a European one 50: nearly all games run slower over here. Not this one. On starting it **measures how long a frame takes**, and if the computer is a 50 Hz one, it does five game frames for every four (0x0221). That makes 62.5 a second: in Europe it runs a touch faster.

## A piece of the BIOS

Between addresses 0x2AF3 and 0x2B11 there are 31 bytes nobody uses. They are **the same ones the MSX BIOS has at that very address**, checked against several. This cartridge sits right in the BIOS's place, so most likely the program was put together on top of a copy of it and that gap was left uncovered. That is a guess.

## The slow clock

The clock on screen and the points do not count the same thing. The points go down on every frame, and the clock skips one now and then when the program is pressed for time (0x2A37). In a 100 metres that took 9.17 seconds, the clock showed 9.03; in the 1500, two and a half seconds less.

And the hundredths are for show: they go round and round, counting nothing.

## An hour without touching anything

After an hour without touching anything, it turns the screen off (0x1711). This has been read in the program, not run.

## Smaller things

- **A jump into the middle of an instruction** (0x080A), in the 1500 metres. Nothing happens.
- **Two characters no text uses**, `*` and `#`. On the other hand, B, F, K, Q, X and Z are missing.
- **A sleeping bug**: one of the sound commands would get lost if anybody used it (0x3EE3). None does. Read, not run.
- **Four pieces of program** nobody reaches: 0x1D05, 0x3D0D, 0x3E14 and 0x3E3F.
