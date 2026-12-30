# News

## v0.1.3 - 2026-12-29

- Add `minweightedperfectmatching` and exclude edges missing from weight dictionaries.
- Report infeasible perfect matchings and reject weight vectors of the wrong length.

## v0.1.2 - 2026-09-09

- Fix maximum-weight perfect matching broken by a change to the parametric map types in LEMON_jll 1.3.6.

## v0.1.1 - 2025-10-10

- Recompile LEMON_jll dependencies for newer versions of Julia

## v0.1.0 - 2025-07-03

- First release.
- Simple wrapper/converter between Graphs.jl and LEMONGraphs.jl.
- Wrapper for the MWPM algorithm.
