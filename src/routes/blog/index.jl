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
                        "Therapy.jl: Compiling Pure-Julia Web Islands, Notebooks, and Plots to WasmGC",
                    ),
                ),
                P(
                    :class => "db-body text-[15px]",
                    "How Therapy.jl, WasmTarget.jl, Snapshot.jl, and WasmMakie.jl compile pure-Julia reactive islands to WebAssembly Garbage Collection (WasmGC). Full Chromium 149 keyed-table, server-side rendering (SSR), and stress-test benchmarks alongside vanillajs, SolidJS, Svelte 5, Vue 3, Leptos, React 19, Astro 5, and Qwik 1.12, plus where mature JavaScript and linear-memory WebAssembly stacks still win.",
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
