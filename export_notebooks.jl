#!/usr/bin/env julia
# Export Pluto notebooks in notebooks/ to native inline Snapshot.jl fragments
# in notebooks-static/ so Therapy.jl embeds them directly with zero server.
#
# Run with Snapshot.jl available (e.g. from Snapshot.jl project env):
#   julia --project=/Users/daleblack/Documents/dev/GroupTherapyOrg/Snapshot.jl export_notebooks.jl

using Snapshot

const NB_DIR = joinpath(@__DIR__, "notebooks")
const OUT_DIR = joinpath(@__DIR__, "notebooks-static")
const SHARED_FONTS = joinpath(OUT_DIR, "fonts.json")
mkpath(OUT_DIR)
rm(SHARED_FONTS; force = true)

const ACTIVE_ENV = dirname(Base.active_project())

for fname in sort(readdir(NB_DIR))
    endswith(fname, ".jl") || continue
    path = joinpath(NB_DIR, fname)
    println("Exporting $(fname) via Snapshot.jl ...")
    t0 = time()
    Snapshot.export_notebook(
        path;
        output_dir = OUT_DIR,
        theme_picker = false,
        fragment = true,
        fragment_dependencies = :host,
        assets_base = "__PI_ASSETS_BASE__",
        optimize = :size,
        shared_fonts_path = SHARED_FONTS,
        env_dir = ACTIVE_ENV,
    )
    println("  Done in $(round(time() - t0; digits = 1))s -> $(OUT_DIR)")
end
