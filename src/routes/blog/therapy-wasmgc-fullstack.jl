# Blog post ("/blog/therapy-wasmgc-fullstack"):
# Peer-reviewed-style technical launch post on Therapy.jl + WasmTarget.jl + Snapshot.jl + WasmMakie.jl.
# Written strictly under Dale Black's writing style guide (plain English first, zero jargon,
# zero em-dashes, zero semicolons in prose, verified reproducible numbers only).

let
    TOC_SECTIONS = Tuple{String, String}[
        ("tldr", "Abstract & The Asterisk"),
        ("background", "Background"),
        ("methods", "Methods"),
        ("results-ergonomics", "Results: Ergonomics"),
        ("results-speed", "Results: Speed & V8 Heap"),
        ("results-loading", "Results: Page Load & Stress"),
        ("results-addons", "Results: Notebooks & 3D"),
        ("discussion", "Discussion"),
        ("limitations", "Limitations & Roadmap"),
        ("conclusion", "Conclusion"),
        ("reproduce", "Reproduce & Disclosures"),
    ]

    # Verified benchmark data from Therapy.jl/docs/src/routes/benchmarks/index.jl
    # Chromium 149.0.7827.55 (V8), macOS arm64 (Apple Silicon), unthrottled, n = 15 trials per op, median +/- IQR.
    # Ordered by Frame Geo (matching upstream benchmarks/index.jl, with vanillajs listed first among the 1.06x ties).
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
        ),
        (
            name = "Therapy.jl",
            sub = "Per-row · -Os (--no-batch)",
            frame_geo = 1.06,
            cpu_geo = 1.08,
            create1k = "21.8 ± 1.3",
            create10k = "228.4 ± 11.4",
            heap10k = 3.51,
            heap_str = "3.51 MB",
            transfer = "11.09 KB",
            is_therapy = true,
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
        ),
        (
            name = "Therapy.jl",
            sub = "Batched · -Os (default)",
            frame_geo = 1.09,
            cpu_geo = 1.06,
            create1k = "20.9 ± 0.4",
            create10k = "230.5 ± 13.6",
            heap10k = 3.88,
            heap_str = "3.88 MB",
            transfer = "11.64 KB",
            is_therapy = true,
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
        ),
        (
            name = "Leptos 0.7",
            sub = "Rust -> linear Wasm",
            frame_geo = 1.15,
            cpu_geo = 2.67,
            create1k = "25.7 ± 0.3",
            create10k = "280.5 ± 12.5",
            heap10k = 8.83,
            heap_str = "8.83 MB† (JS only)",
            transfer = "62.74 KB",
            is_therapy = false,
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
        ),
    ]

    # Chart rows (vanillajs first to match Table 1; one representative Therapy.jl row: general per-row -Os).
    # Leptos is excluded from the V8-heap bar panel because its Rust heap lives in off-heap linear Wasm memory.
    CHART_FWS = [
        (label = "vanillajs (Hand-written)", frame = 1.06, cpu = 1.09, heap = 3.35, heap_txt = "3.35 MB", include_heap = true, kind = :vanilla),
        (label = "Therapy.jl (Per-row -Os)", frame = 1.06, cpu = 1.08, heap = 3.51, heap_txt = "3.51 MB", include_heap = true, kind = :therapy),
        (label = "SolidJS 1.9", frame = 1.07, cpu = 1.91, heap = 10.89, heap_txt = "10.89 MB", include_heap = true, kind = :peer),
        (label = "Svelte 5.42", frame = 1.09, cpu = 2.55, heap = 11.23, heap_txt = "11.23 MB", include_heap = true, kind = :peer),
        (label = "Leptos 0.7 (Rust)", frame = 1.15, cpu = 2.67, heap = 0.0, heap_txt = "N/A", include_heap = false, kind = :peer),
        (label = "Vue 3.5", frame = 1.16, cpu = 4.05, heap = 19.71, heap_txt = "19.71 MB", include_heap = true, kind = :peer),
        (label = "React 19", frame = 1.43, cpu = 7.46, heap = 21.54, heap_txt = "21.54 MB", include_heap = true, kind = :peer),
    ]

    fmt2(x::Real) = begin
        v = round(Int, x * 100)
        "$(div(v, 100)).$(lpad(mod(v, 100), 2, '0'))"
    end

    # 40 static <article> sections (~136 DOM nodes) + 1 interactive Counter island (n = 15 cold localhost loads).
    # For Qwik 1.12, JS + Wasm (22.38 KB gz) splits into 3.64 KB route/handler chunks + 18.74 KB background-prefetched core runtime.
    SSR_ROWS = [
        (name = "Therapy.jl", sub = "External .wasm · eager", html = 0.79, jswasm = 1.83, prefetch = 0.0, total = 2.63, fcp = "68 ms", interactive = "58.8 ± 4.1 ms", click1 = "17.7 ± 1.4 ms", ratio = "1.0x", is_therapy = true),
        (name = "Astro 5 + Preact", sub = "client:load", html = 2.31, jswasm = 7.13, prefetch = 0.0, total = 9.44, fcp = "72 ms", interactive = "63.3 ± 4.8 ms", click1 = "19.2 ± 2.1 ms", ratio = "3.6x", is_therapy = false),
        (name = "Astro 5 + SolidJS", sub = "client:load", html = 2.51, jswasm = 7.58, prefetch = 0.0, total = 10.09, fcp = "68 ms", interactive = "60.7 ± 3.5 ms", click1 = "21.5 ± 2.4 ms", ratio = "3.8x", is_therapy = false),
        (name = "Astro 5 + Svelte 5", sub = "client:load", html = 2.32, jswasm = 13.11, prefetch = 0.0, total = 15.43, fcp = "64 ms", interactive = "58.2 ± 3.8 ms", click1 = "15.6 ± 1.9 ms", ratio = "5.9x", is_therapy = false),
        (name = "Qwik 1.12", sub = "Resumable SSR*", html = 1.50, jswasm = 3.64, prefetch = 18.74, total = 23.87, fcp = "72 ms", interactive = "64.9 ± 4.2 ms", click1 = "28.7 ± 3.1 ms", ratio = "9.1x*", is_therapy = false),
    ]

    STRESS_ROWS = [
        (
            test = "1,000-Row Emoji and Multibyte Text Churn",
            peer = "vanillajs: 0.49 ms CPU (12.30 ms total)",
            therapy = "0.51 ms CPU (12.45 ms total)",
            note = "Reuses a cached UTF-16 scratch buffer across the JavaScript boundary, staying within ~4% of hand-written JavaScript.",
        ),
        (
            test = "Large Embedded Data (32,000 Floats)",
            peer = "JS array literals: 274.7 KB gz (621.3 KB raw), 47.1 ms ready",
            therapy = "240.4 KB gz (256.4 KB raw), 50.4 ms ready",
            note = "Passive binary WasmGC data segments transfer 12.5% less gzipped data than inline JS text literals, though JS started 3.3 ms faster. A separate binary Float64Array fetch in JS would match Wasm's 256 KB raw size and load faster still.",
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
            note = "Therapy.jl compiles reactive dependencies ahead of time, so signals cannot be spawned inside arbitrary runtime loops or stateful list children.",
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

    render_metric_bars(panel_id::String, subtitle::String, items::Vector, max_val::Float64; visible::Bool = true, footnote::String = "") = Div(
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
        isempty(footnote) ? nothing : P(:class => "text-[11px] font-mono db-muted mt-3 leading-relaxed", footnote),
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
  <text x="626" y="76" font-size="9.5" font-weight="600" font-family="var(--font-mono)" fill="var(--text-3)" letter-spacing="0.05em">PLAIN HTML DELIVERY</text>

  <!-- Lane 1 Cards -->
  <rect x="24" y="88" width="228" height="58" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="38" y="111" font-size="12.5" font-weight="600" fill="var(--text)">Pages &amp; API Routes</text>
  <text x="38" y="130" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">src/routes/*.jl (plain Julia)</text>

  <rect x="312" y="88" width="254" height="58" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="326" y="111" font-size="12.5" font-weight="600" fill="var(--text)">Therapy.jl Server &amp; SSR</text>
  <text x="326" y="130" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">Oxygen-style HTTP · optional router</text>

  <rect x="626" y="88" width="230" height="58" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="111" font-size="12.5" font-weight="600" fill="var(--text)">Static or Server HTML</text>
  <text x="640" y="130" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">0.79 KB gz · opt-in transitions</text>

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
  <text x="38" y="337" font-size="12.5" font-weight="600" fill="var(--text)">2D / 3D Canvas2D Plots</text>
  <text x="38" y="353" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">WasmMakie.jl (API subset)</text>

  <!-- Lane 2 Column 2 (compiler focal card) -->
  <rect x="312" y="196" width="254" height="168" rx="5" fill="var(--surface)" stroke="var(--text)" stroke-width="1.4"/>
  <text x="326" y="221" font-size="13" font-weight="700" fill="var(--text)">WasmTarget.jl Compiler</text>
  <text x="326" y="244" font-size="11.5" fill="var(--text-2)">1. Julia type inference &amp; overlays</text>
  <text x="326" y="263" font-size="11.5" fill="var(--text-2)">2. Emits compact WasmGC binary</text>
  <text x="326" y="282" font-size="11.5" fill="var(--text-2)">3. Optimizes with wasm-opt</text>
  <line x1="326" y1="299" x2="552" y2="299" stroke="var(--hairline-strong)" stroke-width="1"/>
  <text x="326" y="321" font-size="10" font-family="var(--font-mono)" fill="var(--text-2)">Counter: 0.53 KB gz (+1.3 KB JS)</text>
  <text x="326" y="341" font-size="10" font-family="var(--font-mono)" fill="var(--text-2)">Keyed 10k table: 11.1 KB gz</text>

  <!-- Lane 2 Column 3 (browser runtime cards) -->
  <rect x="626" y="196" width="230" height="76" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="219" font-size="12.5" font-weight="600" fill="var(--text)">DOM Updates via JS Imports</text>
  <text x="640" y="237" font-size="11" fill="var(--text-2)">Browser GC + wasm:js-string</text>
  <text x="640" y="256" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">Static signals · zero VDOM</text>

  <rect x="626" y="288" width="230" height="76" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="311" font-size="12.5" font-weight="600" fill="var(--text)">Notebooks &amp; Canvas2D</text>
  <text x="640" y="329" font-size="11" fill="var(--text-2)">Native DOM components</text>
  <text x="640" y="348" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">No iframes · pure-Julia cells</text>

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
    b.setAttribute('aria-pressed',on?'true':'false');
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
        heap_items = [(label = r.label, val = r.heap, txt = r.heap_txt, kind = r.kind) for r in CHART_FWS if r.include_heap]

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
                        Span("16 min read"),
                    ),
                    H1(
                        :class => "db-display text-3xl sm:text-[2.6rem] leading-[1.09]",
                        "Julia with WasmGC Now Has the Fastest Full-Stack Web Framework in the World*",
                    ),
                    P(
                        :class => "db-lede text-[1.03rem]",
                        "Compiling pure-Julia web islands, embedded Pluto notebooks, and interactive 2D and 3D Canvas2D plots directly to WebAssembly Garbage Collection, with no JavaScript framework and no Julia server required.",
                    ),
                ),

                # Abstract & The Asterisk
                Section(
                    :id => "tldr",
                    :class => "db-divider pt-8 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "Abstract · TL;DR & The Asterisk"),
                    Div(
                        :class => "space-y-4",
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "* Yes, that headline is intentionally tongue-in-cheek. "),
                            "Do not take \"fastest in the world\" too seriously: Therapy.jl's compiled WebAssembly Garbage Collection (WasmGC) architecture is roughly a week old, has almost no external users, and is nowhere near replacing React, Svelte, or SolidJS for production web teams. We only ran synthetic client benchmarks in Chromium 149 on one Apple Silicon Mac (no server-throughput tests, no Firefox or Safari, no minimal micro-libraries, and no head-to-head runs compared with other WasmGC frameworks). Even inside our own tests, Astro 5 + Svelte 5 won localhost page-load latency, while SolidJS and Svelte 5 shipped smaller 10,000-row table bundles.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Why the result still matters. "),
                            "Even with every caveat above, a brand-new pure-Julia framework compiling to browser-native WasmGC matched hand-written vanilla JavaScript on 9-operation keyed table frame time (1.06x for the general per-row ",
                            Code(:class => "db-code", "--no-batch"),
                            " build, tied within paint variance alongside vanillajs at 1.06x, SolidJS 1.9 at 1.07x, and Svelte 5.42 at 1.09x, and ahead of Leptos 0.7 at 1.15x, Vue 3.5 at 1.16x, and React 19 at 1.43x). Therapy.jl led every tested framework on unweighted pure script CPU (1.06x to 1.08x across all 9 ops, and 1.05x on the 5 heavier ops above 1 ms compared with 1.03x for vanillajs, 1.51x for SolidJS, and 1.74x for Svelte 5). At 10,000 rows, Chrome V8 managed heap (",
                            Code(:class => "db-code", "JSHeapUsedSize"),
                            ", excluding Blink's shared C++ DOM memory and off-heap linear Wasm memory) stayed at 3.51 MB, compared with 10.89 MB for SolidJS and 21.54 MB for React 19. On a 40-section static page with one interactive counter, Therapy.jl delivered the page in 2.63 KB gzipped, compared with 9.44 to 15.43 KB for Astro 5. That result means Julia developers no longer have to accept sluggish web apps or pay for live servers just to share interactive tools on the web.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "What runs on top of the same compiler. "),
                            "Two companion packages build on the same pure-Julia compiler (",
                            A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                            ", which compiles a concretely typed subset of pure Julia). ",
                            Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                            " embeds reactive ",
                            Code(:class => "db-code", "Pluto.jl"),
                            " notebooks inside Therapy.jl pages as native components without iframes, compiling compatible bond groups to WasmGC while falling back to static output or ",
                            Code(:class => "db-code", "PlutoSliderServer.jl"),
                            " for unsupported cells. ",
                            Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                            " is a standalone pure-Julia reimplementation of a subset of Makie's API targeting CPU-rendered HTML Canvas2D (not upstream ",
                            Code(:class => "db-code", "Makie.jl"),
                            " or WebGL). Early backend and publishing work (",
                            A(:href => "https://github.com/GroupTherapyOrg/Recall.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Recall.jl"),
                            " and ",
                            A(:href => "https://snapshot.show", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "snapshot.show"),
                            ") is covered in Section 4, honest limits and trade-offs sit in Sections 4 and 5, and Section 7 points directly to the benchmark source files and recorded tables on GitHub.",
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
                        "Over the last several years, web development has moved strongly toward cutting that client-side overhead, with different patterns fitting different jobs. Server-side rendering (SSR) sends readable HTML on the initial request so visitors view content immediately. HTML-over-the-wire tools such as HTMX avoid any client compiler or build step whenever interactions can round-trip to a server. For client-side interactions that should stay local without server round trips, Astro's islands architecture leaves static text as plain HTML while shipping interactive code only for the parts of the page that change, and fine-grained signals (adopted by SolidJS, Svelte 5, Vue, Angular, and Rust's Leptos) track which exact text node or HTML attribute depends on a changing value without diffing a virtual tree.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Scientific computing and Julia users have mostly watched this progress from the sidelines. Researchers who already write simulations, data pipelines, and plots in Julia rarely have time to maintain a second TypeScript and React codebase just to share an interactive tool or publish a dashboard. Existing scientific web tools such as Dash, Streamlit, Shiny, and hosted Pluto servers solve the language split by running code on a remote server, but every visitor then consumes live server memory and waits on network round trips. Earlier WebAssembly compilers for garbage-collected languages faced a different barrier: without garbage collection support in the browser, compiled modules had to pack an entire runtime and memory allocator inside linear WebAssembly memory, inflating simple apps into tens of megabytes.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Recent versions of Chrome, Firefox, and Safari ship both WebAssembly Garbage Collection (WasmGC) and WebAssembly JavaScript String Builtins (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "), with Therapy.jl requiring both features (Chrome 130+, Firefox 134+, and Safari 26.2+, with streaming ",
                        Code(:class => "db-code", "compileOptions"),
                        " fixed in Safari 26.6+). Instead of shipping a private garbage collector, compiled WebAssembly code allocates typed structs on the browser's own garbage-collected heap, passes strings directly through JS String Builtins, and updates DOM nodes through thin JavaScript host import helpers (",
                        Code(:class => "db-code", "externref"),
                        " handles). Built on our Julia-to-WasmGC compiler (",
                        A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                        "), ",
                        Strong(:class => "text-[var(--text)]", "Therapy.jl"),
                        " puts server-side rendering, islands, and compile-time fine-grained signals into one pure-Julia framework. Alongside this core framework, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " turns compatible ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebook cells into drop-in interactive page components, and ",
                        Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                        " reimplements a subset of Makie's 2D and 3D plotting API in pure Julia targeting HTML Canvas2D. Within the pure-Julia subset that compiles cleanly, these three packages let you build interactive pages, notebooks, and plots without maintaining a separate JavaScript application codebase (beyond a small browser loader and thin event bridges).",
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
                        "This section walks through the Therapy.jl pipeline across its server and browser layers (Figure 1), followed by the benchmark protocol. The architecture covers file-based SSR and HTTP routing, an opt-in View Transitions client router, ahead-of-time WasmGC island compilation, keyed list updates, the two scientific add-ons (Snapshot.jl and WasmMakie.jl), and the hot-reloading dev server. Section 3 evaluates only the two client-delivery layers (keyed table updates and single-island static page loads) and embeds the two live scientific add-ons. Server-side HTTP throughput, middleware, client routing, and hot reload were not benchmarked. In Therapy.jl, any ordinary Julia function returning HTML elements is a server-rendered component that ships zero client code, while prefixing a function with ",
                        Code(:class => "db-code", "@island"),
                        " marks that interactive widget for ahead-of-time WasmGC compilation.",
                    ),

                    # Collapsible example: plain Julia SSR function and @island
                    RawHtml("""<details class="blog-details">
  <summary>
    <span>Example: plain Julia component (SSR only) compared with <code class="db-code">@island</code> (compiled to WasmGC)</span>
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
                                    :role => "group",
                                    Symbol("aria-label") => "JavaScript syntax comparison",
                                    :style => "display:flex;align-items:center;gap:0.25rem;",
                                    Button(
                                        :type => "button",
                                        Symbol("data-blog-chart-tab") => "solid",
                                        Symbol("data-active") => "true",
                                        Symbol("aria-pressed") => "true",
                                        :class => "blog-syn-tab",
                                        "SolidJS (JSX)",
                                    ),
                                    Button(
                                        :type => "button",
                                        Symbol("data-blog-chart-tab") => "react",
                                        Symbol("data-active") => "false",
                                        Symbol("aria-pressed") => "false",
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
                            " exports a plain Julia function that returns HTML elements. Static pages stay pure HTML with zero client code unless islands or client navigation are enabled. For server deployments, much of the HTTP routing, middleware composition (including cross-origin request rules (CORS), rate limiting, and bearer authentication), and WebSocket route handling was ported directly from ",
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
                            Strong(:class => "text-[var(--text)]", "Opt-in client router with View Transitions (Astro ClientRouter). "),
                            "Traditional multi-page websites reload the full document and stylesheets on every link click. Modeled directly on Astro 5's ",
                            Code(:class => "db-code", "<ClientRouter />"),
                            " (formerly ",
                            Code(:class => "db-code", "<ViewTransitions />"),
                            "), Therapy.jl includes an opt-in lightweight client navigation script that intercepts internal link clicks, fetches the next server-rendered HTML document, swaps the page body inside ",
                            Code(:class => "db-code", "document.startViewTransition()"),
                            " while preserving marked persistent elements, and hydrates the islands on the new route. Because this script performs client-side HTML fetching and DOM swapping, it is distinct from zero-JavaScript native CSS cross-document View Transitions (",
                            Code(:class => "db-code", "@view-transition { navigation: auto; }"),
                            ") and is disabled on plain static single-page benchmarks such as the 2.63 KB counter test in Section 3.3.",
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
                            " compiler (pioneered in production with Flutter Web), which showed that a garbage-collected language can target browser-managed WasmGC structs and ",
                            Code(:class => "db-code", "wasm:js-string"),
                            " builtins without bundling a custom garbage collector. Inside Julia's four-stage compiler pipeline (parsing, lowering, type inference, and code generation), ",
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
                            " use) so Julia's type inference resolves a clean pure-Julia path before code generation. Only pure, concretely typed Julia code without C or Fortran library calls (FFI via ",
                            Code(:class => "db-code", "ccall"),
                            "), runtime ",
                            Code(:class => "db-code", "eval"),
                            ", or dynamic dispatch compiles to WasmGC today.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Compiled reactive islands (SolidJS, JSX, and Leptos). "),
                            "Interactive widgets combine a declarative component tree resembling JSX with fine-grained signal primitives modeled on SolidJS and ahead-of-time compilation inspired by Leptos. Each interactive widget is written as an ",
                            Code(:class => "db-code", "@island"),
                            " function using ",
                            Code(:class => "db-code", "create_signal"),
                            ", ",
                            Code(:class => "db-code", "create_memo"),
                            ", ",
                            Code(:class => "db-code", "create_selector"),
                            ", and ",
                            Code(:class => "db-code", "create_effect"),
                            ". At build time, Therapy.jl traces the fixed static dependency graph and compiles that island to a standalone ",
                            Code(:class => "db-code", ".wasm"),
                            " module optimized with ",
                            Code(:class => "db-code", "wasm-opt"),
                            ", paired with a small JavaScript loader (",
                            Code(:class => "db-code", "1.30 KB"),
                            " gzipped for the counter benchmark) that imports DOM operations into WebAssembly.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Zero-Virtual-DOM keyed lists and fast string transfer. "),
                            "Keyed ",
                            Code(:class => "db-code", "For"),
                            " loops clone a single prebuilt HTML ",
                            Code(:class => "db-code", "<template>"),
                            " per new row via JavaScript DOM import helpers, keep existing ",
                            Code(:class => "db-code", "<tr>"),
                            " elements in place during updates and swaps, and compile per-row click handlers into one delegated listener on ",
                            Code(:class => "db-code", "<tbody>"),
                            ". Runtime Julia strings pass to browser text nodes through ",
                            Code(:class => "db-code", "wasm:js-string.fromCharCodeArray"),
                            " using a reused UTF-16 scratch buffer.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Pluto notebooks and Canvas2D plots on the same compiler. "),
                            "Snapshot.jl inspects a Pluto notebook's dependency graph, extracts the cells downstream of ",
                            Code(:class => "db-code", "@bind"),
                            " controls, and compiles compatible pure-Julia bond groups to WasmGC so they answer Pluto's slider-server protocol locally inside the browser. Bond groups that depend on C libraries or dynamically dispatched packages (such as ",
                            Code(:class => "db-code", "Plots.jl"),
                            ", ",
                            Code(:class => "db-code", "CairoMakie.jl"),
                            ", ",
                            Code(:class => "db-code", "DifferentialEquations.jl"),
                            ", or ",
                            Code(:class => "db-code", "DataFrames.jl"),
                            ") either fall back to static pre-rendered output on static hosts or pass through to a live ",
                            Code(:class => "db-code", "PlutoSliderServer.jl"),
                            " backend. For browser-side plotting, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " does not compile upstream ",
                            Code(:class => "db-code", "Makie.jl"),
                            " itself. Instead, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " is a standalone pure-Julia reimplementation of a subset of Makie's ",
                            Code(:class => "db-code", "Figure"),
                            ", ",
                            Code(:class => "db-code", "Axis"),
                            ", and ",
                            Code(:class => "db-code", "Axis3"),
                            " API (layout, ticks, 3D camera projection, and z-buffered shading) targeting CPU-rendered HTML Canvas2D rather than WebGL.",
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
                            Strong(:class => "text-[var(--text)]", "Figure 1. Architecture and WasmGC compilation pipeline. "),
                            "From left to right: one Julia codebase defines static pages, reactive @island widgets, Pluto notebooks, and WasmMakie.jl Canvas2D plots. Therapy.jl renders plain HTML on the server or at build time (with an opt-in View Transitions client router), while WasmTarget.jl compiles pure-Julia interactive pieces into standalone WasmGC modules that update the DOM and Canvas2D through thin JavaScript host imports.",
                        ),
                    ),

                    H3(:class => "db-title text-lg pt-2", "Benchmark Protocol, Divergences from Official krausest, and Fairness Checks"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "All runtime, V8 heap, and page-load numbers in Section 3 were measured on a single machine (macOS arm64, Apple Silicon) in Chromium 149.0.7827.55 (V8) using Chrome DevTools Protocol traces from ",
                        Code(:class => "db-code", "EventDispatch"),
                        " to final browser ",
                        Code(:class => "db-code", "Paint"),
                        " and ",
                        Code(:class => "db-code", "Commit"),
                        ". Firefox (SpiderMonkey) and Safari (JavaScriptCore) were not benchmarked. Each operation reports the median and interquartile range (IQR) across 15 fresh browser contexts with forced garbage collection before every trial. The six keyed-table peers (vanillajs, SolidJS 1.9.3, Svelte 5.42.1, Vue 3.5.39, Leptos 0.7.0, and React 19.0.0) were built from their upstream ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        " sources (note that upstream ",
                        Code(:class => "db-code", "krausest"),
                        " still pins Leptos 0.7.0 even though Leptos 0.8.x is released). The 40-section + Counter SSR apps (Therapy.jl, Astro 5 + Preact/SolidJS/Svelte 5, and Qwik 1.12) and the four stress tests were built specifically for this evaluation and measured under the same local harness.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Four explicit divergences from the official ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        " harness apply to our keyed-table numbers. First, Therapy.jl has not yet been submitted to the official ",
                        Code(:class => "db-code", "krausest"),
                        " repository. Second, all nine operations ran unthrottled on Apple Silicon rather than applying ",
                        Code(:class => "db-code", "krausest"),
                        "'s 4x to 6x CPU throttling on micro-operations. Third, geometric means are unweighted across all nine operations rather than using ",
                        Code(:class => "db-code", "krausest"),
                        "'s operation weights. Fourth, memory reports Chrome V8 ",
                        Code(:class => "db-code", "JSHeapUsedSize"),
                        " (V8 JavaScript and WasmGC heap only, excluding Blink's C++ Oilpan DOM heap and off-heap linear Wasm memory) rather than ",
                        Code(:class => "db-code", "performance.measureUserAgentSpecificMemory()"),
                        ", which official ",
                        Code(:class => "db-code", "krausest"),
                        " uses to count DOM and linear Wasm memory together.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "To prevent benchmark shortcuts, every Therapy.jl table build must pass two automated checks. First, ",
                        Code(:class => "db-code", "verify_keyed_compliance.mjs"),
                        " runs all 9 operations in Chromium (with a minimal stubbed stylesheet) and verifies strict keyed ",
                        Code(:class => "db-code", "<tr>"),
                        " identity (swapping rows moves the exact physical DOM nodes, partial updates recreate zero rows, and replacing 1,000 rows with new IDs allocates fresh nodes rather than recycling old ones). Row labels are freshly concatenated runtime Julia strings with no static lookup table. Second, a permanent seeded differential fuzzer (",
                        Code(:class => "db-code", "test/test_keyed_for_fuzz.jl"),
                        ") runs 240 randomized mutations per variant (480 total across batched and per-row builds) on 6-to-30-row lists inside a Node.js mock DOM, including multibyte emoji strings and full shuffles, compared with a reference Julia model. We report both the general per-row build (",
                        Code(:class => "db-code", "--no-batch"),
                        ") and batched builds so readers can verify that performance does not depend on benchmark-specific batch packing.",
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
                        " references inside click handlers automatically compile to one delegated event listener on the table body, ",
                        Code(:class => "db-code", "BindClass"),
                        " acts as a compile-time reactive class-binding primitive recognized by the island compiler, and ",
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
                        "benchmarks/krausest_island.jl (component view)",
                    ),
                    P(
                        :class => "db-body text-[14.5px] leading-relaxed",
                        "Two implementation details in the full ",
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/krausest_island.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "benchmarks/krausest_island.jl",
                        ),
                        " source deserve noting openly. First, the row mutation helpers (",
                        Code(:class => "db-code", "add_1k"),
                        ", ",
                        Code(:class => "db-code", "update_10th"),
                        ", ",
                        Code(:class => "db-code", "swap_rows"),
                        ", and ",
                        Code(:class => "db-code", "remove_row"),
                        ") currently use explicit pre-allocated ",
                        Code(:class => "db-code", "Vector{BenchRow}(undef, n)"),
                        " and ",
                        Code(:class => "db-code", "while"),
                        " copy loops plus an inline pure-Julia ",
                        Code(:class => "db-code", "xorshift64*"),
                        " random-number generator (rather than higher-level ",
                        Code(:class => "db-code", "vcat"),
                        ", ",
                        Code(:class => "db-code", "filter"),
                        ", or ",
                        Code(:class => "db-code", "rand()"),
                        ") to minimize allocations under ",
                        Code(:class => "db-code", "WasmTarget.jl"),
                        ". Second, Therapy.jl server-renders the static button jumbotron into ",
                        Code(:class => "db-code", "index.html"),
                        ", whereas the client-side ",
                        Code(:class => "db-code", "krausest"),
                        " peers bundle that header markup inside their JavaScript or WebAssembly payloads.",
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

                # 3.2 Results: Runtime Speed & V8 Heap
                Section(
                    :id => "results-speed",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.2 Results · Keyed Table Benchmark"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Matching Vanilla JavaScript on Frame Time (1.06x), 1.06x to 1.08x Script CPU, and 3.51 MB V8 Heap"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Across all 9 keyed table operations (creating 1,000 and 10,000 rows, replacing 1,000 rows, updating every 10th row, selecting, swapping, removing, appending, and clearing), the general per-row Therapy.jl build (",
                        Code(:class => "db-code", "--no-batch"),
                        ") finished at ",
                        Strong(:class => "text-[var(--text)]", "1.06x"),
                        " unweighted geometric mean total frame time (Table 1). Because per-operation IQRs span 0.2 to 13.6 ms across Therapy.jl builds (0.1 to 17.2 ms across all peers) over 15 unthrottled trials, and Therapy.jl's own compiler flags span 1.06x to 1.09x, hand-written vanilla JavaScript (1.06x), Therapy.jl (1.06x to 1.09x), SolidJS 1.9 (1.07x), and Svelte 5.42 (1.09x) sit in the same statistical tier on total frame time, ahead of Leptos 0.7 (1.15x), Vue 3.5 (1.16x), and React 19 (1.43x). Individual operations split across those top frameworks. On total frame time, SolidJS 1.9 beats Therapy Per-row on Create 1k (21.2 compared with 21.8 ms), Select row (5.3 compared with 5.5 ms), and Clear (5.8 compared with 6.1 ms). Svelte 5.42 beats Therapy Per-row on Update 10th (6.7 compared with 6.8 ms), Remove 1 row (6.5 compared with 6.7 ms), and Clear (5.2 compared with 6.1 ms), while Leptos 0.7 leads the entire table on Select row (5.1 ms) and Remove 1 row (6.2 ms). On bundle size for this complex keyed table, ",
                        Code(:class => "db-code", "vanillajs"),
                        " (2.96 KB), SolidJS (4.88 KB, 2.3x smaller), and Svelte 5 (10.62 KB) all ship smaller payloads than Therapy.jl (11.09 to 11.69 KB).",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Separating browser layout and paint time from pure script and WebAssembly CPU execution clarifies where the frameworks differ, with one important measurement caveat. On unweighted 9-operation CPU time, Therapy.jl spends ",
                        Strong(:class => "text-[var(--text)]", "1.06x to 1.08x"),
                        " (compared with 1.09x for vanilla JavaScript, 1.91x for SolidJS, 2.55x for Svelte 5, 2.67x for Leptos, 4.05x for Vue 3, and 7.46x for React 19). Because the geometric mean is unweighted and unthrottled, sub-millisecond micro-operations such as Select row (0.05 ms for Therapy.jl compared with 0.07 ms for vanillajs, 0.17 ms for SolidJS, and 0.43 ms for Svelte 5) heavily amplify small microsecond ratios. Restricting to the five heavier operations above 1 ms, ",
                        Code(:class => "db-code", "vanillajs"),
                        " (1.03x) is slightly faster than Therapy Per-row (1.05x), while SolidJS sits at 1.51x and Svelte 5 at 1.74x (for instance, Create 10k CPU is 15.85 ms for Therapy Per-row and 15.88 ms for vanillajs, compared with 23.10 ms for SolidJS and 26.31 ms for Svelte 5). Notice also that Therapy.jl's default ",
                        Code(:class => "db-code", "Batched · -Os"),
                        " flag (1.09x Frame Geo, 7.5 ms Remove 1 row, 3.88 MB, 11.64 KB) trailed the simpler unbatched ",
                        Code(:class => "db-code", "Per-row · -Os"),
                        " build on frame time, heap, and size, which is why Figure 2 plots the unbatched per-row build.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Memory numbers require equally precise scoping. At 10,000 rows, Chrome's V8 managed heap (",
                        Code(:class => "db-code", "JSHeapUsedSize"),
                        ", which includes JavaScript objects and Therapy.jl's WasmGC structs) stayed at ",
                        Strong(:class => "text-[var(--text)]", "3.51 MB"),
                        " (dropping to 2.08 MB after clear, compared with 1.81 MB for vanillajs and 1.92 MB for SolidJS), compared with 10.89 MB for SolidJS, 11.23 MB for Svelte 5, and 21.54 MB for React 19. This metric measures V8 framework and state heap only, not total browser tab RAM: ",
                        Code(:class => "db-code", "JSHeapUsedSize"),
                        " excludes Blink's C++ DOM and layout memory (roughly 25 to 40 MB for all 80,000+ DOM nodes, shared identically across every framework) and excludes Rust's off-heap linear WebAssembly memory for Leptos. Part of Therapy.jl's V8 heap advantage also reflects a real architectural trade-off: Therapy.jl reconciles immutable ",
                        Code(:class => "db-code", "BenchRow"),
                        " structs from one list signal plus ",
                        Code(:class => "db-code", "create_selector"),
                        ", whereas SolidJS, Svelte 5, and Leptos allocate per-row reactive signals that support stateful child components inside dynamic lists.",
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
                                :role => "group",
                                Symbol("aria-label") => "Keyed table metric view",
                                :class => "flex flex-wrap items-center gap-1",
                                Button(
                                    :type => "button",
                                    Symbol("data-blog-chart-tab") => "frame",
                                    Symbol("data-active") => "true",
                                    Symbol("aria-pressed") => "true",
                                    :class => "db-viz-tab",
                                    "Total Frame Time",
                                ),
                                Button(
                                    :type => "button",
                                    Symbol("data-blog-chart-tab") => "cpu",
                                    Symbol("data-active") => "false",
                                    Symbol("aria-pressed") => "false",
                                    :class => "db-viz-tab",
                                    "Pure CPU Time",
                                ),
                                Button(
                                    :type => "button",
                                    Symbol("data-blog-chart-tab") => "heap",
                                    Symbol("data-active") => "false",
                                    Symbol("aria-pressed") => "false",
                                    :class => "db-viz-tab",
                                    "10k-Row V8 Heap",
                                ),
                            ),
                        ),
                        render_metric_bars(
                            "frame",
                            "Unweighted geometric mean total frame duration relative to fastest per op (click to paint, unthrottled, lower is faster, n = 15).",
                            frame_items,
                            1.50;
                            visible = true,
                        ),
                        render_metric_bars(
                            "cpu",
                            "Unweighted geometric mean pure JS or WasmGC CPU duration excluding browser paint (unthrottled, lower is faster, n = 15).",
                            cpu_items,
                            7.60;
                            visible = false,
                        ),
                        render_metric_bars(
                            "heap",
                            "Chrome V8 managed heap (JSHeapUsedSize: JS + WasmGC objects only, excluding Blink C++ DOM heap) at 10,000 rows in MB.",
                            heap_items,
                            22.0;
                            visible = false,
                            footnote = "Note: Leptos 0.7 is omitted from this V8-heap bar chart because its Rust heap lives in off-heap linear WebAssembly memory, which JSHeapUsedSize does not measure (its V8 JS-wrapper overhead alone was 8.83 MB).",
                        ),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 2. Keyed 9-operation table benchmark in Chromium 149 (Apple Silicon, unthrottled, 15 trials per operation). "),
                            "Vanilla JavaScript (dark ink) is listed first at 1.061x compared with 1.063x for Therapy.jl Per-row -Os (cobalt), using Table 1's 9-row per-operation minimums. Peer frameworks appear in grey. Toggle views above to compare total frame time, pure CPU time, and 10,000-row V8 managed heap.",
                        ),
                    ),

                    # Table 1: Keyed Table Benchmark Summary (matching upstream benchmarks/index.jl order)
                    Div(
                        :class => "space-y-2.5",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 1. Keyed Table Benchmark Summary (Chromium 149, Apple Silicon, unthrottled, n = 15). "),
                            "Rows are ordered by Frame Geo (matching the Therapy.jl benchmark docs, with vanillajs listed first among the 1.06x ties). Recomputed directly from the nine published medians, Batched -O3 is 1.057x, vanillajs is 1.061x, and Per-row -Os is 1.063x. Therapy.jl builds are highlighted in cobalt, and the lowest value in each column is bold. Geometric means are unweighted relative to the fastest framework per individual operation (1.00x), which is why even vanillajs is 1.06x when other frameworks win specific micro-operations. Create 1k and Create 10k are median ± IQR in milliseconds. 10k V8 Heap reports Chrome V8 JSHeapUsedSize (JS + WasmGC objects only, excluding Blink's C++ DOM memory). †Leptos 8.83 MB excludes its off-heap Rust linear WebAssembly memory and is not directly comparable on the same scale.",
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
                                        Th(:style => "padding:0.65rem 0.6rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "10k V8 Heap"),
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

                # 3.3 Results: Single-Island Page Load Size & Stress Tests
                Section(
                    :id => "results-loading",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.3 Results · Single-Island Page Load & Stress Tests"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "2.63 KB Single-Island Transfer, Localhost Latency Trade-Offs, and Stress-Test Limits"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "To test minimal cold-load delivery for a framework-managed reactive island on a content page, each setup served the same 40 static ",
                        Code(:class => "db-code", "<article>"),
                        " sections (~136 DOM nodes) plus one interactive Counter island across 15 cold, empty-cache localhost loads (",
                        Code(:class => "db-code", "Cache-Control: no-store"),
                        ", client-side View Transitions disabled). Note two upfront caveats about this workload. First, a hand-written 5-line inline ",
                        Code(:class => "db-code", "<script>"),
                        " (or zero-framework Astro ",
                        Code(:class => "db-code", "<script>"),
                        ") would beat every framework tested here at roughly 0.9 KB total. Second, a single trivial counter is the best case for per-island ahead-of-time compilation and the worst case for shared-runtime frameworks such as Astro or resumable frameworks such as Qwik. Across multiple complex islands (as early as 2 to 3 non-trivial widgets, or roughly 10 tiny widgets) or cached multi-page navigation, Astro amortizes one shared JavaScript runtime across every island, whereas Therapy.jl currently emits an independent ",
                        Code(:class => "db-code", ".wasm"),
                        " file per island.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "On total cold-load transfer for this single island (Figure 3), Therapy.jl sent ",
                        Strong(:class => "text-[var(--text)]", "2.63 KB"),
                        " gzipped (0.79 KB HTML, 1.30 KB external JS loader, and 0.53 KB Counter ",
                        Code(:class => "db-code", ".wasm"),
                        ", with totals rounded independently from raw bytes). That total is 3.6x smaller than Astro 5 + Preact (9.44 KB), 3.8x smaller than Astro 5 + SolidJS (10.09 KB), and 5.9x smaller than Astro 5 + Svelte 5 (15.43 KB). Astro's HTML column sits at 2.31 to 2.51 KB on the same 40 articles because Astro inlines its ",
                        Code(:class => "db-code", "<astro-island>"),
                        " bootstrap script and serialized attributes inside the HTML document, whereas Therapy.jl loads its 1.30 KB loader externally. Total transfer is therefore the fair byte comparison. Qwik 1.12 behaves differently again: its 1.50 KB HTML document (including inline ",
                        Code(:class => "db-code", "qwikloader"),
                        ") avoids running component hydration on load, while its default production build transfers 3.64 KB of route and handler chunks plus 18.74 KB of background-prefetched core runtime (23.87 KB gzipped total from unrounded byte counts, without blocking initial paint). On unthrottled localhost where both 2.63 KB and 15.43 KB fit inside one initial network round trip (TCP initial congestion window), byte savings did not produce faster wall-clock latency. ",
                        Strong(:class => "text-[var(--text)]", "Astro 5 + Svelte 5 was fastest on all three timing columns"),
                        " in Table 2 (64 ms First Contentful Paint, 58.2 ms interactive ready time, and 15.6 ms first click, compared with 68 ms, 58.8 ms, and 17.7 ms for Therapy.jl).",
                    ),

                    # Figure 3: Stacked Transfer Breakdown (visually distinguishing Qwik background prefetch)
                    Div(
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-4",
                        Div(
                            :class => "flex flex-wrap items-center justify-between gap-2 pb-2 border-b border-[var(--hairline)]",
                            Span(:class => "text-xs font-mono font-semibold text-[var(--text)]", "Figure 3 · Single-Island Cold-Load Wire Transfer (Gzipped KB)"),
                            Div(
                                :class => "flex flex-wrap items-center gap-3 text-[11px] font-mono db-muted",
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
                                    "Peer JS Chunks",
                                ),
                                Span(
                                    Span(:style => "display:inline-block;width:0.6rem;height:0.6rem;background:repeating-linear-gradient(45deg,var(--text-3),var(--text-3) 2px,transparent 2px,transparent 5px);border:1px solid var(--text-3);margin-right:0.35rem;vertical-align:middle;"),
                                    "Background Prefetch (Qwik)",
                                ),
                            ),
                        ),
                        Div(
                            :class => "space-y-3",
                            [
                                begin
                                    html_pct = round(100.0 * r.html / 24.5; digits = 1)
                                    js_pct = round(100.0 * r.jswasm / 24.5; digits = 1)
                                    pre_pct = round(100.0 * r.prefetch / 24.5; digits = 1)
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
                                            r.prefetch > 0.0 ? Div(:style => "height:100%;width:$(pre_pct)%;background:repeating-linear-gradient(45deg,var(--text-3),var(--text-3) 2px,transparent 2px,transparent 5px);opacity:0.6;") : nothing,
                                        ),
                                        Div(
                                            :class => r.is_therapy ? "text-right text-xs font-mono font-semibold text-[var(--text)] tabular-nums" : "text-right text-xs font-mono db-muted tabular-nums",
                                            "$(fmt2(r.total)) KB ($(r.ratio))",
                                        ),
                                    )
                                end
                                for r in SSR_ROWS
                            ]...,
                        ),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 3. Cold-load wire transfer for 40 static HTML sections plus one interactive Counter island (n = 15 empty-cache localhost loads). "),
                            "Astro's HTML segment includes its inlined <astro-island> bootstrap script. *Qwik 1.12 serves 1.50 KB HTML (including inline qwikloader) without hydrating on load, 3.64 KB of route and handler JS chunks (solid grey), and 18.74 KB of non-blocking background-prefetched core runtime (hatched segment), summing to 23.87 KB from raw bytes. Full timing metrics appear in Table 2 below.",
                        ),
                    ),

                    # Table 2: Complete SSR & Single-Island Timing + Transfer Table
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 2. Single-Island Page Load Transfer and Localhost Latency (Chromium 149, n = 15). "),
                            "Totals are rounded independently from raw bytes (so 0.79 + 1.83 rounds to 2.63 KB, and 1.50 + 3.64 + 18.74 rounds to 23.87 KB). Interactive records the main-thread ready marker (hydration completion for Therapy.jl and Astro 5, and initial ready state for resumable Qwik 1.12), which finishes on fast localhost loads before Chromium commits its first compositor paint frame (FCP). Astro 5 + Svelte 5 led all three timing columns (bold), while Therapy.jl led total wire bytes. *Qwik 1.12 JS + Wasm combines 3.64 KB of route and handler chunks with 18.74 KB of non-blocking background prefetch.",
                        ),
                        Div(
                            :style => "overflow-x:auto;border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;",
                            Table(
                                :style => "width:100%;border-collapse:collapse;font-size:0.78rem;",
                                Thead(
                                    Tr(
                                        :style => "border-bottom:1px solid var(--hairline-strong);text-align:left;",
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Framework"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "HTML (gz)"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "JS + Wasm"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Total (gz)"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "FCP"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Interactive"),
                                        Th(:style => "padding:0.65rem 0.75rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "1st Click"),
                                    ),
                                ),
                                Tbody(
                                    [
                                        begin
                                            row_bg = r.is_therapy ? "background:color-mix(in srgb, var(--accent) 4%, transparent);" : ""
                                            jsw_tot = round(r.jswasm + r.prefetch; digits = 2)
                                            jsw_str = r.prefetch > 0.0 ? "$(fmt2(jsw_tot)) KB*" : "$(fmt2(r.jswasm)) KB"
                                            is_astro_svelte = r.name == "Astro 5 + Svelte 5"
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
                                                    :style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.html == 0.79 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    "$(fmt2(r.html)) KB",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.is_therapy ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    jsw_str,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.is_therapy ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.prefetch > 0.0 ? "$(fmt2(r.total)) KB*" : "$(fmt2(r.total)) KB",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (is_astro_svelte ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.fcp,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (is_astro_svelte ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.interactive,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.75rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (is_astro_svelte ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.click1,
                                                ),
                                            )
                                        end
                                        for r in SSR_ROWS
                                    ]...,
                                ),
                            ),
                        ),
                    ),

                    P(
                        :class => "db-body text-[15px] leading-relaxed pt-2",
                        "To probe where WebAssembly string boundaries, embedded binary data, full-list DOM shuffles, and static signal compilation hit limits, we ran four targeted stress workloads (Table 3). Multibyte UTF-8 text churn stayed within ~4% of hand-written JavaScript, while embedded float arrays transferred 12.5% fewer gzipped bytes than inline JS array literals (at 3.3 ms slower startup). Full-list row shuffles favored vanilla JavaScript and SolidJS, and dynamic runtime signal creation remains outside Therapy.jl's ahead-of-time static model.",
                    ),

                    # Table 3: Adversarial Stress Tests
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 3. Targeted Stress Tests (Chromium 149, n = 15, medians). "),
                            "Workloads chosen to probe WebAssembly string boundaries, embedded numeric arrays, full-list DOM shuffles, and dynamic reactive graphs using targeted peer comparisons rather than the full 7-framework grid.",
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
                    H2(:class => "db-title text-2xl sm:text-3xl", "Interactive 3D WasmMakie.jl Plots and Embedded Pluto Notebooks as Native Components"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "A fast table benchmark is useful, though the main reason to build this in Julia is what runs on top of the same WasmGC compiler. Both visuals below run live inside this blog post from pure Julia compiled to WasmGC with zero backend server, using ",
                        Code(:class => "db-code", "WasmMakie.jl"),
                        "'s standalone Canvas2D plotting subset (described in Section 2).",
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
                            Strong(:class => "text-[var(--text)]", "Figure 4. Live 3D WasmMakie.jl island embedded directly in this post (~770 to 805 KB gzipped, ~2.1 MB uncompressed). "),
                            "Drag to rotate, scroll to zoom, or change the branching sliders. Pointer drag, scroll-wheel zoom, and reset gestures are bridged by a ~50-line JavaScript listener in Layout.jl that forwards azimuth, elevation, and zoom values into the island's signals, while all 3D vessel geometry, camera projection, lighting, and Canvas2D drawing run in compiled Julia with no Three.js and no server.",
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-2",
                        "Second, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " turns compatible reactive ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks into drop-in ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " components. The demo notebook below contains two interactive bond groups written specifically in pure Julia and ",
                        Code(:class => "db-code", "WasmMakie.jl"),
                        " so both groups compile cleanly to WasmGC without a server (notebooks that depend on C-backed or dynamically dispatched packages such as ",
                        Code(:class => "db-code", "Plots.jl"),
                        ", ",
                        Code(:class => "db-code", "DataFrames.jl"),
                        ", or ",
                        Code(:class => "db-code", "DifferentialEquations.jl"),
                        " keep static output on static hosts or route those bond groups to a live ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " backend). Notice that the embedded notebook is not an iframe: it inherits this website's fonts and dark mode, keeps its own scoped table of contents alongside the outer page rail, and recomputes its CT physics plots locally in WebAssembly whenever you move a slider.",
                    ),

                    # Figure 5: Live Snapshot.jl Embedded Pluto Notebook
                    Div(
                        :class => "space-y-2.5",
                        Div(
                            :class => "db-notebook-shell",
                            Div(
                                :class => "db-notebook-bar",
                                Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "basissim_ct_physics.jl"),
                                Span(:class => "font-mono text-[11px] db-muted", "Live Pluto Notebook · Snapshot.jl (2 Pure-Julia Bond Groups)"),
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
                            Strong(:class => "text-[var(--text)]", "Figure 5. Live Pluto.jl notebook mounted as a native Therapy.jl component via Snapshot.jl (~3.1 MB gzipped total today). "),
                            "Moving any slider runs the notebook's two pure-Julia bond groups in WasmGC directly in your browser. Because shared Wasm module splitting and external font deduplication are not built yet, this two-plot notebook currently transfers two standalone WasmMakie modules (~785 KB gzipped each) plus an islands.json manifest with inline font data (1.53 MB gzipped, 3.91 MB raw), a 55 KB raw shim.js, and a 121 KB raw HTML fragment. See two independent notebooks composed on one page on the ",
                            A(:href => site_href("/software/"), :class => "db-link", "Software showcase"),
                            ".",
                        ),
                    ),

                    P(
                        :class => "db-body text-[14.5px] leading-relaxed pt-1",
                        Strong(:class => "text-[var(--text)]", "What this blog post itself transfers. "),
                        "Readers inspecting DevTools on this page will notice a sharp contrast between the 2.63 KB single-counter benchmark in Section 3.3 and this showcase article. Because this page eagerly embeds Figure 4 (~770 to 805 KB gzipped) and Figure 5 (~3.1 MB gzipped across two duplicated plotting modules and inline font JSON), alongside site stylesheets, fonts, KaTeX math rendering, and lightweight inline JavaScript for chart toggles, scrollspy, and 3D pointer drag, this post itself transfers roughly 3.9 MB gzipped (~10 MB uncompressed) of scientific plotting assets. Shrinking and deduplicating those plotting payloads is one of the main engineering priorities listed in Section 5.",
                    ),
                ),

                # 4. Discussion
                Section(
                    :id => "discussion",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-4",
                    P(:class => "db-eyebrow", "4. Discussion"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Why Therapy.jl Is Fast, What the Results Mean, and Where It Fits"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "What we compared with, and what we did not. "),
                        "To test Therapy.jl under one browser harness, we compared it with representative frameworks from four client families. On keyed table updates, we measured hand-written vanilla JavaScript, Virtual DOM frameworks (React 19 and Vue 3.5), fine-grained reactive JavaScript frameworks (SolidJS 1.9 and Svelte 5.42), and linear-memory WebAssembly via Rust's Leptos 0.7.0. The Leptos entry is the pinned client-side rendered (CSR) build from the ",
                        Code(:class => "db-code", "js-framework-benchmark"),
                        " repository, rather than newer Leptos 0.8+ releases or Leptos ",
                        Code(:class => "db-code", "#[island]"),
                        " SSR builds. On initial HTML delivery, we compared with custom local SSR builds of Astro 5 (paired with Preact, SolidJS, and Svelte 5) and Qwik 1.12. We did not benchmark server-side full-stack frameworks (such as Next.js, SvelteKit, SolidStart, or Phoenix LiveView), nor did we compare with minimal micro-libraries (such as ",
                        Code(:class => "db-code", "s-js"),
                        ", ",
                        Code(:class => "db-code", "mikado"),
                        ", ",
                        Code(:class => "db-code", "stage0"),
                        ", or Rust's ",
                        Code(:class => "db-code", "dominator"),
                        ") that sit at the top of the official ",
                        Code(:class => "db-code", "krausest"),
                        " table.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Why Therapy.jl is fast and light on V8 heap in plain terms. "),
                        "Three architectural choices explain most of the numbers in Section 3. First, Therapy.jl compiles reactive wiring statically at build time and stores the table inside one immutable WasmGC list structure rather than allocating per-row reactive signal objects, closures, and subscriber arrays at runtime. One delegated click listener on the table body replaces per-row handlers. That static design cuts real script execution time on heavy work (15.85 ms on Create 10k for Per-row -Os, compared with 23.10 ms for SolidJS and 26.31 ms for Svelte 5). Across all nine operations, script CPU sits at 1.08x for Per-row -Os and 1.06x for Batched -Os, compared with 1.09x for vanillajs and 1.91x to 7.46x for peer frameworks. Part of that spread comes from sub-millisecond ops such as Select row (0.05 ms compared with 0.17 ms for SolidJS and 0.43 ms for Svelte 5), though the five operations above 1 ms still place Therapy.jl at 1.05x compared with 1.03x for vanillajs, 1.51x for SolidJS, and 1.74x for Svelte 5. Second, WasmGC shares Chrome's V8 garbage collector and browser strings directly (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "), keeping V8's managed heap at 3.51 MB at 10,000 rows (Table 1) while Blink's separate C++ DOM memory stays roughly equal across frameworks. Therapy.jl also avoids a multi-kilobyte JavaScript hydration runtime on a single-island page: 2.63 KB gzipped total, compared with 9.44 to 15.43 KB for Astro 5, and 1.50 KB HTML plus 3.64 KB route and handler chunks plus 18.74 KB background prefetch for Qwik 1.12 (Table 2). Third, total wall-clock frame times cluster tightly (1.06x to 1.09x across the top four frameworks) because Blink's layout, style, and paint engine dominates once any framework mutates the DOM.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where these gains actually matter. "),
                        "Lower V8 framework heap, lower script CPU overhead, and small single-island downloads matter most in three concrete situations. On data-heavy client views, live plots, or lower-powered laptops and phones, spending 3x to 6x less V8 managed framework heap and less script CPU leaves more headroom for the actual computation and reduces V8 GC pressure. On content-rich pages with one or two small interactive pieces (such as research articles, documentation, and lightweight dashboards), keeping static text as plain HTML and shipping only a few kilobytes of compiled WasmGC keeps initial downloads lean. Finally, when an interactive widget runs pure, concretely typed Julia numerical code (such as a physics calculation, a 3D plot, or a compatible Pluto notebook cell), compiling that logic to WasmGC runs the math locally in the browser without paying server memory or network round trips on every slider move.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where they do not matter, and where other frameworks won. "),
                        "Our own measurements also show clear limits. On the 10k keyed table bundle size, SolidJS (4.88 KB gzipped) and Svelte 5 (10.62 KB gzipped) both shipped smaller bundles than Therapy.jl (11.09 KB gzipped). On localhost SSR timing metrics, Astro 5 paired with Svelte 5 won all three columns (64 ms FCP, 58.2 ms Interactive, and 15.6 ms First Click). On pages with multiple interactive islands (roughly two to three complex islands or around ten small widgets), Astro shares one JavaScript runtime across all of them, whereas Therapy.jl currently emits an independent ",
                        Code(:class => "db-code", ".wasm"),
                        " binary per island. On full-list DOM shuffles where many existing rows change in one frame, hand-written JavaScript (7.52 ms) and SolidJS (7.87 ms) stay ahead of Therapy.jl (8.07 ms) because crossing the WebAssembly-to-DOM import boundary adds a small fixed cost. On an everyday page with a small form or a few buttons, no visitor will feel the difference between 1.06x and 1.09x total frame time because network latency and browser layout dominate. Most importantly, synthetic table and counter benchmarks do not measure accessible UI component libraries, third-party JavaScript integrations, dynamic runtime state graphs, or years of cross-browser edge-case fixes. Mature JavaScript frameworks have that foundation today, and Therapy.jl is nowhere near replacing React, Svelte, or SolidJS for general production web teams.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits into scientific computing and Julia. "),
                        "Where this architecture looks most practical is a narrower space: researchers, teachers, and engineers who already write simulations, data pipelines, and notebooks in Julia and need to share interactive work on the web. Historically, sharing an interactive scientific tool meant either maintaining a separate JavaScript frontend or running a live backend server (such as Dash, Streamlit, Shiny, or hosted Pluto) that consumes server memory per visitor. Static WasmGC compilation offers a third option for the subset of pure Julia code that compiles cleanly: interactive figures, embedded Pluto notebooks, and small web apps hosted as plain static files on GitHub Pages.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits alongside other WasmGC ecosystems. "),
                        "Therapy.jl joins a broader wave of web tooling built on WasmGC across garbage-collected languages. Dart's ",
                        A(
                            :href => "https://dart.dev/web/wasm",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "dart2wasm",
                        ),
                        " compiler pioneered production WasmGC output for Flutter Web and also backs WasmGC deployments of ",
                        A(
                            :href => "https://jaspr.site/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Jaspr",
                        ),
                        " (including Google's own ",
                        Code(:class => "db-code", "dart.dev"),
                        " site, compiled with ",
                        Code(:class => "db-code", "--experimental-wasm"),
                        "). Kotlin/Wasm backs Compose Multiplatform on canvas alongside direct-DOM SSR frameworks such as ",
                        A(
                            :href => "https://kilua.dev/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Kilua",
                        ),
                        ", and MoonBit supports both JavaScript and WasmGC (with JS String Builtins) across web frameworks such as Rabbita (JavaScript browser frontend) and Chai (dual JavaScript and WasmGC). One practical advantage those three ecosystems currently hold over Therapy.jl is browser fallback: Dart (",
                        Code(:class => "db-code", "dart2js"),
                        "), Kotlin/Wasm (Kotlin/JS), and MoonBit can all fall back to compiled JavaScript on older browsers, whereas Therapy.jl currently emits WasmGC only with no JavaScript fallback. We also did not benchmark Therapy.jl head-to-head compared with Jaspr, Kilua, or MoonBit frameworks, so these results make no claim about Therapy.jl relative to other WasmGC stacks.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Why Pluto.jl meshes naturally with this model. "),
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
                        " builds directly on the protocol the ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " and ",
                        A(
                            :href => "https://github.com/JuliaPluto/PlutoSliderServer.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "PlutoSliderServer.jl",
                        ),
                        " maintainers designed. Because ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " separated static notebook HTML from stateless ",
                        Code(:class => "db-code", "@bind"),
                        " patch requests, ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " can either answer that protocol locally from WasmGC (leaving Pluto's stock frontend untouched, and routing uncompilable bond groups straight through to a live ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " backend) or emit lean ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " components by default (",
                        Code(:class => "db-code", "export_notebook(...)"),
                        "), with cells rendered to HTML at export time alongside the same WasmGC islands while inheriting the host site's CSS and theme tokens.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Building out the rest of the full stack on existing Julia foundations. "),
                        "A real full-stack web application needs more than fast HTML and browser islands: it also needs HTTP servers, databases, authentication, cloud storage, and deployment. On the server side, Julia already has mature, battle-tested packages maintained over many years across ",
                        A(
                            :href => "https://github.com/JuliaWeb/HTTP.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "HTTP.jl",
                        ),
                        " (which ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " builds on), ",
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
                        ", and ",
                        Code(:class => "db-code", "Redis.jl"),
                        ", alongside newer pure-Julia efforts such as ",
                        Code(:class => "db-code", "Postgres.jl"),
                        ", introduced in 2026), and ",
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
                        "). What has been missing is an application layer connecting those backend pieces directly to reactive browser UIs. As an early step in that direction, ",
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
                        ", pushing live table updates to browser tabs over WebSockets. We are dogfooding ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " and ",
                        Code(:class => "db-code", "Recall.jl"),
                        " together to build the web application and build pipeline for ",
                        A(
                            :href => "https://snapshot.show",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "snapshot.show",
                        ),
                        " (with static artifact hosting and edge routing served from Cloudflare). Keeping the maturity gap clear matters: while ",
                        Code(:class => "db-code", "HTTP.jl"),
                        ", ",
                        Code(:class => "db-code", "SQLite.jl"),
                        ", ",
                        Code(:class => "db-code", "LibPQ.jl"),
                        ", and ",
                        Code(:class => "db-code", "JuliaServices"),
                        " have years of real-world mileage, newer pure-Julia database drivers (",
                        Code(:class => "db-code", "Postgres.jl"),
                        ") and these newest full-stack glue layers (",
                        Code(:class => "db-code", "Therapy.jl"),
                        ", ",
                        Code(:class => "db-code", "Recall.jl"),
                        ", and ",
                        Code(:class => "db-code", "snapshot.show"),
                        ") are still young and early-stage.",
                    ),
                    H3(:class => "db-title text-lg pt-2", "Why Build a Framework in Julia in the Age of Coding Agents?"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "A fair question today is why build a new web framework at all when coding agents can generate React and TypeScript apps in minutes. Part of the answer is simply that building Therapy.jl was fun, and Julia did not have a compiled web framework like this.",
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
                        ", Tim Holy shared his view that AI agents could eventually make Julia more relevant rather than less, partly because debugging a single-language codebase avoids tracing inputs across wrapper layers between a high-level language and C++. Whether a similar advantage holds for full-stack scientific web apps, where the simulation, plots, server routes, and browser widgets all live in Julia, is not something these benchmarks test, and it remains to be seen. Still, being able to inspect a bug from physics code to browser widget in one language is a big part of why this experiment felt worth building.",
                    ),
                ),

                # 5. Limitations & Roadmap (Split cleanly into fixable engineering vs fundamental limits)
                Section(
                    :id => "limitations",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "5. Limitations & Roadmap"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "What Can Be Improved Next, and What This Architecture Cannot Solve Alone"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "It helps to separate current engineering gaps (which can be narrowed over time) from structural trade-offs built into ahead-of-time WasmGC compilation and Julia server processes.",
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
                                "Therapy.jl v0.5.0 hot-reloads CSS, routes, components, and cached islands in a single process, but the dev server has mostly been tested on small sites, can still hit edge cases on larger apps, and still requires a restart when package dependencies change in ",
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
                                " file. On pages with multiple islands, Astro shares one JavaScript runtime. Splitting out shared WasmGC helper modules can narrow or close that gap, though we have not built or measured it yet.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Smaller plotting and table binaries. "),
                                "Simple counter islands compile to 0.53 KB gzipped, whereas the 10k keyed table sits at 11.09 KB gzipped (larger than SolidJS's 4.88 KB and Svelte's 10.62 KB), 3D WasmMakie islands sit around 770 to 805 KB gzipped, and the two-plot Snapshot.jl notebook in Figure 5 transfers roughly 3.1 MB gzipped due to duplicated WasmMakie modules and inline font JSON. Shared module splitting, external font deduplication, and tighter dead-code elimination can reduce those numbers, though plotting code will remain larger than small UI widgets.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Browser events, progressive enhancement, and UI primitives. "),
                                "Core DOM click and input events compile directly, while richer pointer and wheel gestures (such as the ~50-line ",
                                Code(:class => "db-code", "bindOrbit3D"),
                                " helper for Figure 4) still rely on small JavaScript shims. Native ",
                                Code(:class => "db-code", "<form>"),
                                " fallbacks for browsers without WasmGC and accessible UI primitives (dialogs, menus, focus traps) are still missing or early-stage.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Cross-browser benchmarks, upstream submission, and debugging. "),
                                "All benchmarks in Section 3 ran in Chromium 149 on Apple Silicon. We have not yet benchmarked Firefox (SpiderMonkey) or Safari (JavaScriptCore), submitted an official pull request to ",
                                Code(:class => "db-code", "krausest/js-framework-benchmark"),
                                ", or built polished Julia-to-WasmGC source maps for browser step-debugging.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Real-world mileage. "),
                                "Therapy.jl's compiled WasmGC architecture is roughly a week old. It still needs larger multi-page apps tested in production before its ergonomics and failure modes are well understood.",
                            ),
                        ),
                        Div(
                            :style => "border-top:1px solid var(--hairline);padding-top:1rem;",
                            :class => "space-y-4",
                            P(:class => "db-eyebrow", "Structural Trade-Offs (By Design)"),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Dynamic runtime reactive graphs. "),
                                "Static dependency compilation is what keeps runtime overhead low. Apps that spawn thousands of independent signals dynamically inside arbitrary runtime loops remain a better fit for SolidJS, Svelte 5, or Vue 3.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Ahead-of-time compile latency. "),
                                "Compiling Julia through type inference and ",
                                Code(:class => "db-code", "wasm-opt"),
                                " will always take longer on a cold build than bundling plain JavaScript with Vite or esbuild.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Full-list DOM shuffles and JS string loops. "),
                                "Crossing the WebAssembly-to-DOM import boundary adds a small fixed cost. When many existing rows shuffle in one frame, hand-written JavaScript remained slightly faster in our tests (7.52 ms compared with 8.07 ms).",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Statically inferable pure Julia only. "),
                                "WasmTarget.jl compiles statically inferable, concretely typed pure Julia. Code depending on runtime ",
                                Code(:class => "db-code", "eval"),
                                ", unconstrained dynamic dispatch, large dynamically typed Julia ecosystems (such as ",
                                Code(:class => "db-code", "DataFrames.jl"),
                                " or ",
                                Code(:class => "db-code", "DifferentialEquations.jl"),
                                "), or native C, C++, or Fortran libraries (including upstream ",
                                Code(:class => "db-code", "Makie.jl"),
                                ", ",
                                Code(:class => "db-code", "Plots.jl"),
                                ", ",
                                Code(:class => "db-code", "FFTW.jl"),
                                ", ",
                                Code(:class => "db-code", "CUDA.jl"),
                                ", and BLAS/LAPACK ",
                                Code(:class => "db-code", "LinearAlgebra"),
                                " routines) belongs on the server.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "WasmGC compared with linear-memory WebAssembly. "),
                                "Compared with Rust or C++ linear-memory WebAssembly, WasmGC currently gives up multi-threaded shared memory over GC objects (until the Shared-Everything Threads proposal ships), direct 128-bit vector (",
                                Code(:class => "db-code", "v128"),
                                " SIMD) loads over WasmGC numeric arrays (until Multibyte Array Access ships), zero-copy ",
                                Code(:class => "db-code", "TypedArray"),
                                " views into WasmGC arrays for WebGL/WebGPU or C/Rust Wasm interop, and deterministic destructors free of host JS GC pauses. Requiring ",
                                Code(:class => "db-code", "wasm:js-string"),
                                " with no JavaScript fallback also sets a stricter browser floor (Chrome 130+, Firefox 134+, Safari 26.2+, and Safari 26.6+ for streaming ",
                                Code(:class => "db-code", "compileOptions"),
                                ").",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Julia server-side SSR trade-offs. "),
                                "When used as a live SSR server rather than a static site generator, a persistent Julia worker process typically uses roughly 150 to 300+ MB of baseline RAM, pays container cold-start precompilation latency, and cannot deploy natively to JavaScript edge isolates such as Cloudflare Workers or Deno Deploy. Static HTML plus WasmGC islands is therefore the primary sweet spot today.",
                            ),
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-1",
                        "Even with those limits, the stack is already practical to experiment with for small static scientific dashboards, interactive docs and papers, personal Julia sites, and compatible Pluto notebooks embedded inside larger pages, provided you are comfortable with early-stage tooling.",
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
                        "WasmGC and JS String Builtins remove much of the runtime overhead that previously kept garbage-collected languages out of lightweight browser UIs. By pairing server-rendered HTML with statically compiled islands, Therapy.jl matches hand-written JavaScript on Chromium 149 keyed-table frame times (1.06x), uses substantially less V8 managed framework heap (3.51 MB) than the JavaScript frameworks tested here, and delivers smaller single-island page payloads (2.63 KB gzipped) than the Astro 5 and Qwik 1.12 setups tested here. Those gains come with real architectural trade-offs (static reactive graphs, WasmGC platform limits, no JavaScript fallback, and early-stage maturity), and rival frameworks still win on table bundle size, localhost SSR timing, and multi-island sharing. Together with Snapshot.jl for compatible Pluto notebooks and WasmMakie.jl for interactive Canvas2D plots, this stack is an early working starting point for publishing standalone interactive web pages directly from pure Julia.",
                    ),
                ),

                # 7. Reproduce & Disclosures
                Section(
                    :id => "reproduce",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "7. Reproduce & Disclosures"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Reproducing the Benchmarks"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "The Therapy.jl keyed table benchmark island, strict ",
                        Code(:class => "db-code", "<tr>"),
                        " DOM identity verifier, differential keyed-reconciler fuzzer, and adversarial island tests are public in the ",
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
                    P(
                        :class => "db-body text-[14.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Benchmark files on GitHub. "),
                        "The benchmark source and recorded per-operation tables live in ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/krausest_island.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "benchmarks/krausest_island.jl"),
                        ", ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/verify_keyed_compliance.mjs", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "benchmarks/verify_keyed_compliance.mjs"),
                        ", ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/README.md", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "benchmarks/README.md"),
                        ", and ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/docs/src/routes/benchmarks/index.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "docs/src/routes/benchmarks/index.jl"),
                        " (rendered live on the ",
                        A(:href => "https://grouptherapyorg.github.io/Therapy.jl/benchmarks/", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Therapy.jl benchmarks page"),
                        "). The local Chromium DevTools Protocol timing and SSR comparison scripts are not packaged in the repository yet, and an official pull request to ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        " is still ahead.",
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
                            " v0.7.0 in Chromium 149.0.7827.55 on macOS arm64 (Apple Silicon), compared with upstream ",
                            Code(:class => "db-code", "krausest/js-framework-benchmark"),
                            " builds of vanillajs, SolidJS 1.9.3, Svelte 5.42.1, Vue 3.5.39, Leptos 0.7.0 (CSR), and React 19.0.0, plus custom local SSR builds of Astro 5 and Qwik 1.12. Release v0.5.0 added single-process hot module reload and dev-server tooling on top of the v0.4.0 island compiler. Re-running the full benchmark suite on v0.5.0 with ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.7.1 is planned in a future update.",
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
