# Dale Black (`Dale-Black.github.io`)

Personal research and open-source software site for **Dale Black**, Physics Ph.D. candidate (2023 to 2027) and NIH/NHLBI F31 Predoctoral Fellow in the [Molloi Imaging Physics Laboratory](https://github.com/MolloiLab) at UC Irvine.

Built in Julia using the [GroupTherapyOrg](https://github.com/GroupTherapyOrg) stack:
- **[Therapy.jl](https://grouptherapyorg.github.io/Therapy.jl/)**: file-based routing, SSR HTML, View Transitions, reactive `@island` components, and outer Table of Contents
- **[WasmMakie.jl](https://grouptherapyorg.github.io/WasmMakie.jl/)** + **[WasmTarget.jl](https://grouptherapyorg.github.io/WasmTarget.jl/)**: interactive 3D vascular tree growth, polychromatic CT simulator, and multi-material decomposition heatmaps compiled natively to WasmGC + Canvas2D
- **[Snapshot.jl](https://grouptherapyorg.github.io/Snapshot.jl/)**: embedded live Pluto notebooks (`notebooks/`) with scoped `PlutoUI.TableOfContents()` and zero-server WasmGC `@bind` sliders

## Local Development

```bash
# 1. Install dependencies (Julia 1.12+)
julia --project=. -e 'using Pkg; Pkg.instantiate()'

# 2. (Optional) Re-export Pluto notebooks via Snapshot.jl
julia --project=/path/to/Snapshot.jl export_notebooks.jl

# 3. Run dev server with HMR
julia --project=. app.jl dev

# 4. Build static site to dist/ and preview locally
julia --project=. app.jl build
julia --project=. app.jl preview --port 4180
```

## Deployment

Pushing to `main` on `Dale-Black/Dale-Black.github.io` triggers [`.github/workflows/pages.yml`](.github/workflows/pages.yml), which builds the site using `GroupTherapyOrg/actions` and deploys directly to `https://dale-black.github.io/`.
