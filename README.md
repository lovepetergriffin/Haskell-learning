# Haskell Learning

Personal Haskell learning notes, Haskell MOOC course material, and exercise
solutions in progress.

This repository is based on the University of Helsinki Haskell MOOC:

- Course page: https://haskell.mooc.fi/
- Original repository: https://github.com/moocfi/haskell-mooc
- Offline course material: `part1.html` and `part2.html`

## Contents

- `Haskell MOOC Part 1 前三讲复习笔记.md`: Chinese review notes for the first three lectures.
- `notes/`: personal lecture notes.
- `exercises/Set1.hs` through `exercises/Set16b.hs`: Haskell MOOC exercise files with learning progress and selected solutions.
- `exercises/*Test.hs`, `exercises/Mooc/`, and Stack/Cabal config files needed to run the tests.
- `exercises/Gold.hs`: a small standalone practice example.
- `img/`, `part1.html`, `part2.html`, and `style.css`: course assets and offline material.

## Run

Install Stack, then run commands from the `exercises` directory:

```bash
cd exercises
stack build
stack runhaskell Set1Test.hs
```

Replace `Set1Test.hs` with the test file you want to run.

## License

The included Haskell MOOC-derived materials follow the original course license.
See `LICENSE`.
