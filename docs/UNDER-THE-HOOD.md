# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `decathlon.rom` (32,768 bytes, sha1 `a1656f612360a126e09ef2baaa8002d92054125d`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte for byte reassembly and checks
    make test         # the tests (the game ones need PIL and numpy, and take 7 minutes)
    make imagenes     # the pictures of the site
    make gif          # the GIFs
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes of the cartridge | 16,384 |
| of them, code | 9,843 |
| and data, named | 6,541 |
| unidentified bytes | 0 |
| instructions | 4,961 |
| commented instructions | 2,517 (50.7%) |
| routines and labels | 736 |

The ten starting screens and the 19 bars drawn from the ROM come out the same dot by dot as in the cartridge running, leaving the sprites aside. The athletes, in 26 of the 27 poses. Everything is measured on our own emulator, not on a real MSX.

## In the BIOS's place

The dump is 32 KB, but it is the same 16 KB twice. The BIOS looks for cartridges at 0x4000, finds the second copy there and jumps to the address it gives, which is in the first: right where the BIOS lives. From then on the cartridge is in charge. It never calls the BIOS, and it has its own interrupt (`interrupcion`, 0x0038).

It also makes the most of owning that spot: the `rst` instructions, which take a single byte, call its most used routines, such as the one that says which event it is (`que_prueba`, 0x0008).

## Two speeds

Nearly the whole game runs inside the interrupt, at its own pace. Whatever is not urgent, like the points, the menus and the rules, goes in the main loop (`bucle_principal`), which sees to it when it can. That is where the clock's delay comes from.

## The scripts

Every movement of an athlete is a script: set a pose, wait, call a routine, carry on only if he has not jumped yet... (`guion`, with nine different commands). The one running, the one throwing and the one landing on the mat are lists of those commands, not program.

Each athlete is twelve sprites. Two sets are kept, and the one being prepared is always the one not on show.

## The pole

The planted pole is a drawing that is not in the ROM: the program plots it dot by dot on every step, at twelve angles (`traza_pertiga`).

## The stand

It is prepared in eight positions, each shifted by a dot, and moves one dot at a time, or two from a speed of 64 up (`velocidad_tribuna`). It does not keep pace with the track: it is decoration.
