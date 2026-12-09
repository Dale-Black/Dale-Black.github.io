# Software route ("/software/"): Clean interactive dogfood showcase.
# Combines an outer sticky Therapy TableOfContents with a live 3D WasmMakie
# visual, two live Snapshot-embedded Pluto notebooks (each with its own scoped
# PlutoUI.TableOfContents()), and a clean package index.

let
    TOC_SECTIONS = Tuple{String, String}[
        ("dogfood-overview", "Overview"),
        ("live-3d-wasm", "3D Vascular Tree"),
        ("nb-basissim", "Notebook 1: CT Physics"),
        ("nb-vasculature", "Notebook 2: Blood Flow"),
        ("package-index", "Packages"),
    ]

    MOLLOI_PACKAGES = [
        (
            name = "BasisSimulator.jl",
            desc = "Simulates how X-rays form CT images and reconstructs scans across CPUs and all major GPUs (SoftwareX, 2026).",
            docs = "https://molloilab.github.io/BasisSimulator.jl/",
            repo = "https://github.com/MolloiLab/BasisSimulator.jl",
        ),
        (
            name = "Vasculature.jl",
            desc = "Generates 3D branching blood vessel networks, models blood flow, and builds digital organ phantoms on CPUs and GPUs.",
            docs = "https://molloilab.github.io/Vasculature.jl/",
            repo = "https://github.com/MolloiLab/Vasculature.jl",
        ),
        (
            name = "XrayAttenuation.jl",
            desc = "Looks up standard NIST X-ray absorption curves for elements, compounds, and body tissues.",
            docs = "",
            repo = "https://github.com/Dale-Black/XrayAttenuation.jl",
        ),
    ]

    GT_PACKAGES = [
        (
            name = "SpaceStation.jl",
            desc = "A desktop and remote workspace built around Pluto notebooks, with multi-file tabs, terminals, and coding-agent tools.",
            docs = "",
            repo = "https://github.com/GroupTherapyOrg/SpaceStation.jl",
        ),
        (
            name = "Therapy.jl",
            desc = "Builds fast, interactive websites in pure Julia, including file-based routing and embedded Pluto notebooks.",
            docs = "https://grouptherapyorg.github.io/Therapy.jl/",
            repo = "https://github.com/GroupTherapyOrg/Therapy.jl",
        ),
        (
            name = "Snapshot.jl",
            desc = "Exports interactive Pluto notebooks into standalone web pages whose sliders run directly in your browser with no server.",
            docs = "https://grouptherapyorg.github.io/Snapshot.jl/",
            repo = "https://github.com/GroupTherapyOrg/Snapshot.jl",
        ),
        (
            name = "WasmMakie.jl",
            desc = "Draws interactive 2D and 3D Makie plots directly on web canvases from compiled Julia.",
            docs = "https://grouptherapyorg.github.io/WasmMakie.jl/",
            repo = "https://github.com/GroupTherapyOrg/WasmMakie.jl",
        ),
        (
            name = "WasmTarget.jl",
            desc = "Compiles Julia code directly into small, standalone WebAssembly modules that run inside any modern browser.",
            docs = "https://grouptherapyorg.github.io/WasmTarget.jl/",
            repo = "https://github.com/GroupTherapyOrg/WasmTarget.jl",
        ),
        (
            name = "Recollect.jl",
            desc = "Adds typed database tables, queries, and live browser sync over WebSockets for Therapy.jl apps backed by SQLite or PostgreSQL.",
            docs = "https://grouptherapyorg.github.io/Recollect.jl/",
            repo = "https://github.com/GroupTherapyOrg/Recollect.jl",
        ),
    ]

    () -> begin
        nb_dir = joinpath(@__DIR__, "..", "..", "..", "notebooks-static")
        assets_base = site_href("/notebooks-static")

        PageWithTOC(
            TOC_SECTIONS,
            Div(
                :class => "space-y-16 sm:space-y-20",

                # 1. Overview
                Section(
                    :id => "dogfood-overview",
                    :class => "scroll-mt-24 space-y-4",
                    P(:class => "db-eyebrow", "Software"),
                    H1(
                        :class => "db-display text-4xl sm:text-5xl max-w-3xl",
                        "Scientific software, running live in your browser.",
                    ),
                    P(
                        :class => "db-lede max-w-3xl",
                        "This site is built with the open-source Julia tools I help maintain. ",
                        Strong(:class => "text-[var(--text)]", "Therapy.jl"),
                        " builds the website and navigation, ",
                        Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                        " draws the interactive 3D plot below directly in your browser, and ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " embeds two live ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks right on this page without needing a Julia server.",
                    ),
                ),

                # 2. Live 3D WasmMakie Showcase
                Section(
                    :id => "live-3d-wasm",
                    :class => "db-divider pt-12 scroll-mt-24 space-y-5",
                    Div(
                        :class => "flex flex-wrap items-baseline justify-between gap-4",
                        Div(
                            :class => "space-y-1.5 max-w-2xl",
                            P(:class => "db-eyebrow", "WasmMakie.jl · 3D Plot"),
                            H2(
                                :class => "db-title text-2xl sm:text-3xl",
                                "3D Coronary Vascular Tree",
                            ),
                            P(
                                :class => "db-body text-sm sm:text-[15px]",
                                "A 3D model of coronary arteries wrapping the heart muscle, computed and shaded live in your browser from Julia. Drag to rotate, scroll to zoom.",
                            ),
                        ),
                        A(
                            :href => "https://molloilab.github.io/Vasculature.jl/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-nav-ext-pill shrink-0",
                            Span("Vasculature.jl"),
                            Span(:class => "db-nav-ext-arrow", "↗"),
                        ),
                    ),
                    Div(
                        :class => "db-notebook-shell px-4 sm:px-7 py-6",
                        Div(
                            :class => "max-w-3xl mx-auto",
                            VesselTree3D(),
                        ),
                    ),
                ),

                # 3. Embedded Pluto Notebook 1: BasisSimulator.jl CT Physics
                Section(
                    :id => "nb-basissim",
                    :class => "db-divider pt-12 scroll-mt-24 space-y-5",
                    Div(
                        :class => "flex flex-wrap items-baseline justify-between gap-4",
                        Div(
                            :class => "space-y-1.5 max-w-2xl",
                            P(:class => "db-eyebrow", "Snapshot.jl · Pluto Notebook 1"),
                            H2(
                                :class => "db-title text-2xl sm:text-3xl",
                                "X-Ray Physics & CT Image Contrast",
                            ),
                            P(
                                :class => "db-body text-sm sm:text-[15px]",
                                "See how X-ray tube voltage, filtering, and energy choices change what a CT scan shows, using live sliders inside an embedded Pluto notebook.",
                            ),
                        ),
                        A(
                            :href => "https://molloilab.github.io/BasisSimulator.jl/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-nav-ext-pill shrink-0",
                            Span("BasisSimulator.jl"),
                            Span(:class => "db-nav-ext-arrow", "↗"),
                        ),
                    ),
                    Div(
                        :class => "db-notebook-shell",
                        Div(
                            :class => "db-notebook-bar",
                            Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "basissim_ct_physics.jl"),
                            Span(:class => "font-mono text-[11px] db-muted", "Pluto Notebook · Snapshot.jl"),
                        ),
                        Div(
                            :class => "px-4 sm:px-7 py-6",
                            SnapshotNotebook(
                                joinpath(nb_dir, "basissim_ct_physics.fragment.html");
                                assets_base = assets_base,
                            ),
                        ),
                    ),
                ),

                # 4. Embedded Pluto Notebook 2: Vasculature.jl Hemodynamics & 3D Perfusion
                Section(
                    :id => "nb-vasculature",
                    :class => "db-divider pt-12 scroll-mt-24 space-y-5",
                    Div(
                        :class => "flex flex-wrap items-baseline justify-between gap-4",
                        Div(
                            :class => "space-y-1.5 max-w-2xl",
                            P(:class => "db-eyebrow", "Snapshot.jl · Pluto Notebook 2"),
                            H2(
                                :class => "db-title text-2xl sm:text-3xl",
                                "Blood Flow & 3D Coronary Vessels",
                            ),
                            P(
                                :class => "db-body text-sm sm:text-[15px]",
                                "A second live Pluto notebook embedded on the same page with its own independent controls and table of contents.",
                            ),
                        ),
                        A(
                            :href => "https://grouptherapyorg.github.io/Snapshot.jl/composition/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-nav-ext-pill shrink-0",
                            Span("Snapshot Composition"),
                            Span(:class => "db-nav-ext-arrow", "↗"),
                        ),
                    ),
                    Div(
                        :class => "db-notebook-shell",
                        Div(
                            :class => "db-notebook-bar",
                            Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "vasculature_mmd_explorer.jl"),
                            Span(:class => "font-mono text-[11px] db-muted", "Pluto Notebook · Snapshot.jl"),
                        ),
                        Div(
                            :class => "px-4 sm:px-7 py-6",
                            SnapshotNotebook(
                                joinpath(nb_dir, "vasculature_mmd_explorer.fragment.html");
                                assets_base = assets_base,
                            ),
                        ),
                    ),
                ),

                # 5. Complete Package Index
                Section(
                    :id => "package-index",
                    :class => "db-divider pt-12 scroll-mt-24 space-y-10",
                    Div(
                        :class => "space-y-1.5 max-w-2xl",
                        P(:class => "db-eyebrow", "Directory"),
                        H2(:class => "db-title text-2xl sm:text-3xl", "Packages"),
                    ),
                    # MolloiLab group
                    Div(
                        :class => "space-y-4",
                        Div(
                            :class => "flex items-baseline justify-between gap-3",
                            H3(:class => "db-title text-lg", "MolloiLab · Medical Imaging"),
                            A(
                                :href => "https://github.com/MolloiLab",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "text-xs font-mono db-link",
                                "github.com/MolloiLab ↗",
                            ),
                        ),
                        Div(
                            :style => "display:grid;grid-template-columns:repeat(auto-fit, minmax(15rem, 1fr));gap:1rem;",
                            [
                                Div(
                                    :class => "db-card db-card-hover p-5 flex flex-col justify-between gap-3",
                                    Div(
                                        :class => "space-y-1.5",
                                        H4(:class => "font-semibold text-[var(--text)]", pkg.name),
                                        P(:class => "db-body text-[13.5px]", pkg.desc),
                                    ),
                                    Div(
                                        :class => "flex items-center gap-4 pt-2 border-t border-[var(--hairline)] text-xs font-mono",
                                        isempty(pkg.docs) ? nothing : A(
                                            :href => pkg.docs,
                                            :target => "_blank",
                                            :rel => "noopener noreferrer",
                                            :class => "db-link",
                                            "Docs ↗",
                                        ),
                                        A(
                                            :href => pkg.repo,
                                            :target => "_blank",
                                            :rel => "noopener noreferrer",
                                            :class => "db-link",
                                            "GitHub ↗",
                                        ),
                                    ),
                                )
                                for pkg in MOLLOI_PACKAGES
                            ]...,
                        ),
                    ),
                    # GroupTherapyOrg group
                    Div(
                        :class => "space-y-4",
                        Div(
                            :class => "flex items-baseline justify-between gap-3",
                            H3(:class => "db-title text-lg", "GroupTherapyOrg · Interactive Julia & Web Tools"),
                            A(
                                :href => "https://github.com/GroupTherapyOrg",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "text-xs font-mono db-link",
                                "github.com/GroupTherapyOrg ↗",
                            ),
                        ),
                        Div(
                            :class => "grid grid-cols-1 md:grid-cols-2 gap-4",
                            [
                                Div(
                                    :class => "db-card db-card-hover p-5 flex flex-col justify-between gap-3",
                                    Div(
                                        :class => "space-y-1.5",
                                        H4(:class => "font-semibold text-[var(--text)]", pkg.name),
                                        P(:class => "db-body text-[13.5px]", pkg.desc),
                                    ),
                                    Div(
                                        :class => "flex items-center gap-4 pt-2 border-t border-[var(--hairline)] text-xs font-mono",
                                        isempty(pkg.docs) ? nothing : A(
                                            :href => pkg.docs,
                                            :target => "_blank",
                                            :rel => "noopener noreferrer",
                                            :class => "db-link",
                                            "Docs ↗",
                                        ),
                                        A(
                                            :href => pkg.repo,
                                            :target => "_blank",
                                            :rel => "noopener noreferrer",
                                            :class => "db-link",
                                            "GitHub ↗",
                                        ),
                                    ),
                                )
                                for pkg in GT_PACKAGES
                            ]...,
                        ),
                    ),
                ),
            ),
        )
    end
end
