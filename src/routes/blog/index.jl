# Blog index route ("/blog/"): Clean editorial list of published posts.

function ()
    return Div(
        :class => "max-w-3xl space-y-10 pt-2",
        Div(
            :class => "space-y-3",
            P(:class => "db-eyebrow", "Writing"),
            H1(:class => "db-display text-4xl sm:text-5xl", "Blog"),
            P(
                :class => "db-lede",
                "Notes on medical imaging physics, Julia, and open-source scientific software.",
            ),
        ),
        Div(
            :class => "db-divider",
            Article(
                :class => "py-8 border-b border-[var(--hairline)] space-y-3",
                Div(
                    :class => "flex flex-wrap items-center gap-x-3 gap-y-1 text-xs font-mono db-muted",
                    Span("December 9, 2026"),
                    Span("·"),
                    Span("18 min read"),
                    Span("·"),
                    Span("Julia · WebAssembly · Benchmarks"),
                ),
                H2(
                    :class => "db-title text-2xl sm:text-[1.65rem] leading-snug",
                    A(
                        :href => site_href("/blog/therapy-wasmgc-fullstack"),
                        :class => "no-underline hover:text-[var(--accent)] transition-colors",
                        "Julia with WasmGC Now Has the Fastest Full-Stack Web Framework in the World*",
                    ),
                ),
                P(
                    :class => "db-body text-[15px]",
                    "*Intentionally hyperbolic headline, with the honest caveat right up front. On official Chrome 158 table benchmarks (PR #2181), Therapy.jl v0.5.0 finishes right behind hand-written JavaScript (1.09x weighted frame time, 1.14x framework execution time excluding browser paint), matches VanillaJS on total browser memory at 10,000 rows (13.45 MB), runs cleanly on Safari (WebKit 26.5), and loads a one-counter page in 3.25 KB, alongside live Pluto notebooks (Snapshot.jl), a 92.5 KB interactive 3D plot (WasmMakie.jl), live database sync (Recollect.jl), and static publishing on snapshot.show.",
                ),
                Div(
                    :class => "pt-1",
                    A(
                        :href => site_href("/blog/therapy-wasmgc-fullstack"),
                        :class => "text-sm font-mono db-link",
                        "Read post →",
                    ),
                ),
            ),
        ),
    )
end
