# Decathlon - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Decathlon** (Activision / Pony Canyon, 1984) for the MSX, a 16 KB cartridge that takes the BIOS's place.

- **100 %** of the binary explained: 9,843 bytes of code and 6,541 of named data; not one byte unassigned.
- **50.7 %** of the instructions commented, 736 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- All ten events, played one by one: [THE EVENTS](docs/THE-EVENTS.md). How the points are worked out: [THE POINTS](docs/THE-POINTS.md).
- The impossible bars, the piece of BIOS it carries inside and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/Decathlon-disassembly/>
(in Spanish: <https://antxiko.github.io/Decathlon-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `decathlon.rom` (sha1 `a1656f61...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
