# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `arctic.rom` (131,072 bytes, sha1 `e8e416977f5dae3635362c513bba004ea89a0bf4`):

    make comprueba    # the sha256 of the dump
    make              # the listings, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and an MSX2 BIOS)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes | 131,072 |
| of them, code | 11,816 |
| and data, with a name | 119,256 |
| unidentified bytes | 0 |
| instructions | 6,060 |
| commented instructions | 2,909 (48.0%) |
| routines and labels | 732 |

In the **14,098 turns** of the 31 solutions, the balls and the whole video memory of the cartridge are the same as those we work out and paint from the ROM. Everything is measured on our emulator, not on an MSX2. With ten balls and at speed 3, there the game does not always keep its pace.

## How it goes

Everything happens in one loop (`vuelta`, 0x80CE): it looks at a key, moves each ball as many steps as its speed and checks the collisions. Each kind of rail is a list of rules: at this step, if you come on this heading, you leave on that other. There are rules for **16 headings**.

Each map is one, two or three layers of rails. On joining them, where two cross the game notes which covers which.

## What year it is from

**The cartridge does not say.** The dump is called "1987", but [Generation MSX](https://www.generation-msx.nl/software/artdink-corporation/arctic/1342) gives it as July 1989, and that is what we have put here. It carries nobody's name either: only **Artdink** and **Pony Canyon Inc.**

## The other dumps

| | |
|---|---|
| The "1989" one | this same one, retouched: it keeps some routines at another place in the memory. We do not know what for |
| The disk, and the one marked "[b]" | a later conversion, from 1990 according to its text |
