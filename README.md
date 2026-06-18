# Haskell Learning

Personal Haskell learning notes and selected exercise solutions.

This repository currently contains:

- `Haskell MOOC Part 1 前三讲复习笔记.md`: Chinese review notes for the first three lectures.
- `exercises/Set1.hs` through `exercises/Set6.hs`: selected Haskell MOOC exercise solutions.
- `exercises/*Test.hs`, `exercises/Mooc/`, and Stack/Cabal config files needed to run the selected tests.
- `exercises/Gold.hs`: a small standalone practice example.

The course materials and exercise scaffolding are based on the University of Helsinki Haskell MOOC:

- Course page: https://haskell.mooc.fi/
- Original repository: https://github.com/moocfi/haskell-mooc

## Run

Install Stack, then run commands from the `exercises` directory:

```bash
cd exercises
stack build
stack runhaskell Set1Test.hs
```

Replace `Set1Test.hs` with the test file you want to run.

## License

The included Haskell MOOC-derived materials follow the original course license. See `LICENSE`.
