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
                    Span("December 3, 2026"),
                    Span("·"),
                    Span("10 min read"),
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
                    "Fastest compared with major full-stack frameworks on standard table and page-load benchmarks, and tied with hand-written vanilla JavaScript, with an immediate disclaimer that it is roughly a week old and tested on simple apps. How Therapy.jl, WasmTarget.jl, Snapshot.jl, and WasmMakie.jl fit together, what the numbers actually show, and where mature JavaScript frameworks still win.",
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
