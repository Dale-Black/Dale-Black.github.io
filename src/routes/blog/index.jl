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
                    Span("December 4, 2026"),
                    Span("·"),
                    Span("16 min read"),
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
                    "*Intentionally hyperbolic headline, with the honest caveat right up front. On Chrome table and page-load benchmarks, pure-Julia Therapy.jl matches hand-written JavaScript on response time (1.06x), uses a third of the browser-engine memory of SolidJS at 10,000 rows (3.51 MB), and loads a single-counter page in 2.63 KB, alongside live Pluto notebooks (Snapshot.jl) and interactive 3D plots (WasmMakie.jl).",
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
