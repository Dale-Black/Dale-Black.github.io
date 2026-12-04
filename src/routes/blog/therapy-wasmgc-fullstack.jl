# Blog post ("/blog/therapy-wasmgc-fullstack"):
# Peer-reviewed-style technical launch post on Therapy.jl + WasmTarget.jl + Snapshot.jl + WasmMakie.jl.
# Written strictly under Dale Black's writing style guide (plain English first, zero jargon,
# zero em-dashes, zero semicolons in prose, verified reproducible numbers only).

let
    TOC_SECTIONS = Tuple{String, String}[
        ("tldr", "TL;DR & Disclaimers"),
        ("background", "Background"),
        ("methods", "Methods"),
        ("results-ergonomics", "Results: Ergonomics"),
        ("results-speed", "Results: Speed & Memory"),
        ("results-loading", "Results: Page Load Size"),
        ("results-addons", "Results: Pluto & 3D Plots"),
        ("discussion", "Discussion"),
        ("limitations", "Limitations & Roadmap"),
        ("conclusion", "Conclusion"),
        ("reproduce", "Reproduce & Disclosures"),
    ]

    # Verified benchmark data from Therapy.jl/docs/src/routes/benchmarks/index.jl
    # Chromium 149.0.7827.55, macOS arm64 (Apple Silicon), n = 15 trials per op, median +/- IQR.
    KEYED_ROWS = [
        (
            name = "vanillajs",
            sub = "Hand-written JS",
            frame_geo = 1.06,
            cpu_geo = 1.09,
            create1k = "20.5 ± 0.5",
            create10k = "221.4 ± 9.3",
            heap10k = 3.35,
            heap_str = "3.35 MB",
            transfer = "2.96 KB",
            is_therapy = false,
            is_best_peer_frame = true,
            is_best_peer_cpu = true,
            is_best_peer_heap = true,
            is_best_peer_xfer = true,
        ),
        (
            name = "Therapy.jl",
            sub = "Per-row · -Os",
            frame_geo = 1.06,
            cpu_geo = 1.08,
            create1k = "21.8 ± 1.3",
            create10k = "228.4 ± 11.4",
            heap10k = 3.51,
            heap_str = "3.51 MB",
            transfer = "11.09 KB",
            is_therapy = true,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "Therapy.jl",
            sub = "Batched · -O3",
            frame_geo = 1.06,
            cpu_geo = 1.08,
            create1k = "21.5 ± 0.8",
            create10k = "234.0 ± 13.1",
            heap10k = 3.88,
            heap_str = "3.88 MB",
            transfer = "11.69 KB",
            is_therapy = true,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "Therapy.jl",
            sub = "Batched · -Os",
            frame_geo = 1.09,
            cpu_geo = 1.06,
            create1k = "20.9 ± 0.4",
            create10k = "230.5 ± 13.6",
            heap10k = 3.88,
            heap_str = "3.88 MB",
            transfer = "11.64 KB",
            is_therapy = true,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "SolidJS 1.9",
            sub = "Fine-grained JS",
            frame_geo = 1.07,
            cpu_geo = 1.91,
            create1k = "21.2 ± 0.3",
            create10k = "246.2 ± 9.0",
            heap10k = 10.89,
            heap_str = "10.89 MB",
            transfer = "4.88 KB",
            is_therapy = false,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "Svelte 5.42",
            sub = "Compiled JS",
            frame_geo = 1.09,
            cpu_geo = 2.55,
            create1k = "23.1 ± 0.6",
            create10k = "243.0 ± 11.6",
            heap10k = 11.23,
            heap_str = "11.23 MB",
            transfer = "10.62 KB",
            is_therapy = false,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "Leptos 0.7",
            sub = "Rust -> Wasm",
            frame_geo = 1.15,
            cpu_geo = 2.67,
            create1k = "25.7 ± 0.3",
            create10k = "280.5 ± 12.5",
            heap10k = 8.83,
            heap_str = "8.83 MB*",
            transfer = "62.74 KB",
            is_therapy = false,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "Vue 3.5",
            sub = "Virtual DOM JS",
            frame_geo = 1.16,
            cpu_geo = 4.05,
            create1k = "26.9 ± 1.3",
            create10k = "282.6 ± 8.2",
            heap10k = 19.71,
            heap_str = "19.71 MB",
            transfer = "25.54 KB",
            is_therapy = false,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
        (
            name = "React 19",
            sub = "Virtual DOM JS",
            frame_geo = 1.43,
            cpu_geo = 7.46,
            create1k = "27.6 ± 1.4",
            create10k = "458.6 ± 17.2",
            heap10k = 21.54,
            heap_str = "21.54 MB",
            transfer = "59.89 KB",
            is_therapy = false,
            is_best_peer_frame = false,
            is_best_peer_cpu = false,
            is_best_peer_heap = false,
            is_best_peer_xfer = false,
        ),
    ]

    # Chart rows (one clean representative Therapy.jl row: general per-row -Os, zero batching)
    CHART_FWS = [
        (label = "Therapy.jl (Per-row -Os)", frame = 1.06, cpu = 1.08, heap = 3.51, heap_txt = "3.51 MB", kind = :therapy),
        (label = "vanillajs (Hand-written)", frame = 1.06, cpu = 1.09, heap = 3.35, heap_txt = "3.35 MB", kind = :vanilla),
        (label = "SolidJS 1.9", frame = 1.07, cpu = 1.91, heap = 10.89, heap_txt = "10.89 MB", kind = :peer),
        (label = "Svelte 5.42", frame = 1.09, cpu = 2.55, heap = 11.23, heap_txt = "11.23 MB", kind = :peer),
        (label = "Leptos 0.7 (Rust)", frame = 1.15, cpu = 2.67, heap = 8.83, heap_txt = "8.83 MB*", kind = :peer),
        (label = "Vue 3.5", frame = 1.16, cpu = 4.05, heap = 19.71, heap_txt = "19.71 MB", kind = :peer),
        (label = "React 19", frame = 1.43, cpu = 7.46, heap = 21.54, heap_txt = "21.54 MB", kind = :peer),
    ]

    SSR_ROWS = [
        (name = "Therapy.jl", sub = "External .wasm · eager", html = 0.79, jswasm = 1.83, total = 2.63, fcp = "68 ms", interactive = "58.8 ms", click1 = "17.7 ms", ratio = "1.0x", is_therapy = true),
        (name = "Astro 5 + Preact", sub = "client:load", html = 2.31, jswasm = 7.13, total = 9.44, fcp = "72 ms", interactive = "63.3 ms", click1 = "19.2 ms", ratio = "3.6x", is_therapy = false),
        (name = "Astro 5 + SolidJS", sub = "client:load", html = 2.51, jswasm = 7.58, total = 10.09, fcp = "68 ms", interactive = "60.7 ms", click1 = "21.5 ms", ratio = "3.8x", is_therapy = false),
        (name = "Astro 5 + Svelte 5", sub = "client:load", html = 2.32, jswasm = 13.11, total = 15.43, fcp = "64 ms", interactive = "58.2 ms", click1 = "15.6 ms", ratio = "5.9x", is_therapy = false),
        (name = "Qwik 1.12", sub = "Resumable SSR*", html = 1.50, jswasm = 22.38, total = 23.87, fcp = "72 ms", interactive = "64.9 ms", click1 = "28.7 ms", ratio = "9.1x", is_therapy = false),
    ]

    STRESS_ROWS = [
        (
            test = "1,000-Row Emoji and Multibyte Text Churn",
            peer = "vanillajs: 0.49 ms CPU (12.30 ms total)",
            therapy = "0.51 ms CPU (12.45 ms total)",
            note = "Reuses a cached UTF-16 buffer across the browser boundary, staying within 4% of hand-written JavaScript.",
        ),
        (
            test = "Large Embedded Data (32,000 Floats)",
            peer = "Pure JS: 274.7 KB gz, 47.1 ms ready",
            therapy = "240.4 KB gz, 50.4 ms ready",
            note = "Stores numeric arrays in binary WasmGC data segments, transferring 12.5% less gzipped data than pure JavaScript.",
        ),
        (
            test = "1,000-Row Random Shuffle and Full Reverse",
            peer = "vanillajs: 7.52 / 7.40 ms, SolidJS: 7.87 / 7.56 ms",
            therapy = "8.07 / 7.83 ms total",
            note = "Hand-written JavaScript and SolidJS stay ahead when 940 to 999 existing table rows move in one frame.",
        ),
        (
            test = "Dynamic Runtime Reactive Graphs",
            peer = "SolidJS: 1,000-node dynamic chain in 66.8 ms",
            therapy = "Static compile-time graphs only (up to 130 effects tested)",
            note = "Therapy.jl compiles reactive dependencies ahead of time, so signals cannot be spawned inside arbitrary runtime loops.",
        ),
    ]

    esc_html(s::AbstractString) = replace(String(s), "&" => "&amp;", "<" => "&lt;", ">" => "&gt;")
    tok_span(cls::String, text::AbstractString) = "<span class=\"tok-$(cls)\">$(esc_html(text))</span>"

    JL_KEYWORDS = Set([
        "struct", "mutable", "function", "end", "return", "do", "const", "let",
        "if", "elseif", "else", "for", "while", "in", "using", "import", "export",
        "module", "begin", "true", "false", "nothing", "try", "catch", "finally", "where",
    ])
    JS_KEYWORDS = Set([
        "function", "const", "let", "var", "return", "import", "from", "export",
        "default", "if", "else", "true", "false", "null", "undefined",
    ])

    is_id_start(c::Char) = isletter(c) || c == '_'
    is_id_char(c::Char) = isletter(c) || isdigit(c) || c == '_' || c == '!'

    function highlight_julia(code::String)
        io = IOBuffer()
        i = firstindex(code)
        last_i = lastindex(code)
        prev_char = '\0'
        after_fn = false
        after_struct = false
        while i <= last_i
            c = code[i]
            if c == '#'
                j = i
                while j <= last_i && code[j] != '\n'
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("cmt", slice))
                prev_char = ' '
                i = j
            elseif c == '"'
                j = nextind(code, i)
                while j <= last_i
                    cj = code[j]
                    if cj == '\\' && nextind(code, j) <= last_i
                        j = nextind(code, nextind(code, j))
                    elseif cj == '"'
                        j = nextind(code, j)
                        break
                    else
                        j = nextind(code, j)
                    end
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("str", slice))
                prev_char = '"'
                i = j
            elseif c == '@' && nextind(code, i) <= last_i && is_id_start(code[nextind(code, i)])
                j = nextind(code, i)
                while j <= last_i && is_id_char(code[j])
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("macro", slice))
                prev_char = 'a'
                i = j
            elseif (c == ':' && nextind(code, i) <= last_i && code[nextind(code, i)] == ':') ||
                   (c == '=' && nextind(code, i) <= last_i && (code[nextind(code, i)] == '>' || code[nextind(code, i)] == '=')) ||
                   (c == '-' && nextind(code, i) <= last_i && code[nextind(code, i)] == '>')
                j = nextind(code, i)
                write(io, tok_span("op", SubString(code, i, j)))
                prev_char = code[j]
                i = nextind(code, j)
            elseif c == ':' && nextind(code, i) <= last_i && is_id_start(code[nextind(code, i)]) &&
                   !(is_id_char(prev_char) || prev_char == ')' || prev_char == ']')
                j = nextind(code, i)
                while j <= last_i && is_id_char(code[j])
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("sym", slice))
                prev_char = 'a'
                i = j
            elseif isdigit(c) && !is_id_char(prev_char)
                j = nextind(code, i)
                while j <= last_i && (isdigit(code[j]) || (code[j] == '.' && nextind(code, j) <= last_i && isdigit(code[nextind(code, j)])))
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("num", slice))
                prev_char = '0'
                i = j
            elseif is_id_start(c)
                j = nextind(code, i)
                while j <= last_i && is_id_char(code[j])
                    j = nextind(code, j)
                end
                word = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                next_c = j <= last_i ? code[j] : '\0'
                if word in JL_KEYWORDS
                    write(io, tok_span("kw", word))
                    after_fn = (word == "function")
                    after_struct = (word == "struct")
                elseif after_fn
                    write(io, tok_span("fn", word))
                    after_fn = false
                elseif after_struct
                    write(io, tok_span("type", word))
                    after_struct = false
                elseif isuppercase(first(word))
                    write(io, tok_span("type", word))
                elseif next_c == '('
                    write(io, tok_span("fn", word))
                else
                    write(io, esc_html(word))
                end
                prev_char = 'a'
                i = j
            elseif c == '=' || c == '+' || c == '-' || c == '*' || c == ';'
                write(io, tok_span("op", string(c)))
                prev_char = c
                i = nextind(code, i)
            else
                write(io, esc_html(string(c)))
                if !isspace(c)
                    after_fn = false
                    after_struct = false
                end
                prev_char = c
                i = nextind(code, i)
            end
        end
        return String(take!(io))
    end

    function highlight_jsx(code::String)
        io = IOBuffer()
        i = firstindex(code)
        last_i = lastindex(code)
        prev_char = '\0'
        after_fn = false
        in_tag = false
        brace_depth = 0
        while i <= last_i
            c = code[i]
            if c == '/' && nextind(code, i) <= last_i && code[nextind(code, i)] == '/'
                j = i
                while j <= last_i && code[j] != '\n'
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("cmt", slice))
                prev_char = ' '
                i = j
            elseif c == '"' || c == '\''
                q = c
                j = nextind(code, i)
                while j <= last_i
                    cj = code[j]
                    if cj == '\\' && nextind(code, j) <= last_i
                        j = nextind(code, nextind(code, j))
                    elseif cj == q
                        j = nextind(code, j)
                        break
                    else
                        j = nextind(code, j)
                    end
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("str", slice))
                prev_char = q
                i = j
            elseif c == '<' && nextind(code, i) <= last_i
                n1 = nextind(code, i)
                c1 = code[n1]
                if c1 == '/' && nextind(code, n1) <= last_i && isletter(code[nextind(code, n1)])
                    write(io, tok_span("punct", "</"))
                    j = nextind(code, n1)
                    k = j
                    while k <= last_i && (isletter(code[k]) || isdigit(code[k]))
                        k = nextind(code, k)
                    end
                    tag = k <= last_i ? SubString(code, j, prevind(code, k)) : SubString(code, j, last_i)
                    write(io, tok_span(isuppercase(first(tag)) ? "type" : "tag", tag))
                    if k <= last_i && code[k] == '>'
                        write(io, tok_span("punct", ">"))
                        k = nextind(code, k)
                    end
                    in_tag = false
                    prev_char = '>'
                    i = k
                elseif isletter(c1)
                    write(io, tok_span("punct", "<"))
                    k = n1
                    while k <= last_i && (isletter(code[k]) || isdigit(code[k]))
                        k = nextind(code, k)
                    end
                    tag = k <= last_i ? SubString(code, n1, prevind(code, k)) : SubString(code, n1, last_i)
                    write(io, tok_span(isuppercase(first(tag)) ? "type" : "tag", tag))
                    in_tag = true
                    brace_depth = 0
                    prev_char = 'a'
                    i = k
                else
                    write(io, esc_html("<"))
                    prev_char = '<'
                    i = n1
                end
            elseif in_tag && brace_depth == 0 && c == '>'
                write(io, tok_span("punct", ">"))
                in_tag = false
                prev_char = '>'
                i = nextind(code, i)
            elseif c == '=' && nextind(code, i) <= last_i && code[nextind(code, i)] == '>'
                write(io, tok_span("op", "=>"))
                prev_char = '>'
                i = nextind(code, nextind(code, i))
            elseif isdigit(c) && !is_id_char(prev_char)
                j = nextind(code, i)
                while j <= last_i && (isdigit(code[j]) || (code[j] == '.' && nextind(code, j) <= last_i && isdigit(code[nextind(code, j)])))
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("num", slice))
                prev_char = '0'
                i = j
            elseif is_id_start(c)
                j = nextind(code, i)
                while j <= last_i && (isletter(code[j]) || isdigit(code[j]) || code[j] == '_')
                    j = nextind(code, j)
                end
                word = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                next_c = j <= last_i ? code[j] : '\0'
                if word in JS_KEYWORDS
                    write(io, tok_span("kw", word))
                    after_fn = (word == "function")
                elseif after_fn
                    write(io, tok_span("fn", word))
                    after_fn = false
                elseif in_tag && brace_depth == 0 && next_c == '='
                    write(io, tok_span("sym", word))
                elseif next_c == '('
                    write(io, tok_span("fn", word))
                else
                    write(io, esc_html(word))
                end
                prev_char = 'a'
                i = j
            elseif c == '{'
                if in_tag
                    brace_depth += 1
                end
                write(io, tok_span("punct", "{"))
                prev_char = c
                i = nextind(code, i)
            elseif c == '}'
                if in_tag && brace_depth > 0
                    brace_depth -= 1
                end
                write(io, tok_span("punct", "}"))
                prev_char = c
                i = nextind(code, i)
            elseif c == '=' || c == '+' || c == '-' || c == '*'
                write(io, tok_span("op", string(c)))
                prev_char = c
                i = nextind(code, i)
            else
                write(io, esc_html(string(c)))
                if !isspace(c)
                    after_fn = false
                end
                prev_char = c
                i = nextind(code, i)
            end
        end
        return String(take!(io))
    end

    function highlight_bash(code::String)
        io = IOBuffer()
        for (idx, line) in enumerate(split(code, '\n'))
            idx > 1 && write(io, '\n')
            s = String(line)
            if startswith(lstrip(s), "#")
                write(io, tok_span("cmt", s))
                continue
            end
            i = firstindex(s)
            last_i = lastindex(s)
            first_word = true
            while i <= last_i
                c = s[i]
                if c == '\'' || c == '"'
                    q = c
                    j = nextind(s, i)
                    while j <= last_i && s[j] != q
                        j = nextind(s, j)
                    end
                    j = j <= last_i ? nextind(s, j) : j
                    slice = j <= last_i ? SubString(s, i, prevind(s, j)) : SubString(s, i, last_i)
                    write(io, tok_span("str", slice))
                    first_word = false
                    i = j
                elseif c == '-' && (i == firstindex(s) || isspace(s[prevind(s, i)]))
                    j = nextind(s, i)
                    while j <= last_i && !isspace(s[j])
                        j = nextind(s, j)
                    end
                    slice = j <= last_i ? SubString(s, i, prevind(s, j)) : SubString(s, i, last_i)
                    write(io, tok_span("sym", slice))
                    first_word = false
                    i = j
                elseif first_word && isletter(c)
                    j = nextind(s, i)
                    while j <= last_i && !isspace(s[j])
                        j = nextind(s, j)
                    end
                    slice = j <= last_i ? SubString(s, i, prevind(s, j)) : SubString(s, i, last_i)
                    write(io, tok_span("fn", slice))
                    first_word = false
                    i = j
                else
                    write(io, esc_html(string(c)))
                    if !isspace(c)
                        first_word = false
                    end
                    i = nextind(s, i)
                end
            end
        end
        return String(take!(io))
    end

    function highlight_code(code::String, lang::String)
        l = lowercase(lang)
        if l == "julia"
            return highlight_julia(code)
        elseif l == "jsx" || l == "tsx" || l == "js"
            return highlight_jsx(code)
        elseif l == "bash" || l == "sh"
            return highlight_bash(code)
        else
            return esc_html(code)
        end
    end

    code_box(code::String, lang::String, filename::String = "") = Div(
        :class => "blog-code-box",
        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;overflow:hidden;display:flex;flex-direction:column;",
        isempty(filename) ? nothing : Div(
            :style => "padding:0.48rem 0.9rem;border-bottom:1px solid var(--hairline);background:var(--surface-2);display:flex;justify-content:space-between;align-items:center;gap:0.75rem;",
            Span(:class => "font-mono text-xs font-medium text-[var(--text)]", filename),
            Span(:class => "font-mono text-[11px] db-muted", lang),
        ),
        Pre(
            :style => "margin:0;padding:0.95rem 1.05rem;overflow-x:auto;font-size:0.8rem;line-height:1.62;font-family:var(--font-mono);flex:1;background:transparent;",
            Code(:class => "db-syn", RawHtml(highlight_code(code, lang))),
        ),
    )

    bar_color(kind::Symbol) = if kind === :therapy
        "var(--accent)"
    elseif kind === :vanilla
        "var(--text)"
    else
        "var(--text-3)"
    end

    render_metric_bars(panel_id::String, subtitle::String, items::Vector, max_val::Float64; visible::Bool = true) = Div(
        Symbol("data-blog-chart-panel") => panel_id,
        :style => visible ? "display:block;" : "display:none;",
        P(:class => "text-xs font-mono db-muted mb-4", subtitle),
        Div(
            :class => "space-y-3",
            [
                begin
                    pct = max(4.0, round(100.0 * it.val / max_val; digits = 1))
                    Div(
                        :style => "display:grid;grid-template-columns:minmax(10.5rem, 13.5rem) minmax(0,1fr) 5.5rem;align-items:center;gap:0.75rem;",
                        Div(
                            :class => it.kind === :therapy ? "text-xs font-semibold text-[var(--text)]" : "text-xs db-body",
                            it.label,
                        ),
                        Div(
                            :style => "height:0.65rem;background:var(--surface-2);border-radius:2px;overflow:hidden;border:1px solid var(--hairline);",
                            Div(
                                :style => "height:100%;width:$(pct)%;background:$(bar_color(it.kind));border-radius:1px;",
                            ),
                        ),
                        Div(
                            :class => it.kind === :therapy ? "text-right text-xs font-mono font-semibold text-[var(--text)] tabular-nums" : "text-right text-xs font-mono db-muted tabular-nums",
                            it.txt,
                        ),
                    )
                end
                for it in items
            ]...,
        ),
    )

    # Figure 1: Three clearly bounded environment columns (Code -> Server/Build -> Browser)
    # crossed by two horizontal execution paths (Static/Server vs Compiled WasmGC).
    ARCH_SVG = """<svg viewBox="0 0 880 392" width="100%" role="img" aria-label="Architecture diagram showing three environment zones from left to right: Your Julia Code, Server and Build, and User's Browser, across static server rendering and compiled WasmGC paths" style="display:block;max-width:100%;height:auto;font-family:var(--font-sans);">
  <defs>
    <marker id="arr-ink" viewBox="0 0 10 10" refX="8.5" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
      <path d="M 1 1.5 L 8.5 5 L 1 8.5 z" fill="var(--text-2)"/>
    </marker>
  </defs>

  <!-- Three Environment Column Zones -->
  <rect x="10" y="10" width="256" height="372" rx="8" fill="var(--surface-2)" stroke="var(--hairline-strong)" stroke-width="1"/>
  <text x="24" y="30" font-size="11" font-weight="700" font-family="var(--font-mono)" fill="var(--text)" letter-spacing="0.05em">1. YOUR JULIA CODE</text>
  <text x="24" y="45" font-size="10.5" fill="var(--text-3)">Source files in your repo</text>
  <line x1="10" y1="56" x2="266" y2="56" stroke="var(--hairline)" stroke-width="1"/>

  <rect x="298" y="10" width="282" height="372" rx="8" fill="var(--surface-2)" stroke="var(--hairline-strong)" stroke-width="1"/>
  <text x="312" y="30" font-size="11" font-weight="700" font-family="var(--font-mono)" fill="var(--text)" letter-spacing="0.05em">2. SERVER &amp; BUILD</text>
  <text x="312" y="45" font-size="10.5" fill="var(--text-3)">Runs on your server or at build time</text>
  <line x1="298" y1="56" x2="580" y2="56" stroke="var(--hairline)" stroke-width="1"/>

  <rect x="612" y="10" width="258" height="372" rx="8" fill="var(--surface-2)" stroke="var(--hairline-strong)" stroke-width="1"/>
  <text x="626" y="30" font-size="11" font-weight="700" font-family="var(--font-mono)" fill="var(--text)" letter-spacing="0.05em">3. USER'S BROWSER</text>
  <text x="626" y="45" font-size="10.5" fill="var(--text-3)">Executes on the visitor's device</text>
  <line x1="612" y1="56" x2="870" y2="56" stroke="var(--hairline)" stroke-width="1"/>

  <!-- Lane 1 Labels (strictly inside each column) -->
  <text x="24" y="76" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">STATIC &amp; SERVER PATH</text>
  <text x="312" y="76" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">HTML RENDERING</text>
  <text x="626" y="76" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">ZERO CLIENT FRAMEWORK</text>

  <!-- Lane 1 Cards -->
  <rect x="24" y="88" width="228" height="58" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="38" y="111" font-size="12.5" font-weight="600" fill="var(--text)">Pages &amp; API Routes</text>
  <text x="38" y="130" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">src/routes/*.jl (plain Julia)</text>

  <rect x="312" y="88" width="254" height="58" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="326" y="111" font-size="12.5" font-weight="600" fill="var(--text)">Therapy.jl Server &amp; SSR</text>
  <text x="326" y="130" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">Oxygen-style HTTP · View Transitions</text>

  <rect x="626" y="88" width="230" height="58" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="111" font-size="12.5" font-weight="600" fill="var(--text)">Instant Static HTML</text>
  <text x="640" y="130" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">0.79 KB gz · SPA-like navigation</text>

  <!-- Lane 1 Arrows -->
  <line x1="252" y1="117" x2="306" y2="117" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>
  <line x1="566" y1="117" x2="620" y2="117" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>

  <!-- Horizontal Swimlane Separators (contained cleanly within each column zone) -->
  <line x1="20" y1="164" x2="256" y2="164" stroke="var(--hairline-strong)" stroke-width="1" stroke-dasharray="4 4"/>
  <line x1="308" y1="164" x2="570" y2="164" stroke="var(--hairline-strong)" stroke-width="1" stroke-dasharray="4 4"/>
  <line x1="622" y1="164" x2="860" y2="164" stroke="var(--hairline-strong)" stroke-width="1" stroke-dasharray="4 4"/>

  <!-- Lane 2 Labels (strictly inside each column) -->
  <text x="24" y="183" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">COMPILED WASMGC PATH</text>
  <text x="312" y="183" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">AOT COMPILATION</text>
  <text x="626" y="183" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">INTERACTIVE ONLY</text>

  <!-- Lane 2 Column 1 (three source inputs) -->
  <rect x="24" y="196" width="228" height="48" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="38" y="217" font-size="12.5" font-weight="600" fill="var(--text)">@island UI Widgets</text>
  <text x="38" y="233" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">signals, memos, keyed For</text>

  <rect x="24" y="256" width="228" height="48" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="38" y="277" font-size="12.5" font-weight="600" fill="var(--text)">Pluto.jl Notebooks</text>
  <text x="38" y="293" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">Snapshot.jl (@bind graph)</text>

  <rect x="24" y="316" width="228" height="48" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="38" y="337" font-size="12.5" font-weight="600" fill="var(--text)">2D / 3D Scientific Plots</text>
  <text x="38" y="353" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">WasmMakie.jl (Axis, Axis3)</text>

  <!-- Lane 2 Column 2 (compiler focal card) -->
  <rect x="312" y="196" width="254" height="168" rx="5" fill="var(--surface)" stroke="var(--text)" stroke-width="1.4"/>
  <text x="326" y="221" font-size="13" font-weight="700" fill="var(--text)">WasmTarget.jl Compiler</text>
  <text x="326" y="244" font-size="11.5" fill="var(--text-2)">1. Julia type inference &amp; overlays</text>
  <text x="326" y="263" font-size="11.5" fill="var(--text-2)">2. Emits compact WasmGC binary</text>
  <text x="326" y="282" font-size="11.5" fill="var(--text-2)">3. Optimizes with wasm-opt</text>
  <line x1="326" y1="299" x2="552" y2="299" stroke="var(--hairline-strong)" stroke-width="1"/>
  <text x="326" y="321" font-size="10" font-family="var(--font-mono)" fill="var(--text-2)">Counter: 0.53 KB gz</text>
  <text x="326" y="341" font-size="10" font-family="var(--font-mono)" fill="var(--text-2)">Keyed 10k table: 11.1 KB gz</text>

  <!-- Lane 2 Column 3 (browser runtime cards) -->
  <rect x="626" y="196" width="230" height="76" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="219" font-size="12.5" font-weight="600" fill="var(--text)">Direct DOM Updates</text>
  <text x="640" y="237" font-size="11" fill="var(--text-2)">Browser GC + wasm:js-string</text>
  <text x="640" y="256" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">No Virtual DOM · 1.06x frame</text>

  <rect x="626" y="288" width="230" height="76" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="311" font-size="12.5" font-weight="600" fill="var(--text)">Live Notebooks &amp; Canvas2D</text>
  <text x="640" y="329" font-size="11" fill="var(--text-2)">Native DOM components</text>
  <text x="640" y="348" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">No iframes · no Julia server</text>

  <!-- Lane 2 Arrows -->
  <line x1="252" y1="220" x2="306" y2="220" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>
  <line x1="252" y1="280" x2="306" y2="280" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>
  <line x1="252" y1="340" x2="306" y2="340" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>

  <line x1="566" y1="234" x2="620" y2="234" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>
  <line x1="566" y1="326" x2="620" y2="326" stroke="var(--text-2)" stroke-width="1.25" marker-end="url(#arr-ink)"/>
</svg>"""

    CHART_TOGGLE_JS = """<script>(function(){
document.addEventListener('click',function(e){
  var btn=e.target.closest('[data-blog-chart-tab]');
  if(!btn)return;
  var box=btn.closest('[data-blog-chart]');
  if(!box)return;
  var target=btn.getAttribute('data-blog-chart-tab');
  box.querySelectorAll('[data-blog-chart-tab]').forEach(function(b){
    var on=b===btn;
    b.setAttribute('data-active',on?'true':'false');
    b.setAttribute('aria-selected',on?'true':'false');
  });
  box.querySelectorAll('[data-blog-chart-panel]').forEach(function(p){
    p.style.display=(p.getAttribute('data-blog-chart-panel')===target)?'block':'none';
  });
});
})();</script>
<style>
/* Deterministic high-contrast light + dark syntax theme (immune to Prism/hljs overrides) */
.blog-code-box pre,
.blog-code-box pre code.db-syn {
  display: block;
  background: transparent !important;
  color: #1f2328 !important;
  text-shadow: none !important;
  padding: 0;
}
.blog-code-box .tok-kw    { color: #cf222e; font-weight: 500; }
.blog-code-box .tok-macro { color: #8250df; font-weight: 600; }
.blog-code-box .tok-fn    { color: #6639ba; font-weight: 500; }
.blog-code-box .tok-type  { color: #953800; font-weight: 500; }
.blog-code-box .tok-tag   { color: #116329; font-weight: 500; }
.blog-code-box .tok-sym   { color: #0550ae; }
.blog-code-box .tok-num   { color: #0550ae; }
.blog-code-box .tok-str   { color: #0e6b58; }
.blog-code-box .tok-op    { color: #cf222e; }
.blog-code-box .tok-punct { color: #6e7781; }
.blog-code-box .tok-cmt   { color: #6e7781; font-style: italic; }

.dark .blog-code-box pre,
.dark .blog-code-box pre code.db-syn { color: #e6edf3 !important; }
.dark .blog-code-box .tok-kw    { color: #ff7b72; }
.dark .blog-code-box .tok-macro { color: #d2a8ff; }
.dark .blog-code-box .tok-fn    { color: #d2a8ff; }
.dark .blog-code-box .tok-type  { color: #ffa657; }
.dark .blog-code-box .tok-tag   { color: #7ee787; }
.dark .blog-code-box .tok-sym   { color: #79c0ff; }
.dark .blog-code-box .tok-num   { color: #79c0ff; }
.dark .blog-code-box .tok-str   { color: #a5d6ff; }
.dark .blog-code-box .tok-op    { color: #ff7b72; }
.dark .blog-code-box .tok-punct { color: #8b949e; }
.dark .blog-code-box .tok-cmt   { color: #8b949e; }

.blog-syn-tab {
  font-family: var(--font-mono);
  font-size: 11px;
  line-height: 1;
  padding: 0.28rem 0.52rem;
  border-radius: 4px;
  border: 1px solid transparent;
  background: transparent;
  color: var(--text-3);
  cursor: pointer;
  transition: color 120ms ease, background-color 120ms ease, border-color 120ms ease;
}
.blog-syn-tab:hover { color: var(--text); }
.blog-syn-tab[data-active="true"] {
  color: var(--text);
  font-weight: 600;
  background: var(--surface);
  border-color: var(--hairline-strong);
}

.blog-details {
  border: 1px solid var(--hairline-strong);
  border-radius: 0.5rem;
  background: var(--surface);
  overflow: hidden;
}
.blog-details > summary {
  list-style: none;
  cursor: pointer;
  padding: 0.68rem 0.95rem;
  background: var(--surface-2);
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
  font-size: 0.84rem;
  font-weight: 500;
  color: var(--text);
  user-select: none;
}
.blog-details > summary::-webkit-details-marker { display: none; }
.blog-details > summary .blog-chev {
  font-family: var(--font-mono);
  font-size: 0.78rem;
  color: var(--text-3);
  transition: transform 160ms ease;
}
.blog-details[open] > summary {
  border-bottom: 1px solid var(--hairline);
}
.blog-details[open] > summary .blog-chev {
  transform: rotate(90deg);
}
.blog-details-body {
  padding: 0.95rem 1.05rem;
}
</style>"""

    () -> begin
        nb_dir = joinpath(@__DIR__, "..", "..", "..", "notebooks-static")
        assets_base = site_href("/notebooks-static")

        frame_items = [(label = r.label, val = r.frame, txt = "$(r.frame)x", kind = r.kind) for r in CHART_FWS]
        cpu_items = [(label = r.label, val = r.cpu, txt = "$(r.cpu)x", kind = r.kind) for r in CHART_FWS]
        heap_items = [(label = r.label, val = r.heap, txt = r.heap_txt, kind = r.kind) for r in CHART_FWS]

        PageWithTOC(
            TOC_SECTIONS,
            Article(
                :class => "max-w-3xl space-y-12",

                # Header
                Div(
                    :class => "space-y-4",
                    Div(
                        :class => "flex flex-wrap items-center gap-x-3 gap-y-1 text-xs font-mono db-muted",
                        A(
                            :href => site_href("/blog/"),
                            :class => "db-link no-underline",
                            "← Blog",
                        ),
                        Span("·"),
                        Span("December 4, 2026"),
                        Span("·"),
                        Span("Dale Black"),
                        Span("·"),
                        Span("10 min read"),
                    ),
                    H1(
                        :class => "db-display text-3xl sm:text-[2.6rem] leading-[1.09]",
                        "Julia with WasmGC Now Has the Fastest Full-Stack Web Framework in the World*",
                    ),
                    P(
                        :class => "db-lede text-[1.03rem]",
                        "A pure-Julia full-stack web framework that compiles interactive components to WebAssembly Garbage Collection, paired with live embedded Pluto notebooks and interactive 3D Makie plots that run straight in the browser with no server.",
                    ),
                ),

                # TL;DR & Immediate Upfront Disclaimer
                Section(
                    :id => "tldr",
                    :class => "db-divider pt-8 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "Abstract · TL;DR & The Asterisk"),
                    P(
                        :style => "font-size:1.05rem;line-height:1.6;color:var(--text);font-weight:500;",
                        "*Fastest compared with major full-stack frameworks on standard table and page-load benchmarks, and essentially tied with hand-written vanilla JavaScript.",
                    ),
                    Div(
                        :class => "space-y-4",
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            "The title is deliberately hyperbolic and far too early to claim broadly, so here are the caveats up front. Therapy.jl in its current compiled form is roughly a week old, has almost no external users yet, and has only been measured on standard benchmark apps and small sites (including the website you are reading right now).",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            "Even with those caveats, the benchmark numbers are real and reproducible. On the standard 9-operation keyed table benchmark (Chromium 149, 15 trials per operation), Therapy.jl finishes at 1.06x total frame time (tied with hand-written vanilla JavaScript at 1.06x, ahead of SolidJS at 1.07x, Svelte 5 at 1.09x, Leptos at 1.15x, Vue 3 at 1.16x, and React 19 at 1.43x) while using 3.51 MB of browser memory at 10,000 rows (3.1x less than SolidJS and 6.1x less than React 19). On a server-rendered page with 40 static sections and one interactive counter, Therapy.jl transfers 2.63 KB gzipped in total, compared with 9.44 KB for Astro 5 + Preact and 15.43 KB for Astro 5 + Svelte 5.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            "On top of the core framework, two companion packages extend the same compiler to scientific workflows. Snapshot.jl embeds interactive ",
                            Code(:class => "db-code", "Pluto.jl"),
                            " notebooks directly inside Therapy.jl pages as native components with no iframes and no Julia server, and WasmMakie.jl compiles interactive 2D and 3D Makie plots directly to the browser canvas. Alongside these static and interactive frontend pieces, early work is also underway on the data and publishing layers (",
                            A(:href => "https://github.com/GroupTherapyOrg/Recall.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Recall.jl"),
                            " and ",
                            A(:href => "https://snapshot.show", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "snapshot.show"),
                            ", discussed in Section 4). Every benchmark script is open source, and Section 5 lists the exact workloads where mature JavaScript frameworks still beat Therapy.jl today.",
                        ),
                    ),
                ),

                # 1. Background
                Section(
                    :id => "background",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-4",
                    P(:class => "db-eyebrow", "1. Background"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "How Web Frameworks Got Here, and Why Scientific Computing Was Left Out"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "For the past decade, web development has balanced two competing goals: fast initial page loads and smooth interactivity after the page opens. Early server-rendered websites sent plain HTML immediately, which loaded quickly but required full page reloads for small interactions. Single-page JavaScript applications solved that problem by moving rendering into the browser, yet they introduced a new cost. To render a page with a few buttons, browsers began downloading large JavaScript runtimes, constructing a second virtual copy of the page tree in memory (a Virtual DOM), and comparing old and new trees on every click.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Over the last several years, web development has moved strongly toward cutting that client-side overhead, even though different architectures involve real trade-offs. Two HTML-first ideas have become a major trend for good reason: server-side rendering (SSR) sends readable HTML on the initial request so visitors see content immediately, and partial-interactivity patterns such as Astro's islands architecture (alongside HTML-over-the-wire tools like HTMX) leave static text as plain HTML while shipping interactive code only for the parts of the page that actually change. A third idea has spread across reactive frameworks: fine-grained signals (adopted by SolidJS, Svelte 5, Vue, Angular, and Rust's Leptos) track exactly which text node or HTML attribute depends on a changing value, updating that single spot directly without diffing a virtual tree.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Scientific computing and Julia users have mostly watched this progress from the sidelines. Researchers who already write simulations, data pipelines, and plots in Julia rarely have time to maintain a second TypeScript and React codebase just to share an interactive tool or publish a dashboard. Existing scientific web tools such as Dash, Streamlit, Shiny, and hosted Pluto servers solve the language split by running code on a remote server, but every visitor then consumes live server memory and waits on network round trips. Earlier WebAssembly compilers for garbage-collected languages faced a different barrier: without garbage collection support in the browser, compiled modules had to pack an entire runtime and memory allocator inside linear WebAssembly memory, inflating simple apps into tens of megabytes.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Chrome, Firefox, and Safari now ship WebAssembly Garbage Collection (WasmGC) by default. Instead of shipping a private runtime, compiled WebAssembly code uses the browser's own garbage collector and works directly with browser strings and page elements. Built on our Julia-to-WasmGC compiler (",
                        A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                        "), ",
                        Strong(:class => "text-[var(--text)]", "Therapy.jl"),
                        " puts server-side rendering, islands, and fine-grained signals into one pure-Julia full-stack framework. Alongside this core framework, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " turns reactive ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks into drop-in interactive page components, and ",
                        Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                        " compiles interactive 2D and 3D scientific figures to HTML Canvas2D. As WasmGC coverage across Julia grows, these three packages let you build interactive pages, notebooks, and plots without maintaining a separate JavaScript frontend.",
                    ),
                ),

                # 2. Methods
                Section(
                    :id => "methods",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "2. Methods"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Existing Web Patterns Compiled Ahead of Time to WasmGC"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "This section describes the full stack evaluated in our benchmarks: file-based server rendering and HTTP routing, View Transitions for page navigation, ahead-of-time WasmGC compilation of reactive islands, keyed list updates, the two scientific add-ons (Snapshot.jl and WasmMakie.jl), and the hot-reloading development server, followed by the benchmark protocol and fairness checks. In Therapy.jl, any ordinary Julia function that returns HTML elements is a server-rendered component that ships zero client code, while prefixing a function with ",
                        Code(:class => "db-code", "@island"),
                        " marks that interactive piece for ahead-of-time WasmGC compilation. Rather than inventing a new web programming model, each layer adapts established patterns from existing Julia, JavaScript, and Rust frameworks.",
                    ),

                    # Collapsible example: plain Julia SSR function vs @island
                    RawHtml("""<details class="blog-details">
  <summary>
    <span>Example: plain Julia component (SSR only) vs <code class="db-code">@island</code> (compiled to WasmGC)</span>
    <span class="blog-chev" aria-hidden="true">▸</span>
  </summary>
  <div class="blog-details-body space-y-3">
    <p class="db-body text-sm leading-relaxed" style="margin:0;">A regular Julia function renders once on the server or at build time and sends plain HTML with zero client bytes. Adding <code class="db-code">@island</code> compiles only that interactive widget to a standalone <code class="db-code">.wasm</code> file, and both compose naturally inside the same page route:</p>
    <div class="blog-code-box" style="border:1px solid var(--hairline);background:var(--surface);border-radius:0.4rem;overflow:hidden;">
      <pre style="margin:0;padding:0.85rem 0.95rem;overflow-x:auto;font-size:0.76rem;line-height:1.62;font-family:var(--font-mono);background:transparent;"><code class="db-syn">$(highlight_code("""# Plain Julia function -> rendered on server / build time (0 bytes client code)
function GreetingCard(name::String)
    Div(H2("Hello, ", name), P("Static HTML only."))
end

# @island function -> server-rendered HTML + compiled WasmGC interactivity
@island function LikeButton()
    likes, set_likes = create_signal(0)
    Button(:on_click => () -> set_likes(likes() + 1), "Likes: ", likes)
end

# Any route composes both like ordinary Julia functions
() -> Main(GreetingCard("Julia"), LikeButton())""", "julia"))</code></pre>
    </div>
  </div>
</details>"""),

                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "For interactive components, the declarative tree structure resembles JSX while the signal primitives follow SolidJS, shown side by side below:",
                    ),

                    # Side-by-side SolidJS / React (JSX) vs Therapy.jl (Julia)
                    Div(
                        :class => "grid grid-cols-1 md:grid-cols-2 gap-4",
                        :style => "align-items:stretch;",
                        Div(
                            Symbol("data-blog-chart") => "syntax-cmp",
                            :class => "blog-code-box",
                            :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;overflow:hidden;display:flex;flex-direction:column;",
                            Div(
                                :style => "padding:0.36rem 0.75rem;border-bottom:1px solid var(--hairline);background:var(--surface-2);display:flex;justify-content:space-between;align-items:center;gap:0.5rem;",
                                Div(
                                    :role => "tablist",
                                    :style => "display:flex;align-items:center;gap:0.25rem;",
                                    Button(
                                        :type => "button",
                                        :role => "tab",
                                        Symbol("data-blog-chart-tab") => "solid",
                                        Symbol("data-active") => "true",
                                        Symbol("aria-selected") => "true",
                                        :class => "blog-syn-tab",
                                        "SolidJS (JSX)",
                                    ),
                                    Button(
                                        :type => "button",
                                        :role => "tab",
                                        Symbol("data-blog-chart-tab") => "react",
                                        Symbol("data-active") => "false",
                                        Symbol("aria-selected") => "false",
                                        :class => "blog-syn-tab",
                                        "React (JSX)",
                                    ),
                                ),
                                Span(:class => "font-mono text-[11px] db-muted", "jsx"),
                            ),
                            Div(
                                Symbol("data-blog-chart-panel") => "solid",
                                :style => "display:block;flex:1;",
                                Pre(
                                    :style => "margin:0;padding:0.85rem 0.95rem;overflow-x:auto;font-size:0.75rem;line-height:1.6;font-family:var(--font-mono);background:transparent;",
                                    Code(
                                        :class => "db-syn",
                                        RawHtml(highlight_code(
                                            """function Counter({ init = 0 }) {
  const [n, setN] = createSignal(init);
  const doubled = createMemo(() => n() * 2);

  return (
    <div>
      <button onClick={() => setN(n() - 1)}>
        -
      </button>
      <span>{n()}</span>
      <button onClick={() => setN(n() + 1)}>
        +
      </button>
      <p>Doubled: {doubled()}</p>
    </div>
  );
}""",
                                            "jsx",
                                        )),
                                    ),
                                ),
                            ),
                            Div(
                                Symbol("data-blog-chart-panel") => "react",
                                :style => "display:none;flex:1;",
                                Pre(
                                    :style => "margin:0;padding:0.85rem 0.95rem;overflow-x:auto;font-size:0.75rem;line-height:1.6;font-family:var(--font-mono);background:transparent;",
                                    Code(
                                        :class => "db-syn",
                                        RawHtml(highlight_code(
                                            """function Counter({ init = 0 }) {
  const [n, setN] = useState(init);
  const doubled = n * 2;

  return (
    <div>
      <button onClick={() => setN(n - 1)}>
        -
      </button>
      <span>{n}</span>
      <button onClick={() => setN(n + 1)}>
        +
      </button>
      <p>Doubled: {doubled}</p>
    </div>
  );
}""",
                                            "jsx",
                                        )),
                                    ),
                                ),
                            ),
                        ),
                        Div(
                            :class => "blog-code-box",
                            :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;overflow:hidden;display:flex;flex-direction:column;",
                            Div(
                                :style => "padding:0.48rem 0.9rem;border-bottom:1px solid var(--hairline);background:var(--surface-2);display:flex;justify-content:space-between;align-items:center;gap:0.75rem;",
                                Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "Therapy.jl (Julia)"),
                                Span(:class => "font-mono text-[11px] db-muted", "julia"),
                            ),
                            Pre(
                                :style => "margin:0;padding:0.85rem 0.95rem;overflow-x:auto;font-size:0.75rem;line-height:1.6;font-family:var(--font-mono);flex:1;background:transparent;",
                                Code(
                                    :class => "db-syn",
                                    RawHtml(highlight_code(
                                        """@island function Counter(; init::Int = 0)
    n, set_n = create_signal(init)
    doubled = create_memo(() -> n() * 2)

    return Div(
        Button(
            :on_click => () -> set_n(n() - 1),
            "-",
        ),
        Span(n),
        Button(
            :on_click => () -> set_n(n() + 1),
            "+",
        ),
        P("Doubled: ", doubled),
    )
end""",
                                        "julia",
                                    )),
                                ),
                            ),
                        ),
                    ),

                    Div(
                        :class => "space-y-4 pt-1",
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "File-based routing, full-stack SSR, and server runtime (Next.js, Astro, and Oxygen.jl). "),
                            "Every file under ",
                            Code(:class => "db-code", "src/routes/"),
                            " exports a plain Julia function that returns HTML elements. Static pages stay pure HTML with zero client code. For server deployments, much of the HTTP routing, middleware composition (including CORS, rate limiting, and bearer authentication), and WebSocket route handling was ported directly from ",
                            A(
                                :href => "https://github.com/OxygenFramework/Oxygen.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "Oxygen.jl",
                            ),
                            ", paired with built-in API endpoints.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "View Transitions for multi-page navigation (Astro). "),
                            "Traditional multi-page websites reload the full document and stylesheets on every link click, which often pushes teams toward client-side single-page routers even for content-heavy sites. Modeled directly on Astro's View Transitions, Therapy.jl uses the browser's View Transitions API to fetch the next server-rendered HTML document, cross-fade shared elements such as navigation bars, and hydrate only the islands on the new route. Pages keep plain multi-page URLs and server-rendered HTML without a full client-side router.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Julia-to-WasmGC compilation (dart2wasm and GPUCompiler.jl). "),
                            A(
                                :href => "https://github.com/GroupTherapyOrg/WasmTarget.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "WasmTarget.jl",
                            ),
                            " was directly inspired by Dart's ",
                            A(
                                :href => "https://dart.dev/web/wasm",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "dart2wasm",
                            ),
                            " compiler (built for Flutter Web), which showed that a garbage-collected language can target browser-managed WasmGC structs and ",
                            Code(:class => "db-code", "wasm:js-string"),
                            " builtins without bundling a custom runtime. Inside Julia's four-stage compiler pipeline (parsing, lowering, type inference, and code generation), ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " hooks in after type inference and emits WasmGC bytecode instead of native machine code through LLVM. Where standard library code would otherwise call C libraries or runtime garbage-collection internals, ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " uses method overlays (the same pattern ",
                            Code(:class => "db-code", "CUDA.jl"),
                            " and ",
                            A(
                                :href => "https://github.com/JuliaGPU/GPUCompiler.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "GPUCompiler.jl",
                            ),
                            " use) so Julia's type inference resolves a clean pure-Julia path before code generation.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Compiled reactive islands (SolidJS, JSX, and Leptos). "),
                            "Interactive widgets combine a declarative component tree resembling JSX with fine-grained signal primitives modeled on SolidJS (where reading a signal subscribes only the node that uses it, rather than re-running the whole component function) and ahead-of-time compilation inspired by Leptos. Each interactive widget is written as an ",
                            Code(:class => "db-code", "@island"),
                            " function using ",
                            Code(:class => "db-code", "create_signal"),
                            ", ",
                            Code(:class => "db-code", "create_memo"),
                            ", ",
                            Code(:class => "db-code", "create_selector"),
                            ", and ",
                            Code(:class => "db-code", "create_effect"),
                            ". At build time, Therapy.jl traces the exact dependency graph and compiles only that island to a standalone ",
                            Code(:class => "db-code", ".wasm"),
                            " module optimized with ",
                            Code(:class => "db-code", "wasm-opt"),
                            ".",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Zero-Virtual-DOM keyed lists and fast string transfer. "),
                            "Keyed ",
                            Code(:class => "db-code", "For"),
                            " loops clone a single prebuilt HTML ",
                            Code(:class => "db-code", "<template>"),
                            " per new row, keep existing ",
                            Code(:class => "db-code", "<tr>"),
                            " elements in place during updates and swaps, and compile per-row click handlers into one delegated listener on ",
                            Code(:class => "db-code", "<tbody>"),
                            ". Runtime Julia strings pass directly to browser text nodes through ",
                            Code(:class => "db-code", "wasm:js-string.fromCharCodeArray"),
                            " using a reused UTF-16 scratch buffer.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Pluto notebooks and Makie plots on the same compiler. "),
                            "Snapshot.jl inspects a Pluto notebook's dependency graph, extracts the cells downstream of ",
                            Code(:class => "db-code", "@bind"),
                            " controls, compiles them to WasmGC, and answers Pluto's slider-server protocol locally inside the browser. WasmMakie.jl implements Makie's ",
                            Code(:class => "db-code", "Figure"),
                            ", ",
                            Code(:class => "db-code", "Axis"),
                            ", and ",
                            Code(:class => "db-code", "Axis3"),
                            " layout, ticks, 3D camera projection, and z-buffered shading in pure Julia targeting HTML Canvas2D.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Development experience and hot module replacement (Vite). "),
                            "Fast production bundles do not help if local iteration feels slow. Borrowing directly from Vite's development workflow where possible, ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " keeps a single Julia process running in ",
                            Code(:class => "db-code", "dev"),
                            " mode, swaps updated CSS stylesheets, routes, components, and compiled ",
                            Code(:class => "db-code", "@island"),
                            " modules over WebSockets through atomic server snapshots, and caches compiled ",
                            Code(:class => "db-code", ".wasm"),
                            " binaries by content hash so unchanged islands skip recompilation across edits and restarts. Build failures, SSR exceptions, and browser WebAssembly runtime traps surface both in a browser error overlay and over machine-readable JSON endpoints (",
                            Code(:class => "db-code", "GET /_therapy/status"),
                            " and ",
                            Code(:class => "db-code", "GET /_therapy/wait"),
                            ") with file and line metadata. That shared endpoint lets both human developers and coding agents check build state and errors directly instead of scraping terminal logs. As with the rest of the stack, none of these development-server mechanisms have been widely tested outside small sites yet, and rough edges are expected as larger apps exercise them.",
                        ),
                    ),

                    # Figure 1: Architecture Diagram
                    Div(
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-3",
                        RawHtml(ARCH_SVG),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 1. Full-stack architecture and WasmGC compilation pipeline. "),
                            "From left to right: one Julia codebase defines static pages, reactive @island widgets, Pluto notebooks, and Makie plots. Therapy.jl renders plain HTML on the server or at build time, while WasmTarget.jl compiles only interactive components into compact WasmGC modules that update the browser DOM and Canvas2D directly.",
                        ),
                    ),

                    H3(:class => "db-title text-lg pt-2", "Benchmark Protocol and Fairness Checks"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "All runtime, memory, and page-load numbers in this post were measured on macOS arm64 (Apple Silicon) in Chromium 149.0.7827.55 using Chrome DevTools Protocol traces from ",
                        Code(:class => "db-code", "EventDispatch"),
                        " to final browser ",
                        Code(:class => "db-code", "Paint"),
                        " and ",
                        Code(:class => "db-code", "Commit"),
                        ". Each operation reports the median and interquartile range (IQR) across 15 fresh browser contexts with forced garbage collection before every trial. All compared frameworks (vanillajs, SolidJS 1.9.3, Svelte 5.42.1, Vue 3.5.39, Leptos 0.7.0, React 19.0.0, Astro 5, and Qwik 1.12) were built directly from their official upstream benchmark sources and measured by the same harness.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "To prevent benchmark shortcuts, every Therapy.jl table build must pass two automated test suites. First, ",
                        Code(:class => "db-code", "verify_keyed_compliance.mjs"),
                        " checks all 9 operations in Chromium and verifies strict keyed ",
                        Code(:class => "db-code", "<tr>"),
                        " identity (swapping rows moves the exact physical DOM nodes, partial updates recreate zero rows, and replacing 1,000 rows with new IDs allocates fresh nodes rather than recycling old ones). Row labels are freshly concatenated runtime Julia strings with no static lookup table. Second, a permanent seeded differential fuzzer runs 240 randomized mutations per variant (480 total across batched and per-row builds), including multibyte emoji strings and full shuffles, compared with a reference Julia model. We report both the general per-row build (",
                        Code(:class => "db-code", "--no-batch"),
                        ") and batched builds so readers can verify that performance comes from the architecture rather than benchmark-specific packing.",
                    ),
                ),

                # 3.1 Results: Ergonomics
                Section(
                    :id => "results-ergonomics",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.1 Results · Developer Ergonomics"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "From a Counter to a 10,000-Row Table and Live Notebooks in Plain Julia"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "The same component syntax from Section 2 handles the 10,000-row keyed table in our benchmarks, without manual DOM calls or a JavaScript build step. Direct ",
                        Code(:class => "db-code", "row.id"),
                        " references inside click handlers automatically compile to one delegated event listener on the table body, and ",
                        Code(:class => "db-code", "create_selector"),
                        " updates only the previous and newly selected rows in constant time.",
                    ),
                    code_box(
                        """struct BenchRow
    id::Int64
    label::String
end

@island hydrate = :eager function KeyedTable()
    rows, set_rows = create_signal(BenchRow[])
    selected, set_selected = create_signal(Int64(0))
    is_selected = create_selector(selected)

    return Table(Tbody(
        For(rows; key = r -> r.id) do row
            Tr(
                :class => BindClass(is_selected, row.id, "danger", ""),
                Td(row.id),
                Td(A(:on_click => () -> set_selected(row.id), row.label)),
            )
        end,
    ))
end""",
                        "julia",
                        "benchmarks/krausest_island.jl (simplified)",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "After ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " exports a notebook into a static HTML fragment and neighboring ",
                        Code(:class => "db-code", ".islands/"),
                        " directory at build time, mounting it inside a route takes a thin helper component (",
                        Code(:class => "db-code", "src/components/SnapshotNotebook.jl"),
                        " in this site), without an iframe wrapper, while sharing the page's CSS theme tokens:",
                    ),
                    code_box(
                        """# Inside a Therapy.jl route using this site's SnapshotNotebook helper
SnapshotNotebook(
    joinpath(nb_dir, "basissim_ct_physics.fragment.html");
    assets_base = "/notebooks-static",
)""",
                        "julia",
                        "src/routes/software/index.jl",
                    ),
                ),

                # 3.2 Results: Runtime Speed & Memory
                Section(
                    :id => "results-speed",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.2 Results · Keyed Table Benchmark"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Tied with Vanilla JavaScript on Total Frame Time, 3x to 6x Less Memory"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Across all 9 keyed table operations (creating 1,000 and 10,000 rows, replacing 1,000 rows, updating every 10th row, selecting, swapping, removing, appending, and clearing), the general per-row Therapy.jl build achieved a ",
                        Strong(:class => "text-[var(--text)]", "1.06x"),
                        " geometric mean total frame duration, matching hand-written vanilla JavaScript (1.06x) and finishing ahead of SolidJS 1.9 (1.07x), Svelte 5.42 (1.09x), Leptos 0.7 (1.15x), Vue 3.5 (1.16x), and React 19 (1.43x).",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Separating browser layout and paint time from pure script and WebAssembly CPU execution shows why. Therapy.jl spends ",
                        Strong(:class => "text-[var(--text)]", "1.06x to 1.08x"),
                        " geometric mean CPU time (compared with 1.09x for vanilla JavaScript, 1.91x for SolidJS, 2.55x for Svelte 5, 2.67x for Leptos, 4.05x for Vue 3, and 7.46x for React 19). Because WasmGC structs sit compactly inside Chrome's V8 heap without JavaScript wrapper objects or virtual trees, total browser memory at 10,000 rows stayed at ",
                        Strong(:class => "text-[var(--text)]", "3.51 MB"),
                        " (dropping back to 2.08 MB on clear), which is 3.1x smaller than SolidJS (10.89 MB) and 6.1x smaller than React 19 (21.54 MB).",
                    ),

                    # Figure 2: Interactive Toggleable Bar Chart
                    Div(
                        Symbol("data-blog-chart") => "1",
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-4",
                        Div(
                            :class => "flex flex-wrap items-center justify-between gap-2 pb-3 border-b border-[var(--hairline)]",
                            Span(:class => "text-xs font-mono font-semibold text-[var(--text)]", "Figure 2 · Keyed Table Performance"),
                            Div(
                                :role => "tablist",
                                :class => "flex flex-wrap items-center gap-1",
                                Button(
                                    :type => "button",
                                    :role => "tab",
                                    Symbol("data-blog-chart-tab") => "frame",
                                    Symbol("data-active") => "true",
                                    Symbol("aria-selected") => "true",
                                    :class => "db-viz-tab",
                                    "Total Frame Time",
                                ),
                                Button(
                                    :type => "button",
                                    :role => "tab",
                                    Symbol("data-blog-chart-tab") => "cpu",
                                    Symbol("data-active") => "false",
                                    Symbol("aria-selected") => "false",
                                    :class => "db-viz-tab",
                                    "Pure CPU Time",
                                ),
                                Button(
                                    :type => "button",
                                    :role => "tab",
                                    Symbol("data-blog-chart-tab") => "heap",
                                    Symbol("data-active") => "false",
                                    Symbol("aria-selected") => "false",
                                    :class => "db-viz-tab",
                                    "10k-Row Memory",
                                ),
                            ),
                        ),
                        render_metric_bars(
                            "frame",
                            "Geometric mean total frame duration relative to fastest per operation (click to paint, lower is faster, n = 15).",
                            frame_items,
                            1.50;
                            visible = true,
                        ),
                        render_metric_bars(
                            "cpu",
                            "Geometric mean pure JavaScript or WasmGC CPU duration excluding browser paint (lower is faster, n = 15).",
                            cpu_items,
                            7.60;
                            visible = false,
                        ),
                        render_metric_bars(
                            "heap",
                            "Total Chrome V8 heap memory at 10,000 rows in MB (lower is smaller). *Leptos excludes Rust linear Wasm memory.",
                            heap_items,
                            22.0;
                            visible = false,
                        ),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 2. Keyed 9-operation table benchmark in Chromium 149 (15 trials per operation). "),
                            "Therapy.jl (cobalt) shows the general per-row -Os build with no batch packing. Vanilla JavaScript is shown in dark ink and major peer frameworks in grey. Toggle tabs above to compare total frame time, pure CPU time, and 10,000-row browser memory.",
                        ),
                    ),

                    # Table 1: Full Reproducible Keyed Table Results
                    Div(
                        :class => "space-y-2.5",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 1. Keyed Table Benchmark Summary (Chromium 149, Apple Silicon, n = 15). "),
                            "Therapy.jl builds are highlighted in cobalt. Across all rows, the lowest (best) value in each metric column is in bold. Values for 1,000-row and 10,000-row creation are median ± IQR in milliseconds. Memory reports Chrome V8 JSHeapUsedSize at 10,000 rows, which includes WasmGC objects for Therapy.jl (*Leptos 8.83 MB excludes its separate Rust linear heap).",
                        ),
                        Div(
                            :style => "overflow-x:auto;border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;",
                            Table(
                                :style => "width:100%;border-collapse:collapse;font-size:0.78rem;",
                                Thead(
                                    Tr(
                                        :style => "border-bottom:1px solid var(--hairline-strong);text-align:left;",
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Framework"),
                                        Th(:style => "padding:0.65rem 0.6rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Frame Geo"),
                                        Th(:style => "padding:0.65rem 0.6rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "CPU Geo"),
                                        Th(:style => "padding:0.65rem 0.6rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Create 1k (ms)"),
                                        Th(:style => "padding:0.65rem 0.6rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Create 10k (ms)"),
                                        Th(:style => "padding:0.65rem 0.6rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "10k Memory"),
                                        Th(:style => "padding:0.65rem 0.75rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Bundle (gz)"),
                                    ),
                                ),
                                Tbody(
                                    [
                                        begin
                                            row_bg = r.is_therapy ? "background:color-mix(in srgb, var(--accent) 4%, transparent);" : ""
                                            c1k_val = parse(Float64, split(r.create1k)[1])
                                            c10k_val = parse(Float64, split(r.create10k)[1])
                                            xfer_val = parse(Float64, split(r.transfer)[1])
                                            Tr(
                                                :style => "border-top:1px solid var(--hairline);" * row_bg,
                                                Td(
                                                    :style => "padding:0.55rem 0.75rem;white-space:nowrap;",
                                                    Div(
                                                        :style => r.is_therapy ? "font-weight:600;color:var(--accent);" : "font-weight:500;color:var(--text);",
                                                        r.name,
                                                    ),
                                                    Div(:class => "text-[11px] db-muted", r.sub),
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.6rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.frame_geo == 1.06 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    "$(r.frame_geo)x",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.6rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.cpu_geo == 1.06 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    "$(r.cpu_geo)x",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.6rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (c1k_val == 20.5 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.create1k,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.6rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (c10k_val == 221.4 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.create10k,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.6rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.heap10k == 3.35 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.heap_str,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.75rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (xfer_val == 2.96 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.transfer,
                                                ),
                                            )
                                        end
                                        for r in KEYED_ROWS
                                    ]...,
                                ),
                            ),
                        ),
                    ),
                ),

                # 3.3 Results: Page Load Size & Startup + Stress Tests
                Section(
                    :id => "results-loading",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.3 Results · Page Load Size & Stress Tests"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "2.63 KB Total Page Load and Stress-Test Limits"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "To measure initial page delivery for a realistic content-plus-widget page, every framework served the exact same document: 40 static ",
                        Code(:class => "db-code", "<article>"),
                        " sections (~136 DOM nodes) plus one interactive Counter island, measured across 15 cold, empty-cache loads (",
                        Code(:class => "db-code", "Cache-Control: no-store"),
                        "). Therapy.jl transferred ",
                        Strong(:class => "text-[var(--text)]", "2.63 KB"),
                        " gzipped in total (0.79 KB HTML plus 1.83 KB combined for the loader and the 0.53 KB Counter ",
                        Code(:class => "db-code", ".wasm"),
                        "), which is 3.6x smaller than Astro 5 + Preact (9.44 KB), 3.8x smaller than Astro 5 + SolidJS (10.09 KB), 5.9x smaller than Astro 5 + Svelte 5 (15.43 KB), and 9.1x smaller than Qwik 1.12 including its prefetched runtime (23.87 KB).",
                    ),

                    # Figure 3: Stacked Transfer Breakdown
                    Div(
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-4",
                        Div(
                            :class => "flex flex-wrap items-center justify-between gap-2 pb-2 border-b border-[var(--hairline)]",
                            Span(:class => "text-xs font-mono font-semibold text-[var(--text)]", "Figure 3 · Total Cold-Load Transfer (Gzipped KB)"),
                            Div(
                                :class => "flex items-center gap-4 text-[11px] font-mono db-muted",
                                Span(
                                    Span(:style => "display:inline-block;width:0.6rem;height:0.6rem;background:var(--text);margin-right:0.35rem;vertical-align:middle;"),
                                    "HTML",
                                ),
                                Span(
                                    Span(:style => "display:inline-block;width:0.6rem;height:0.6rem;background:var(--accent);margin-right:0.35rem;vertical-align:middle;"),
                                    "Therapy JS + Wasm",
                                ),
                                Span(
                                    Span(:style => "display:inline-block;width:0.6rem;height:0.6rem;background:var(--text-3);margin-right:0.35rem;vertical-align:middle;"),
                                    "Peer JS Runtime",
                                ),
                            ),
                        ),
                        Div(
                            :class => "space-y-3",
                            [
                                begin
                                    html_pct = round(100.0 * r.html / 24.5; digits = 1)
                                    js_pct = round(100.0 * r.jswasm / 24.5; digits = 1)
                                    Div(
                                        :style => "display:grid;grid-template-columns:minmax(9.5rem, 12.5rem) minmax(0,1fr) 7.5rem;align-items:center;gap:0.75rem;",
                                        Div(
                                            :class => r.is_therapy ? "text-xs font-semibold text-[var(--text)]" : "text-xs db-body",
                                            r.name,
                                        ),
                                        Div(
                                            :style => "height:0.72rem;background:var(--surface-2);border-radius:2px;overflow:hidden;border:1px solid var(--hairline);display:flex;",
                                            Div(:style => "height:100%;width:$(html_pct)%;background:var(--text);"),
                                            Div(:style => "height:100%;width:$(js_pct)%;background:$(r.is_therapy ? "var(--accent)" : "var(--text-3)");"),
                                        ),
                                        Div(
                                            :class => r.is_therapy ? "text-right text-xs font-mono font-semibold text-[var(--text)] tabular-nums" : "text-right text-xs font-mono db-muted tabular-nums",
                                            "$(r.total) KB ($(r.ratio))",
                                        ),
                                    )
                                end
                                for r in SSR_ROWS
                            ]...,
                        ),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 3. Cold page transfer for 40 static HTML sections plus one interactive Counter island (n = 15 empty-cache loads). "),
                            "First Paint (64 to 72 ms) and Interactive times (58.2 to 64.9 ms) are tightly clustered across all five setups, while Therapy.jl ships 3.6x to 9.1x fewer total bytes over the wire. *Qwik 1.12 prefetches its 18.74 KB gzipped core runtime in the background so the first click stays responsive.",
                        ),
                    ),

                    # Table 2: Adversarial Stress Tests
                    Div(
                        :class => "space-y-2.5 pt-2",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 2. Adversarial Stress Tests (Chromium 149, n = 15). "),
                            "Workloads specifically chosen to probe WebAssembly string boundaries, binary numeric arrays, full-list DOM shuffles, and dynamic reactive graphs.",
                        ),
                        Div(
                            :style => "overflow-x:auto;border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;",
                            Table(
                                :style => "width:100%;border-collapse:collapse;font-size:0.79rem;",
                                Thead(
                                    Tr(
                                        :style => "border-bottom:1px solid var(--hairline-strong);text-align:left;",
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Stress Workload"),
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Compared Method"),
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Therapy.jl"),
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Outcome"),
                                    ),
                                ),
                                Tbody(
                                    [
                                        Tr(
                                            :style => "border-top:1px solid var(--hairline);vertical-align:top;",
                                            Td(:style => "padding:0.6rem 0.75rem;font-weight:600;color:var(--text);", s.test),
                                            Td(:style => "padding:0.6rem 0.75rem;font-family:var(--font-mono);font-size:0.74rem;color:var(--text-2);", s.peer),
                                            Td(:style => "padding:0.6rem 0.75rem;font-family:var(--font-mono);font-size:0.74rem;font-weight:600;color:var(--accent);", s.therapy),
                                            Td(:style => "padding:0.6rem 0.75rem;color:var(--text-2);line-height:1.5;", s.note),
                                        )
                                        for s in STRESS_ROWS
                                    ]...,
                                ),
                            ),
                        ),
                    ),
                ),

                # 3.4 Results: The Two Add-Ons Running Live Inside This Post
                Section(
                    :id => "results-addons",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-6",
                    P(:class => "db-eyebrow", "3.4 Results · Scientific Add-Ons Running Live"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Interactive 3D Makie Plots and Live Pluto Notebooks as Native Components"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "A fast table benchmark is useful, though the main reason to build this in Julia is what runs on top of the same WasmGC compiler. Both visuals below are running live inside this blog post from compiled Julia with zero backend server.",
                    ),

                    # Figure 4: Live WasmMakie 3D Plot
                    Div(
                        :class => "space-y-2.5",
                        Div(
                            :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1rem 1.15rem;",
                            VesselTree3D(),
                        ),
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 4. Live 3D WasmMakie.jl island embedded directly in this post. "),
                            "Drag to rotate, scroll to zoom, or change the branching sliders. Vessel geometry, 3D camera projection, lighting, and Canvas2D drawing all run in pure Julia compiled to WasmGC with no Three.js and no server.",
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-2",
                        "Second, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " turns reactive ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks into drop-in ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " components. Notice that the notebook below is not an iframe: it inherits this website's fonts and dark mode, keeps its own scoped table of contents alongside the outer page rail, and recomputes its CT physics plots locally in WebAssembly whenever you move a slider.",
                    ),

                    # Figure 5: Live Snapshot.jl Embedded Pluto Notebook
                    Div(
                        :class => "space-y-2.5",
                        Div(
                            :class => "db-notebook-shell",
                            Div(
                                :class => "db-notebook-bar",
                                Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "basissim_ct_physics.jl"),
                                Span(:class => "font-mono text-[11px] db-muted", "Live Pluto Notebook · Snapshot.jl (No Server)"),
                            ),
                            Div(
                                :class => "px-4 sm:px-7 py-6",
                                SnapshotNotebook(
                                    joinpath(nb_dir, "basissim_ct_physics.fragment.html");
                                    assets_base = assets_base,
                                ),
                            ),
                        ),
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 5. Live Pluto.jl notebook mounted as a native Therapy.jl component via Snapshot.jl. "),
                            "Moving any slider runs the notebook's downstream Julia cells in WasmGC directly in your browser. See two independent notebooks composed on one page on the ",
                            A(:href => site_href("/software/"), :class => "db-link", "Software showcase"),
                            ".",
                        ),
                    ),
                ),

                # 4. Discussion
                Section(
                    :id => "discussion",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-4",
                    P(:class => "db-eyebrow", "4. Discussion"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Why It Is Fast, What the Results Mean, and Where This Fits"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "What we compared with. "),
                        "To test Therapy.jl fairly, we measured it next to the main families of modern web tooling under the same browser harness. On table updates, we compared with hand-written vanilla JavaScript (the practical speed floor with no framework layer), Virtual DOM frameworks (React 19 and Vue 3.5, which build and compare an in-memory copy of the page tree on each change), fine-grained reactive JavaScript frameworks (SolidJS 1.9 and Svelte 5.42, which skip the Virtual DOM and track individual state dependencies), and traditional linear-memory WebAssembly (Rust's Leptos 0.7, which manages its own separate WebAssembly heap). On initial page delivery, we compared with Astro 5 (paired with Preact, SolidJS, and Svelte 5) and Qwik 1.12, which represent the standard HTML-first approaches for content-heavy pages with targeted interactivity.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Why Therapy.jl is fast, small, and low-memory in plain terms. "),
                        "Three simple design choices explain almost all of the numbers in Section 3. First, Therapy.jl does its reactive wiring at build time instead of while the visitor is clicking. Virtual DOM frameworks inspect a shadow copy of the page on every update, and fine-grained JavaScript frameworks still maintain runtime subscriber lists, wrapper objects, and closures for every reactive row. Therapy.jl instead traces which signals affect which exact DOM elements ahead of time and compiles those direct updates into WebAssembly, using one shared click listener on the table body rather than one per row. That is why Therapy.jl spends 1.06x to 1.08x CPU time, compared with 1.91x to 7.46x for the JavaScript and Rust frameworks. Second, WasmGC uses the browser's own garbage collector and browser strings directly (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "). Instead of shipping a bundled runtime or copying data across a separate linear-memory heap, each table row lives as a compact typed struct inside Chrome's V8 heap. That avoids both the extra memory at 10,000 rows (3.51 MB, compared with 10.89 MB for SolidJS and 21.54 MB for React 19) and the multi-kilobyte JavaScript runtime on initial page load (2.63 KB gzipped total, compared with 9.44 to 23.87 KB for Astro and Qwik). Third, notice why total frame times still cluster tightly (1.06x for Therapy.jl and vanilla JavaScript, 1.07x for SolidJS, 1.09x for Svelte 5) even when CPU times differ by 2x to 7x: once any framework updates the DOM, Chrome's own layout and rendering engine does most of the wall-clock work, and no framework can skip that step.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where these gains actually matter. "),
                        "Lower memory, lower CPU overhead, and smaller initial loads matter most in three concrete situations. On data-heavy views, live plots, or lower-powered laptops and phones, using 3x to 6x less browser memory and avoiding heavy framework CPU leaves more headroom for the actual computation and keeps tabs responsive. On content-rich pages with a few interactive pieces (such as research articles, documentation, and dashboards), keeping static text as plain HTML and shipping only a few kilobytes of compiled WasmGC keeps pages light without giving up interactivity. Finally, when the interactive widget itself runs numerical code (such as a physics model, a 3D plot, or a Pluto notebook cell), compiling Julia directly to WasmGC keeps the math fast inside the browser without paying server memory or network round trips on every slider move.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where they do not matter, and what these results do not mean. "),
                        "On an everyday page with a small form or a handful of buttons, no visitor will feel the difference between 1.06x and 1.09x total frame time, or a few milliseconds of script CPU, because network latency and browser layout dominate. On pages with ten or more separate interactive islands, Astro shares one JavaScript runtime across all of them, whereas Therapy.jl currently ships an independent ",
                        Code(:class => "db-code", ".wasm"),
                        " file per island. On full-list shuffles where nearly every existing row moves in one frame, hand-written JavaScript (7.52 ms) and SolidJS (7.87 ms) stay slightly ahead of Therapy.jl (8.07 ms) because crossing the WebAssembly-to-DOM boundary has a small fixed cost. Most importantly, synthetic table and single-counter benchmarks do not measure what matters most for large product teams: accessible UI component libraries, third-party JavaScript integrations, dynamic runtime state graphs, and years of browser edge-case fixes. Mature JavaScript frameworks have that foundation today, and Therapy.jl is nowhere near replacing React, Svelte, or SolidJS for general production web teams.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits into scientific computing and Julia. "),
                        "Where this architecture looks most practical is a much narrower space: researchers, teachers, and engineers who already write simulations, data pipelines, and notebooks in Julia and want to share interactive work on the web. Historically, sharing an interactive scientific tool meant either maintaining a separate JavaScript frontend or running a live backend server (such as Dash, Streamlit, Shiny, or hosted Pluto) that consumes server memory per visitor. Static WasmGC compilation offers a third option for the subset of Julia code that compiles cleanly: interactive figures, embedded Pluto notebooks, and small web apps hosted as plain static files on GitHub Pages.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits alongside other WasmGC ecosystems. "),
                        "Therapy.jl is part of a broader wave of web tooling built on WasmGC across garbage-collected languages. Dart's ",
                        A(
                            :href => "https://dart.dev/web/wasm",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "dart2wasm",
                        ),
                        " compiler pioneered production WasmGC output for Flutter Web and also backs experimental Wasm builds in ",
                        A(
                            :href => "https://jaspr.site/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Jaspr",
                        ),
                        " (a full-stack SSR and static-site HTML framework for Dart). Kotlin/Wasm backs Compose Multiplatform on canvas alongside direct-DOM SSR frameworks such as ",
                        A(
                            :href => "https://kilua.dev/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Kilua",
                        ),
                        ", and MoonBit targets WasmGC and JS String Builtins alongside JavaScript across multi-target web tools such as Rabbita (which compiles browser UI to JavaScript and server entries to WebAssembly or native) and Chai (which targets both WebAssembly and JavaScript). We did not benchmark Therapy.jl head-to-head compared with Jaspr, Kilua, or MoonBit frameworks in this post, so these results cannot claim Therapy.jl is faster than every other WasmGC stack. The broader pattern across all of these projects is the same: WasmGC and JS String Builtins are making non-JavaScript web frontends practical without multi-megabyte runtimes, letting each language ecosystem bring its own libraries to the browser.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Why Pluto.jl meshes so naturally with this model. "),
                        "One reason ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " fits cleanly on top of ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " is that ",
                        A(
                            :href => "https://github.com/fonsp/Pluto.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Pluto.jl",
                        ),
                        " already uses a static, fine-grained reactive dependency graph. ",
                        Code(:class => "db-code", "PlutoDependencyExplorer.jl"),
                        " and Pluto's ",
                        Code(:class => "db-code", "MoreAnalysis"),
                        " submodule statically determine which cells define and reference each variable and partition co-dependent ",
                        Code(:class => "db-code", "@bind"),
                        " inputs into independent bond groups. That maps almost directly onto Therapy.jl's signals-and-islands architecture: each ",
                        Code(:class => "db-code", "@bind"),
                        " control behaves like a signal, each co-dependent bond group becomes an isolated WasmGC island, and the static cell graph identifies the exact downstream cells to extract and compile. Just as importantly, ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " builds directly on the architecture the ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " and ",
                        A(
                            :href => "https://github.com/JuliaPluto/PlutoSliderServer.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "PlutoSliderServer.jl",
                        ),
                        " maintainers already put in place. Because ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " separated static notebook HTML from stateless ",
                        Code(:class => "db-code", "@bind"),
                        " patch requests over a clean slider-server protocol, ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " can either answer that same protocol locally from WasmGC (leaving Pluto's stock frontend untouched, and passing uncompilable bond groups straight through to a real ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " backend) or emit lean ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " components by default (",
                        Code(:class => "db-code", "export_notebook(...)"),
                        "), with cells rendered to HTML at export time alongside the same WasmGC islands while inheriting the host site's CSS and theme tokens.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Building out the rest of the full stack on mature Julia foundations. "),
                        "A real full-stack web application needs more than fast HTML and browser islands: it also needs HTTP servers, databases, authentication, cloud storage, and deployment. On the server side, Julia is not starting from zero. Over many years, maintainers across ",
                        A(
                            :href => "https://github.com/JuliaWeb/HTTP.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "HTTP.jl",
                        ),
                        " (which ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " itself builds on), ",
                        A(
                            :href => "https://github.com/JuliaDatabases",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "JuliaDatabases",
                        ),
                        " (",
                        Code(:class => "db-code", "DBInterface.jl"),
                        ", ",
                        Code(:class => "db-code", "SQLite.jl"),
                        ", ",
                        Code(:class => "db-code", "LibPQ.jl"),
                        ", ",
                        Code(:class => "db-code", "Postgres.jl"),
                        ", and ",
                        Code(:class => "db-code", "Redis.jl"),
                        "), and ",
                        A(
                            :href => "https://github.com/JuliaServices",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "JuliaServices",
                        ),
                        " (",
                        Code(:class => "db-code", "CloudBase.jl"),
                        ", ",
                        Code(:class => "db-code", "CloudStore.jl"),
                        ", ",
                        Code(:class => "db-code", "OAuth.jl"),
                        ", and ",
                        Code(:class => "db-code", "StructUtils.jl"),
                        ") have built mature, production-tested backend plumbing. What has been missing is an application layer tying those pieces directly to reactive browser UIs. As an early step in that direction, ",
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Recall.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Recall.jl",
                        ),
                        " layers typed ",
                        Code(:class => "db-code", "@table"),
                        " schemas, declarative migrations, and reactive ",
                        Code(:class => "db-code", "@query"),
                        ", ",
                        Code(:class => "db-code", "@mutation"),
                        ", and ",
                        Code(:class => "db-code", "@action"),
                        " functions over ",
                        Code(:class => "db-code", "StructUtils.jl"),
                        " and optional extensions for ",
                        Code(:class => "db-code", "SQLite.jl"),
                        ", ",
                        Code(:class => "db-code", "Postgres.jl"),
                        ", ",
                        Code(:class => "db-code", "OAuth.jl"),
                        ", ",
                        Code(:class => "db-code", "Therapy.jl"),
                        ", and ",
                        Code(:class => "db-code", "WasmTarget.jl"),
                        ", pushing live table updates to browser tabs over WebSockets. We are already dogfooding ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " and ",
                        Code(:class => "db-code", "Recall.jl"),
                        " together to build the web application for ",
                        A(
                            :href => "https://snapshot.show",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "snapshot.show",
                        ),
                        ", an early hosted service for publishing interactive Pluto notebooks, Therapy apps, and Recall databases straight from GitHub (paired with a Cloudflare edge hosting layer). Even so, it is important to keep the maturity gap clear: while ",
                        Code(:class => "db-code", "HTTP.jl"),
                        ", ",
                        Code(:class => "db-code", "JuliaDatabases"),
                        ", and ",
                        Code(:class => "db-code", "JuliaServices"),
                        " have years of real-world mileage, these newest full-stack glue pieces (",
                        Code(:class => "db-code", "Therapy.jl"),
                        ", ",
                        Code(:class => "db-code", "Recall.jl"),
                        ", and ",
                        Code(:class => "db-code", "snapshot.show"),
                        ") are still very young and early-stage.",
                    ),
                    H3(:class => "db-title text-lg pt-2", "Why Build a Framework in Julia in the Age of Coding Agents?"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "A fair question today is why build a new web framework at all when coding agents can generate React and TypeScript apps in minutes. Part of the answer is simply that building Therapy.jl was fun, and Julia did not have a compiled full-stack web framework like this.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "There is also an open question worth testing about single-language stacks and coding agents. In a ",
                        A(
                            :href => "https://discourse.julialang.org/t/is-julia-still-as-relevant-in-the-age-of-ai-agents/139889/22?u=dale_james_black",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Julia Discourse post",
                        ),
                        ", Tim Holy shared his suspicion that AI agents might eventually make Julia more relevant rather than less, partly because debugging a single-language codebase avoids tracing inputs across wrapper layers between a high-level language and C++. Whether a similar advantage holds for full-stack scientific web apps, where the simulation, plots, server routes, and browser widgets all live in Julia, is not something these benchmarks test, and it remains to be seen. Still, being able to inspect a bug from physics code to browser widget in one language is a big part of why this experiment felt worth building.",
                    ),
                ),

                # 5. Limitations & Roadmap (Split cleanly into fixable engineering vs fundamental limits)
                Section(
                    :id => "limitations",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "5. Limitations & Roadmap"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "What Might Be Improved Next, and What This Architecture Probably Cannot Solve Alone"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "It helps to separate current engineering gaps (which may be addressable over time) from structural trade-offs built into ahead-of-time WasmGC compilation.",
                    ),

                    Div(
                        :class => "grid grid-cols-1 md:grid-cols-2 pt-2",
                        :style => "gap:2rem;",
                        Div(
                            :style => "border-top:1px solid var(--hairline);padding-top:1rem;",
                            :class => "space-y-4",
                            P(:class => "db-eyebrow", "Current Engineering Gaps"),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Hot reload on larger apps. "),
                                "Therapy.jl v0.5.0 hot-reloads CSS, routes, components, and cached islands in a single process, but the dev server has mostly been tested on small sites, may still hit edge cases on larger apps, and still requires a restart when package dependencies change in ",
                                Code(:class => "db-code", "Manifest.toml"),
                                ".",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Shared runtime across many islands. "),
                                "Today each ",
                                Code(:class => "db-code", "@island"),
                                " ships its own standalone ",
                                Code(:class => "db-code", ".wasm"),
                                " file. On pages with 10 or more islands, Astro shares one JavaScript runtime. Splitting out shared WasmGC helper modules might narrow or close that gap, though we have not built or measured it yet.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Smaller plotting binaries. "),
                                "Simple UI islands compile to 0.53 to 11 KB gzipped, whereas 3D WasmMakie islands currently sit around 770 to 805 KB gzipped. Further dead-code elimination and module splitting might shrink those binaries, though full plotting code will likely stay much larger than small UI widgets.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Real-world mileage and package support. "),
                                "Therapy.jl is roughly a week old. It still needs larger multi-page apps tested in practice, smoother JavaScript interop, and better UI primitives, and it remains to be seen what breaks once real projects push it.",
                            ),
                        ),
                        Div(
                            :style => "border-top:1px solid var(--hairline);padding-top:1rem;",
                            :class => "space-y-4",
                            P(:class => "db-eyebrow", "Structural Trade-Offs (By Design)"),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Dynamic runtime reactive graphs. "),
                                "Static dependency compilation is what keeps runtime overhead low. Apps that spawn thousands of signals dynamically inside arbitrary runtime loops will likely remain a better fit for SolidJS, Svelte 5, or Vue 3.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Ahead-of-time compile latency. "),
                                "Compiling Julia through type inference and ",
                                Code(:class => "db-code", "wasm-opt"),
                                " will likely always take longer on a cold build than bundling plain JavaScript with Vite or esbuild.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Full-list DOM shuffles and JS string loops. "),
                                "Crossing the WebAssembly-to-DOM boundary has a small fixed cost. When 1,000 existing rows shuffle in one frame, hand-written JavaScript remained slightly faster in our tests (7.52 ms compared with 8.07 ms).",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Unrestricted dynamic Julia. "),
                                "WasmTarget.jl compiles statically typed, trim-verified Julia. Code depending on runtime ",
                                Code(:class => "db-code", "eval"),
                                ", arbitrary dynamic dispatch, or native C shared libraries will likely continue to belong on the server.",
                            ),
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-1",
                        "Even with those limits, the stack may already be worth trying for small static scientific dashboards, interactive docs and papers, personal Julia sites, and Pluto notebooks embedded inside larger pages, provided you are comfortable with early-stage tooling.",
                    ),
                ),

                # 6. Conclusion
                Section(
                    :id => "conclusion",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-4",
                    P(:class => "db-eyebrow", "6. Conclusion"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "An Early Starting Point for Pure-Julia Web Apps"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "WasmGC removes much of the runtime weight that previously kept garbage-collected languages out of lightweight browser apps. By pairing server-rendered HTML with compiled fine-grained islands, Therapy.jl matches hand-written JavaScript on standard keyed table benchmarks while using less browser memory and sending smaller initial page loads than the JavaScript and Rust frameworks tested here. Together with Snapshot.jl for embedded Pluto notebooks and WasmMakie.jl for interactive 2D and 3D plots, this stack offers an early proof of concept for publishing standalone interactive web pages directly from Julia, without maintaining a separate frontend codebase or running a backend server.",
                    ),
                ),

                # 7. Reproduce & Disclosures
                Section(
                    :id => "reproduce",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "Reproduce & Disclosures"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Reproducing the Benchmarks"),
                    P(
                        :class => "db-body text-[15px]",
                        "Every benchmark build, keyed DOM identity check, and differential fuzzer lives in the public ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Therapy.jl repository"),
                        ":",
                    ),
                    code_box(
                        """# 1. Build the keyed benchmark island (and the general per-row --no-batch variant)
julia --project=. benchmarks/krausest_island.jl
julia --project=. benchmarks/krausest_island.jl benchmarks/dist/krausest-perrow --no-batch

# 2. Verify all 9 keyed operations and strict <tr> DOM identity in Chromium
node benchmarks/verify_keyed_compliance.mjs benchmarks/dist/krausest

# 3. Run the permanent differential fuzzer and island test suite
julia --project=. -e 'using Pkg; Pkg.test()'""",
                        "bash",
                        "Reproduce locally",
                    ),
                    Div(
                        :class => "flex flex-wrap items-center gap-3 pt-1",
                        A(
                            :href => "https://grouptherapyorg.github.io/Therapy.jl/benchmarks/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill db-pill-accent",
                            "Full Benchmark Tables ↗",
                        ),
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Therapy.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "Therapy.jl on GitHub ↗",
                        ),
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Snapshot.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "Snapshot.jl ↗",
                        ),
                        A(
                            :href => "https://github.com/GroupTherapyOrg/WasmMakie.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "WasmMakie.jl ↗",
                        ),
                    ),
                    Div(
                        :style => "border-top:1px solid var(--hairline);padding-top:1.25rem;margin-top:0.5rem;",
                        :class => "space-y-4",
                        P(
                            :class => "text-sm db-body leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Versions at time of publication (December 4, 2026). "),
                            "This site builds with ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " v0.5.0 (",
                            Code(:class => "db-code", "e850d0ed"),
                            "), ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.7.1 (",
                            Code(:class => "db-code", "d92f60a0"),
                            "), ",
                            Code(:class => "db-code", "Snapshot.jl"),
                            " v0.3.1 (",
                            Code(:class => "db-code", "e2d85928"),
                            "), ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " v0.3.1 (",
                            Code(:class => "db-code", "f945baed"),
                            "), Julia 1.12.7, and Binaryen (",
                            Code(:class => "db-code", "wasm-opt"),
                            ") 130. The benchmark numbers in Section 3 were recorded on ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " v0.4.0 (",
                            Code(:class => "db-code", "3233323d"),
                            ") with ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.7.0 in Chromium 149.0.7827.55 on macOS arm64 (Apple Silicon), compared with upstream benchmark builds of vanillajs, SolidJS 1.9.3, Svelte 5.42.1, Vue 3.5.39, Leptos 0.7.0, React 19.0.0, Astro 5, and Qwik 1.12.",
                        ),
                        P(
                            :class => "text-sm db-body leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Use of AI tools and demo disclaimer. "),
                            "AI tools were used to assist in preparing this post, its associated software, and the benchmark harness. The author reviewed every part of the text, code, and reported benchmark measurements and takes full responsibility for the content. In addition, AI tools were used to generate much of the illustrative toy notebooks and interactive demo figures shown in this post and across the site (such as the embedded CT physics notebook and 3D branching vessel visualization). Those demos are simplified examples meant for interactive visualization and software illustration, and were not verified with the rigor of a research study or clinical tool.",
                        ),
                    ),
                ),

                RawHtml(CHART_TOGGLE_JS),
            ),
        )
    end
end
