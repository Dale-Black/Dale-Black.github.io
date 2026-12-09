#!/usr/bin/env julia
# Dale Black: Personal Research & Software Portfolio (Dale-Black.github.io)
#
# Built with Therapy.jl, WasmMakie.jl, WasmTarget.jl, and Snapshot.jl.
#
# Usage (Julia 1.12+):
#   julia --project=. app.jl dev                  # Development server with HMR
#   julia --project=. app.jl build                # Build static site to dist/
#   julia --project=. app.jl preview --port 4180  # Preview built dist/ locally

if !haskey(ENV, "JULIA_PROJECT")
    using Pkg
    Pkg.activate(@__DIR__)
end

using LinearAlgebra
using Statistics
using Therapy
using WasmMakie

# Ensure WasmMakie is registered as Therapy's Canvas2D provider for @island plots.
Therapy.register_canvas_provider!(
    name = "WasmMakie",
    import_specs = WasmMakie.import_specs,
    js_glue = WasmMakie.js_glue,
)

cd(@__DIR__)

const IS_BUILD = !isempty(ARGS) && ARGS[1] == "build"
# User GitHub Pages site (https://dale-black.github.io/) serves from root "/".
ENV["THERAPY_BASE"] = get(ENV, "THERAPY_BASE", "")

const SITE_FAVICON = "data:image/svg+xml,%3Csvg%20xmlns%3D%27http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%27%20viewBox%3D%270%200%20100%20100%27%3E%3Crect%20x%3D%2724%27%20y%3D%2774%27%20width%3D%2752%27%20height%3D%2714%27%20rx%3D%275%27%20fill%3D%27%23efede6%27%20stroke%3D%27%23151513%27%20stroke-width%3D%275.5%27%2F%3E%3Crect%20x%3D%2713%27%20y%3D%2710%27%20width%3D%2774%27%20height%3D%2768%27%20rx%3D%2719%27%20fill%3D%27%23ffffff%27%20stroke%3D%27%23151513%27%20stroke-width%3D%275.5%27%2F%3E%3Ccircle%20cx%3D%2750%27%20cy%3D%2744%27%20r%3D%2722%27%20fill%3D%27%232e4fb5%27%20stroke%3D%27%23151513%27%20stroke-width%3D%275%27%2F%3E%3Ccircle%20cx%3D%2750%27%20cy%3D%2744%27%20r%3D%2711.5%27%20fill%3D%27%23f7f6f2%27%20stroke%3D%27%23151513%27%20stroke-width%3D%274.5%27%2F%3E%3Crect%20x%3D%2737%27%20y%3D%2754%27%20width%3D%2726%27%20height%3D%278%27%20rx%3D%274%27%20fill%3D%27%23ffffff%27%20stroke%3D%27%23151513%27%20stroke-width%3D%274.5%27%2F%3E%3C%2Fsvg%3E"

const SITE_HEAD_EXTRA = raw"""<meta name="description" content="Dale Black, Physics Ph.D. Candidate at UC Irvine (Molloi Imaging Physics Lab). CT simulation, material decomposition, and quantitative medical imaging.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,500;1,6..72,400&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css" crossorigin="anonymous">
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js" crossorigin="anonymous"></script>
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/contrib/auto-render.min.js" crossorigin="anonymous"></script>
<script>(function(){function enhance(){if(window.Prism)Prism.highlightAll();if(window.renderMathInElement){var root=document.getElementById('page-content')||document.body;window.renderMathInElement(root,{delimiters:[{left:'$$',right:'$$',display:true},{left:'$',right:'$',display:false}],ignoredClasses:['snap-notebook','tex','katex'],throwOnError:false});}}document.addEventListener('DOMContentLoaded',enhance);window.addEventListener('load',enhance);window.addEventListener('therapy:router:loaded',enhance);})();</script>"""

app = App(
    routes_dir = "src/routes",
    components_dir = "src/components",
    title = "Dale Black",
    output_dir = "dist",
    base_path = ENV["THERAPY_BASE"],
    layout = :Layout,
    favicon = SITE_FAVICON,
    head_extra = SITE_HEAD_EXTRA,
    prism_languages = ["julia", "bash"],
)

notebooks_dir = joinpath(@__DIR__, "notebooks-static")
if isdir(notebooks_dir)
    Therapy.staticfiles(app, notebooks_dir, "notebooks-static")
end

demos_dir = joinpath(@__DIR__, "public", "demos")
if isdir(demos_dir)
    Therapy.staticfiles(app, demos_dir, "demos")
end

Therapy.run(app)

# Version stylesheet URL on build so browsers never mix cached CSS with new HTML.
if IS_BUILD && isdir(app.output_dir)
    asset_version = get(ENV, "GITHUB_RUN_ID", get(ENV, "GITHUB_SHA", "local"))
    base = rstrip(ENV["THERAPY_BASE"], '/')
    stylesheet_href = isempty(base) ? "/styles.css" : "$(base)/styles.css"
    versioned_href = "$(stylesheet_href)?v=$(asset_version)"
    for (root, _, files) in walkdir(app.output_dir)
        for f in files
            endswith(f, ".html") || continue
            path = joinpath(root, f)
            content = read(path, String)
            if occursin("href=\"$(stylesheet_href)\"", content)
                content = replace(
                    content,
                    "href=\"$(stylesheet_href)\"" => "href=\"$(versioned_href)\"";
                    count = 1,
                )
                write(path, content)
            end
        end
    end
end
