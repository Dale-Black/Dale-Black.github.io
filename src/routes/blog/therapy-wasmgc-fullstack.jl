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
            note = "Reuses a small scratch buffer to pass emoji and non-English text into the browser, staying within 4% of hand-written JavaScript.",
        ),
        (
            test = "Large Embedded Data (32,000 Floats)",
            peer = "JS text array: 274.7 KB gz (621.3 KB raw), 47.1 ms ready",
            therapy = "240.4 KB gz (256.4 KB raw), 50.4 ms ready",
            note = "Binary WebAssembly data transfers 12.5% less compressed data than inline JavaScript numbers, though JavaScript started 3.3 ms faster. A separate binary fetch in JavaScript would match the raw size and load faster still.",
        ),
        (
            test = "1,000-Row Random Shuffle and Full Reverse",
            peer = "vanillajs: 7.52 / 7.40 ms, SolidJS: 7.87 / 7.56 ms",
            therapy = "8.07 / 7.83 ms total",
            note = "Hand-written JavaScript and SolidJS stay slightly faster when almost every existing table row moves in a single frame.",
        ),
        (
            test = "Dynamic Runtime Reactive Graphs",
            peer = "SolidJS: 1,000-node dynamic chain in 66.8 ms",
            therapy = "Fixed compile-time graphs only (up to 130 effects tested)",
            note = "Therapy.jl wires up reactive updates at compile time, so it cannot create arbitrary new signals inside loops while the page is running.",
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
                        "Compiling pure-Julia web pages, embedded Pluto notebooks, and interactive 2D and 3D plots directly for the browser, with no JavaScript framework and no live Julia server required.",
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
                            Strong(:class => "text-[var(--text)]", "* Yes, that headline is intentionally hyperbolic. "),
                            "Do not take \"fastest in the world\" too seriously. Therapy.jl's browser compiler is roughly a week old, has almost no outside users yet, and is nowhere near replacing React, Svelte, or SolidJS for production web teams. Our speed tests ran in Chrome on one Apple Silicon laptop using standard browser benchmarks, not full backend servers, Firefox, or Safari. Even inside our own tests, Astro 5 paired with Svelte 5 loaded slightly faster on a local server, and SolidJS and Svelte 5 shipped smaller code bundles for the 10,000-row table.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Why the result still matters. "),
                            "Even with those caveats, a brand-new pure-Julia framework compiling to browser-native WebAssembly matched hand-written JavaScript on interactive table speed (1.06x average response time across nine operations) while sitting ahead of Leptos, Vue 3, and React 19. Looking only at the framework's own script work, Therapy.jl stayed right alongside hand-written JavaScript (1.06x to 1.08x) and used roughly a third of the browser-engine memory of SolidJS and Svelte 5 at 10,000 rows (3.51 MB compared with 10.89 MB and 11.23 MB). On a long static article page with one interactive counter, the entire download was 2.63 KB, several times smaller than Astro 5. For people who already work in Julia, this opens a practical way to publish fast interactive pages without maintaining a separate JavaScript codebase or running live servers.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "What builds on top of the same compiler. "),
                            "Everything here rests on ",
                            A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                            ", a compiler that turns a clean subset of pure Julia into modern browser WebAssembly (WebAssembly Garbage Collection, or WasmGC). Two companion packages build on that same compiler. ",
                            Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                            " embeds interactive ",
                            Code(:class => "db-code", "Pluto.jl"),
                            " notebooks directly into pages without iframes, compiling supported slider cells to run locally in the browser. ",
                            Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                            " reimplements a pure-Julia subset of Makie's plotting API to draw interactive 2D and 3D figures straight onto an HTML canvas. Early full-stack backend work (",
                            A(:href => "https://github.com/GroupTherapyOrg/Recall.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Recall.jl"),
                            " and ",
                            A(:href => "https://snapshot.show", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "snapshot.show"),
                            ") is discussed in Section 4, honest limits sit in Sections 4 and 5, and Section 7 links directly to the benchmark files on GitHub.",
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
                        "For the past decade, web development has balanced two competing goals: loading pages quickly and keeping clicks smooth once the page opens. Early server-rendered websites sent plain HTML immediately, which loaded fast but forced a full page reload on every small interaction. Single-page JavaScript apps solved that by moving rendering into the browser, yet they added heavy overhead. Even a simple page with a few buttons began downloading large JavaScript runtimes, keeping a second virtual copy of the page in memory (a Virtual DOM), and comparing old and new copies after every click.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Over the last few years, web frameworks have worked hard to strip away that overhead, using different strategies for different jobs. Server-side rendering sends ready-to-read HTML on the first request so visitors view content right away. Tools like HTMX avoid client compilers altogether when interactions can simply ask a server for fresh HTML. For interactions that should run locally in the browser without waiting on a server, Astro's islands pattern keeps static text as plain HTML and sends code only for the interactive pieces. Alongside that, fine-grained signals (used by SolidJS, Svelte 5, Vue, Angular, and Rust's Leptos) update only the exact text or attribute that changed instead of comparing whole page trees.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Scientific computing and Julia users have mostly watched this progress from the sidelines. Researchers who already write simulations, data pipelines, and plots in Julia rarely have time to maintain a second TypeScript and React app just to share an interactive figure or dashboard. Tools such as Dash, Streamlit, Shiny, and hosted Pluto servers avoid the language split by running code on a remote machine, but every visitor then uses live server memory and waits on network round trips. Earlier WebAssembly compilers for garbage-collected languages ran into a different wall: browsers did not manage WebAssembly objects natively, so compiled apps had to bundle an entire runtime and memory manager inside the download, turning small widgets into multi-megabyte payloads.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Modern Chrome, Firefox, and Safari now include two browser features that remove that wall: WebAssembly Garbage Collection (WasmGC) and built-in JavaScript string helpers (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "). Instead of shipping a private memory manager, compiled WebAssembly code stores its data directly inside the browser's own garbage collector, passes text natively to the page, and updates HTML elements through small JavaScript helper calls. Built on our Julia-to-WasmGC compiler (",
                        A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                        "), ",
                        Strong(:class => "text-[var(--text)]", "Therapy.jl"),
                        " brings server-rendered HTML, interactive islands, and compile-time signals together in pure Julia. Alongside it, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " embeds compatible ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks directly into pages, and ",
                        Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                        " draws interactive 2D and 3D plots onto an HTML canvas. Within the pure-Julia subset that compiles cleanly, these three packages let you publish interactive pages, notebooks, and figures from one language without building a separate JavaScript app.",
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
                        "This section walks through how Therapy.jl turns Julia code into fast web pages (Figure 1), followed by how we ran the benchmarks. In Therapy.jl, any ordinary Julia function that returns HTML renders on the server and sends zero code to the browser. Marking a widget with ",
                        Code(:class => "db-code", "@island"),
                        " tells the compiler to turn only that interactive piece into WebAssembly. Note that Section 3 benchmarks only the browser pieces (the keyed table, the single-island page load, and the stress tests) and runs the two live scientific demos, while server throughput, routing, and hot reload were not benchmarked.",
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
                            Strong(:class => "text-[var(--text)]", "Pages, routing, and the server (Next.js, Astro, and Oxygen.jl). "),
                            "Every file under ",
                            Code(:class => "db-code", "src/routes/"),
                            " is a plain Julia function that returns HTML. Static pages stay pure HTML with no browser code unless you add an interactive island or turn on smooth page navigation. For live servers, the HTTP routing, middleware (such as cross-origin rules, rate limiting, and authentication), and WebSocket handling were ported from ",
                            A(
                                :href => "https://github.com/OxygenFramework/Oxygen.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "Oxygen.jl",
                            ),
                            ".",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Optional smooth page transitions (Astro ClientRouter). "),
                            "Normal multi-page sites reload the entire document every time you click a link. Modeled on Astro 5's ",
                            Code(:class => "db-code", "<ClientRouter />"),
                            ", Therapy.jl includes an optional small navigation script that fetches the next HTML page in the background, swaps the page body smoothly with the browser's View Transitions API, and activates the new page's islands. Because this script uses JavaScript to fetch pages, it stays turned off on plain static benchmarks such as the 2.63 KB counter test in Section 3.3.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Compiling Julia to the browser (dart2wasm and GPUCompiler.jl). "),
                            A(
                                :href => "https://github.com/GroupTherapyOrg/WasmTarget.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "WasmTarget.jl",
                            ),
                            " was inspired by Dart's ",
                            A(
                                :href => "https://dart.dev/web/wasm",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "dart2wasm",
                            ),
                            " compiler, which showed that a garbage-collected language can run cleanly in modern browsers without bundling its own memory manager. Julia normally compiles code in four steps: parsing, lowering, type inference, and native machine-code generation. ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " steps in right after type inference and writes browser WebAssembly (WasmGC) instead of native machine code. Where Julia's standard library would normally call a C library, ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " substitutes pure-Julia replacements (the same overlay pattern used by ",
                            Code(:class => "db-code", "CUDA.jl"),
                            " and ",
                            A(
                                :href => "https://github.com/JuliaGPU/GPUCompiler.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "GPUCompiler.jl",
                            ),
                            "). Today, only pure, concretely typed Julia code without C or Fortran libraries, runtime ",
                            Code(:class => "db-code", "eval"),
                            ", or dynamic dispatch compiles for the browser.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Compiled interactive islands (SolidJS, JSX, and Leptos). "),
                            "Interactive widgets look much like JSX component trees and use fine-grained signals modeled on SolidJS (",
                            Code(:class => "db-code", "create_signal"),
                            ", ",
                            Code(:class => "db-code", "create_memo"),
                            ", ",
                            Code(:class => "db-code", "create_selector"),
                            ", and ",
                            Code(:class => "db-code", "create_effect"),
                            "). A signal tracks exactly which piece of text or HTML attribute depends on a value. At build time, Therapy.jl traces those dependencies ahead of time and compiles each ",
                            Code(:class => "db-code", "@island"),
                            " into a small standalone ",
                            Code(:class => "db-code", ".wasm"),
                            " file optimized with ",
                            Code(:class => "db-code", "wasm-opt"),
                            ", paired with a tiny JavaScript loader (1.30 KB compressed for the counter test) that connects WebAssembly to the page.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Fast keyed tables without a Virtual DOM. "),
                            "When rendering a list of rows with ",
                            Code(:class => "db-code", "For"),
                            ", Therapy.jl stamps each new row from a single prebuilt HTML ",
                            Code(:class => "db-code", "<template>"),
                            " and keeps existing table rows in place during updates and swaps. Instead of attaching a separate click handler to every row, it attaches one shared listener to the table body. Julia text strings pass straight into browser text nodes through the browser's built-in WebAssembly string helpers using a small reused buffer.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Pluto notebooks and canvas plots on the same compiler. "),
                            "Snapshot.jl inspects a Pluto notebook's cell graph, finds the cells controlled by ",
                            Code(:class => "db-code", "@bind"),
                            " sliders or buttons, and compiles compatible pure-Julia groups to run locally in the browser. Groups that rely on C libraries or unsupported packages (such as ",
                            Code(:class => "db-code", "Plots.jl"),
                            ", ",
                            Code(:class => "db-code", "CairoMakie.jl"),
                            ", ",
                            Code(:class => "db-code", "DifferentialEquations.jl"),
                            ", or ",
                            Code(:class => "db-code", "DataFrames.jl"),
                            ") either display their pre-rendered static output or forward slider changes to a live ",
                            Code(:class => "db-code", "PlutoSliderServer.jl"),
                            " backend. For browser plotting, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " does not compile upstream ",
                            Code(:class => "db-code", "Makie.jl"),
                            ". Instead, it is a standalone pure-Julia reimplementation of a subset of Makie's ",
                            Code(:class => "db-code", "Figure"),
                            ", ",
                            Code(:class => "db-code", "Axis"),
                            ", and ",
                            Code(:class => "db-code", "Axis3"),
                            " API that draws directly onto a standard HTML 2D canvas.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Local development and hot reload (Vite). "),
                            "Fast production output does not help if editing locally feels sluggish. Inspired by Vite, ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " keeps one Julia process running in ",
                            Code(:class => "db-code", "dev"),
                            " mode, pushes updated styles, routes, and compiled islands to open browser tabs over WebSockets, and caches compiled ",
                            Code(:class => "db-code", ".wasm"),
                            " files by content hash so unchanged widgets skip recompilation. Build errors and browser crashes show up both in an on-page overlay and at simple JSON endpoints (",
                            Code(:class => "db-code", "GET /_therapy/status"),
                            " and ",
                            Code(:class => "db-code", "GET /_therapy/wait"),
                            ") that both developers and coding agents can check directly. Like the rest of the stack, this dev server has mostly been tested on small sites so far, and rough edges are expected on larger apps.",
                        ),
                    ),

                    # Figure 1: Architecture Diagram
                    Div(
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-3",
                        RawHtml(ARCH_SVG),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 1. How one Julia codebase becomes static HTML and browser WebAssembly. "),
                            "From left to right: plain pages, interactive @island widgets, Pluto notebooks, and WasmMakie.jl plots all start in Julia. Therapy.jl generates plain HTML for static content, while WasmTarget.jl compiles the interactive pieces into standalone WebAssembly modules that update the page and canvas through small JavaScript helpers.",
                        ),
                    ),

                    H3(:class => "db-title text-lg pt-2", "How We Measured Speed, Memory, and Fairness"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "All speed, memory, and page-load numbers in Section 3 were measured on one Apple Silicon Mac in Chrome (Chromium 149). Firefox and Safari were not tested. Each timing test measures the full wait from the moment a button is clicked until the browser finishes drawing the updated screen, taking the median and spread (interquartile range, or IQR) across 15 fresh browser sessions. The six table competitors (vanillajs, SolidJS 1.9, Svelte 5.42, Vue 3.5, Leptos 0.7, and React 19) were built directly from the standard ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        " suite (which still pins Leptos 0.7 even though 0.8 is out). The 40-article page-load tests (Astro 5 and Qwik 1.12) and the four stress tests were built specifically for this comparison under the same test runner.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Four differences separate our local table numbers from the official ",
                        Code(:class => "db-code", "krausest"),
                        " leaderboard. First, Therapy.jl has not been submitted to the official repository yet. Second, all nine tests ran at full laptop CPU speed rather than artificially slowing small clicks by 4x to 6x. Third, our overall score is a simple unweighted average (geometric mean) across all nine tests rather than ",
                        Code(:class => "db-code", "krausest"),
                        "'s weighted formula. Fourth, memory reports Chrome's JavaScript and WebAssembly engine heap (",
                        Code(:class => "db-code", "JSHeapUsedSize"),
                        "), which counts framework objects and Therapy.jl's WasmGC structs but leaves out Chrome's shared page layout memory and Rust's separate WebAssembly memory. Official ",
                        Code(:class => "db-code", "krausest"),
                        " uses a broader browser memory counter that includes all three together.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "To make sure the fast table numbers are real and not benchmark tricks, every Therapy.jl table build passes two automated checks. First, a Chrome compliance script (",
                        Code(:class => "db-code", "verify_keyed_compliance.mjs"),
                        ") verifies that swapping rows moves the exact existing HTML ",
                        Code(:class => "db-code", "<tr>"),
                        " elements, editing every tenth row recreates zero rows, replacing all 1,000 rows creates fresh elements, and every row label is built from fresh runtime strings. Second, a randomized fuzz test (",
                        Code(:class => "db-code", "test/test_keyed_for_fuzz.jl"),
                        ") runs 480 random table edits (including emoji and full shuffles) and checks every result compared with a reference Julia model. We also report both the simple general per-row build (",
                        Code(:class => "db-code", "--no-batch"),
                        ") and batched builds so you can see that speed does not rely on benchmark-only batching.",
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
                        "Two details in the full ",
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/krausest_island.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "benchmarks/krausest_island.jl",
                        ),
                        " file are worth noting openly. First, the helper functions that create, update, swap, and remove rows use explicit pre-allocated arrays, ",
                        Code(:class => "db-code", "while"),
                        " copy loops, and a small inline random-number generator instead of higher-level helpers like ",
                        Code(:class => "db-code", "vcat"),
                        " or ",
                        Code(:class => "db-code", "filter"),
                        ", which keeps memory allocations low under ",
                        Code(:class => "db-code", "WasmTarget.jl"),
                        ". Second, Therapy.jl puts the static header buttons directly into ",
                        Code(:class => "db-code", "index.html"),
                        " on the server, whereas the client-only ",
                        Code(:class => "db-code", "krausest"),
                        " competitors generate that header inside their JavaScript or WebAssembly bundle.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Embedding a Pluto notebook is just as direct. Once ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " exports a notebook into a static HTML fragment and its compiled ",
                        Code(:class => "db-code", ".islands/"),
                        " folder, mounting it inside a page takes one call to a small helper component (",
                        Code(:class => "db-code", "src/components/SnapshotNotebook.jl"),
                        " in this site), with no iframe wrapper and full support for the site's fonts and theme:",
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
                    H2(:class => "db-title text-2xl sm:text-3xl", "Matching Hand-Written JavaScript on Table Speed (1.06x) and Using a Third of the Engine Memory (3.51 MB)"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "This test asks how quickly each framework can build and edit a large interactive table of 1,000 to 10,000 rows across nine common actions: creating, replacing, updating, selecting, swapping, removing, appending, and clearing rows. Across all nine actions, Therapy.jl's general per-row build (",
                        Code(:class => "db-code", "--no-batch"),
                        ") averaged ",
                        Strong(:class => "text-[var(--text)]", "1.06x"),
                        " relative to the fastest framework on each test (where 1.00x is fastest). That matches hand-written JavaScript (1.06x) and puts Therapy.jl in the same top speed tier as SolidJS (1.07x) and Svelte 5 (1.09x), ahead of Leptos (1.15x), Vue 3 (1.16x), and React 19 (1.43x). Those top frameworks trade small wins on individual actions, with SolidJS, Svelte 5, and Leptos each leading on specific clicks. On download size for this complex table, SolidJS (4.88 KB) and Svelte 5 (10.62 KB) also ship smaller bundles than Therapy.jl (11.09 KB). Full results sit in Table 1.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Once any framework updates a large table, Chrome spends most of the clock time laying out and painting the page, which compresses total frame times together. Looking only at the framework's own JavaScript or WebAssembly script work shows where the designs separate. Across all nine operations, Therapy.jl averaged ",
                        Strong(:class => "text-[var(--text)]", "1.06x to 1.08x"),
                        ", right alongside hand-written JavaScript (1.09x) and well below SolidJS (1.91x), Svelte 5 (2.55x), Leptos (2.67x), Vue 3 (4.05x), and React 19 (7.46x). Because tiny sub-millisecond clicks like highlighting a single row stretch small differences, we also checked only the five heavier operations above 1 ms. Even there, hand-written JavaScript (1.03x) and Therapy.jl (1.05x) stayed close together, ahead of SolidJS (1.51x) and Svelte 5 (1.74x). Interestingly, Therapy.jl's simpler unbatched per-row build slightly outperformed its default batched build on speed, memory, and size, so Figure 2 plots the per-row build.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Memory use shows a similar split, with one important measurement detail. At 10,000 rows, Chrome's JavaScript and WebAssembly engine memory (",
                        Code(:class => "db-code", "JSHeapUsedSize"),
                        ", which counts JavaScript objects and Therapy.jl's WasmGC structs) stayed at ",
                        Strong(:class => "text-[var(--text)]", "3.51 MB"),
                        " for Therapy.jl, roughly a third of SolidJS (10.89 MB) and Svelte 5 (11.23 MB) and a sixth of React 19 (21.54 MB). This counter measures framework state memory rather than total browser tab RAM: it leaves out Chrome's shared page layout memory (roughly 25 to 40 MB for all 80,000+ table elements, equal across every framework) and leaves out Rust's separate WebAssembly memory for Leptos. Part of Therapy.jl's low memory use also reflects a design trade-off: Therapy.jl tracks one list signal over plain row structs instead of creating a separate live signal for every row, which is what lets SolidJS, Svelte 5, and Leptos nest stateful child components inside dynamic lists.",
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
                                    "10k-Row Engine Heap",
                                ),
                            ),
                        ),
                        render_metric_bars(
                            "frame",
                            "Average total response time from click to painted screen across 9 operations (relative to fastest per test, lower is faster, n = 15).",
                            frame_items,
                            1.50;
                            visible = true,
                        ),
                        render_metric_bars(
                            "cpu",
                            "Average script or WebAssembly CPU time excluding browser layout and paint (relative to fastest per test, lower is faster, n = 15).",
                            cpu_items,
                            7.60;
                            visible = false,
                        ),
                        render_metric_bars(
                            "heap",
                            "Chrome engine memory for framework objects and WasmGC structs (JSHeapUsedSize, excluding shared DOM layout memory) at 10,000 rows in MB.",
                            heap_items,
                            22.0;
                            visible = false,
                            footnote = "Note: Leptos 0.7 is left out of this memory chart because Rust stores its data in separate WebAssembly memory that Chrome's V8 heap counter does not measure (its JavaScript wrapper overhead alone was 8.83 MB).",
                        ),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 2. Interactive table benchmark across nine operations in Chrome 149 (Apple Silicon, 15 runs per test). "),
                            "Hand-written JavaScript (dark ink, 1.061x) is listed first alongside Therapy.jl Per-row -Os (cobalt, 1.063x), with peer frameworks in grey. Use the buttons above to switch between total response time, pure script CPU time, and 10,000-row engine memory.",
                        ),
                    ),

                    # Table 1: Keyed Table Benchmark Summary (matching upstream benchmarks/index.jl order)
                    Div(
                        :class => "space-y-2.5",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 1. Keyed Table Benchmark Summary (Chrome 149, Apple Silicon, full CPU speed, 15 runs per operation). "),
                            "Rows are sorted by Frame Geo (unweighted geometric mean relative to the fastest framework on each test, so 1.00x is ideal. Unrounded medians give 1.057x for Batched -O3, 1.061x for vanillajs, and 1.063x for Per-row -Os). Therapy.jl rows are highlighted in cobalt, and the lowest value in each column is bold. Create 1k and Create 10k show median ± IQR in milliseconds. 10k V8 Heap reports Chrome's JSHeapUsedSize (JavaScript and WasmGC objects only, excluding shared DOM memory). †Leptos 8.83 MB omits its separate Rust WebAssembly heap and is not directly comparable on the same scale.",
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
                    H2(:class => "db-title text-2xl sm:text-3xl", "A 2.63 KB Single-Island Download, Local Speed Trade-Offs, and Stress-Test Limits"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "This test asks how little data a framework can send when a long static page needs only one small interactive widget. Each framework served the same 40 static HTML sections plus one interactive counter across 15 fresh, uncached loads on a local server (with client page transitions turned off). Two practical caveats apply to this test. First, a five-line hand-written ",
                        Code(:class => "db-code", "<script>"),
                        " would beat every framework here at under 1 KB. Second, a single tiny counter is the best case for Therapy.jl and the hardest case for frameworks that share one JavaScript runtime across many widgets. On a page with several complex widgets, Astro shares one runtime across all of them, whereas Therapy.jl currently compiles a separate ",
                        Code(:class => "db-code", ".wasm"),
                        " file for each island.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "On total download size for this single widget (Figure 3), Therapy.jl transferred ",
                        Strong(:class => "text-[var(--text)]", "2.63 KB"),
                        " compressed (0.79 KB HTML, 1.30 KB JavaScript loader, and 0.53 KB compiled counter). That is 3.6x smaller than Astro 5 with Preact (9.44 KB), 3.8x smaller than Astro 5 with SolidJS (10.09 KB), and 5.9x smaller than Astro 5 with Svelte 5 (15.43 KB). Qwik 1.12 works differently: it sends a lean 1.50 KB HTML page that skips startup setup, then fetches 3.64 KB of route code and prefetches 18.74 KB of core runtime in the background (23.87 KB total, without blocking initial paint). On a fast local server, however, both 2.63 KB and 15.43 KB arrive in a single network trip, so smaller size did not mean faster opening times. ",
                        Strong(:class => "text-[var(--text)]", "Astro 5 with Svelte 5 was fastest on all three timing columns"),
                        " in Table 2 (first paint, ready time, and first click).",
                    ),

                    # Figure 3: Stacked Transfer Breakdown (visually distinguishing Qwik background prefetch)
                    Div(
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-4",
                        Div(
                            :class => "flex flex-wrap items-center justify-between gap-2 pb-2 border-b border-[var(--hairline)]",
                            Span(:class => "text-xs font-mono font-semibold text-[var(--text)]", "Figure 3 · Single-Island Cold-Load Download Size (Compressed KB)"),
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
                            Strong(:class => "text-[var(--text)]", "Figure 3. Total download size for 40 static HTML sections plus one interactive counter (15 uncached local loads). "),
                            "Astro embeds its island helper directly inside the HTML file, whereas Therapy.jl loads its 1.30 KB helper separately, so total transfer is the fair comparison. *Qwik 1.12 sends 1.50 KB of HTML without startup setup, 3.64 KB of route code (solid grey), and 18.74 KB of background-prefetched runtime (hatched), totaling 23.87 KB. Full timing numbers appear in Table 2.",
                        ),
                    ),

                    # Table 2: Complete SSR & Single-Island Timing + Transfer Table
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 2. Single-Island Download Size and Local Load Speed (Chrome 149, 15 runs). "),
                            "Totals are rounded from raw byte counts. FCP is First Contentful Paint (when text first appears on screen). Interactive marks when the counter finishes wiring up (which finishes before the first paint frame on a fast local server). Astro 5 + Svelte 5 led all three speed columns (bold), while Therapy.jl led total download size. *Qwik 1.12 JS + Wasm combines 3.64 KB of route code with 18.74 KB of background prefetch.",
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
                        "To see where Therapy.jl's WebAssembly design slows down or hits hard boundaries, we also ran four targeted stress tests (Table 3). Updating 1,000 rows of emoji and non-English text stayed within 4% of hand-written JavaScript, and bundling 32,000 floating-point numbers saved 12.5% in compressed size compared with inline JavaScript numbers (with 3.3 ms slower startup). Shuffling an entire 1,000-row list favored JavaScript and SolidJS, and creating new signals dynamically at runtime remains outside Therapy.jl's compile-time model.",
                    ),

                    # Table 3: Adversarial Stress Tests
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 3. Targeted Stress Tests (Chrome 149, 15 runs, medians). "),
                            "Four focused tests checking heavy text updates, large embedded number arrays, full-table shuffles, and dynamic reactive graphs.",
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
                    H2(:class => "db-title text-2xl sm:text-3xl", "Interactive 3D Plots and Live Pluto Notebooks Running Inside This Page"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Fast tables are encouraging, though the real reason to build this stack in Julia is what can run on top of the same compiler. Both interactive figures below are running live in your browser from compiled Julia with no server behind them, using ",
                        Code(:class => "db-code", "WasmMakie.jl"),
                        " to draw onto an HTML canvas.",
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
                            Strong(:class => "text-[var(--text)]", "Figure 4. Live 3D WasmMakie.jl plot embedded directly in this post (~770 to 805 KB compressed). "),
                            "Drag to rotate, scroll to zoom, or move the branching sliders. A small 50-line JavaScript listener forwards mouse drag and scroll gestures into the island's signals, while all 3D vessel geometry, projection, lighting, and canvas drawing run in compiled Julia with no Three.js and no server.",
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-2",
                        "Second, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " turns compatible ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks into native page components. The notebook below uses two slider groups written in pure Julia and ",
                        Code(:class => "db-code", "WasmMakie.jl"),
                        " so both compile directly for the browser (notebooks that rely on C libraries or unsupported packages such as ",
                        Code(:class => "db-code", "Plots.jl"),
                        ", ",
                        Code(:class => "db-code", "DataFrames.jl"),
                        ", or ",
                        Code(:class => "db-code", "DifferentialEquations.jl"),
                        " either show static output or connect to a live ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " backend). Notice that this notebook is not trapped inside an iframe: it shares this site's fonts and dark mode, keeps its own inner table of contents, and recomputes its CT physics plots locally whenever you drag a slider.",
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
                            Strong(:class => "text-[var(--text)]", "Figure 5. Live Pluto.jl notebook embedded as a native component via Snapshot.jl (~3.1 MB compressed today). "),
                            "Moving any slider runs the notebook's Julia physics code locally in your browser. Because shared WebAssembly module splitting and font deduplication are not built yet, this two-plot notebook currently downloads two full copies of the plotting module (~785 KB compressed each) plus inline font data (1.53 MB compressed). You can see two separate notebooks sharing one page on the ",
                            A(:href => site_href("/software/"), :class => "db-link", "Software showcase"),
                            ".",
                        ),
                    ),

                    P(
                        :class => "db-body text-[14.5px] leading-relaxed pt-1",
                        Strong(:class => "text-[var(--text)]", "What this blog post itself downloads. "),
                        "If you inspect this page in browser DevTools, you will see a clear contrast between the tiny 2.63 KB counter test in Section 3.3 and this showcase article. Because this post embeds the live 3D vessel plot (~770 to 805 KB compressed) and the two-plot Pluto notebook (~3.1 MB compressed, including duplicated plotting modules and inline fonts), it downloads roughly 3.9 MB compressed of scientific plotting assets on top of the page's styles, fonts, and math formatting. Deduplicating shared plotting code and fonts is one of the main next steps in Section 5.",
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
                        "To test Therapy.jl under one browser harness, we compared Therapy.jl with frameworks from four common client families. On the keyed table benchmark, we measured hand-written JavaScript, Virtual DOM frameworks (React 19 and Vue 3.5), reactive JavaScript frameworks (SolidJS 1.9 and Svelte 5.42), and linear-memory WebAssembly through Rust's Leptos 0.7.0. The Leptos entry uses the pinned client-rendered build from ",
                        Code(:class => "db-code", "js-framework-benchmark"),
                        ", rather than newer Leptos 0.8+ releases or Leptos ",
                        Code(:class => "db-code", "#[island]"),
                        " server builds. On page-load delivery, we compared Therapy.jl with local server-rendered builds of Astro 5 (paired with Preact, SolidJS, and Svelte 5) and Qwik 1.12. We did not test server-side full-stack frameworks (such as Next.js, SvelteKit, SolidStart, or Phoenix LiveView), and we did not include minimal micro-libraries (such as ",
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
                        Strong(:class => "text-[var(--text)]", "Why Therapy.jl is fast and light on memory. "),
                        "Three design choices explain the speed and memory results in Section 3. First, Therapy.jl wires reactive updates at compile time and keeps table rows in one flat WebAssembly list, instead of creating per-row signal objects and click handlers while the page runs. That static design cuts script time roughly in half on heavy table work compared with SolidJS and Svelte 5, and brings script time across all nine operations to 1.06x to 1.08x of hand-written JavaScript (Table 1). Second, WasmGC shares Chrome's built-in garbage collector and browser strings directly (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "), which keeps JavaScript engine memory at 3.51 MB for 10,000 rows while browser page layout memory stays roughly similar across frameworks. On a single-island page, Therapy.jl also skips a JavaScript hydration runtime, shipping 2.63 KB compressed in total (Table 2). Third, total frame times stay close across the fastest four frameworks (1.06x to 1.09x) because Chrome's layout and painting step takes most of the wall-clock time once any framework updates the page.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where these gains actually matter. "),
                        "Lower engine memory, less script work, and small single-island downloads help most in three situations. On data-heavy pages, interactive plots, or older laptops and phones, spending a third to a sixth as much JavaScript engine memory leaves more headroom for the actual calculation and causes fewer garbage-collection pauses. On reading-heavy pages with one or two small interactive pieces (such as articles, docs, and lightweight dashboards), shipping static HTML plus a few kilobytes of compiled WebAssembly keeps initial downloads small. And when a widget runs pure Julia math (such as a physics model, a 3D plot, or a compatible Pluto notebook), compiling that code to WasmGC runs every slider move locally in the browser instead of paying for a live server and network round trips.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where these gains do not matter, and where other frameworks won. "),
                        "Our measurements also show clear boundaries. SolidJS (4.88 KB) and Svelte 5 (10.62 KB) both shipped smaller bundles than Therapy.jl (11.09 KB) on the 10,000-row table. Astro 5 paired with Svelte 5 won all three localhost page-load timing metrics (Table 2). On pages with many interactive widgets, Astro shares one JavaScript runtime across every island, whereas Therapy.jl currently emits a separate ",
                        Code(:class => "db-code", ".wasm"),
                        " file for each island. When a page shuffles many existing rows at once, hand-written JavaScript (7.52 ms) and SolidJS (7.87 ms) stay slightly ahead of Therapy.jl (8.07 ms) because each WebAssembly-to-DOM call adds a small fixed cost. On an ordinary page with a simple form or a few buttons, no visitor will notice the difference between 1.06x and 1.09x frame time. Most importantly, synthetic benchmarks do not measure accessible UI libraries, third-party JavaScript integrations, or years of cross-browser fixes. Mature JavaScript frameworks have that foundation today, and Therapy.jl is not a replacement for React, Svelte, or SolidJS on general web teams.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits into scientific computing and Julia. "),
                        "This approach is most useful in a focused niche: researchers, teachers, and engineers who already write simulations, data pipelines, and notebooks in Julia and need to share interactive work on the web. In the past, sharing an interactive Julia tool meant either rebuilding the frontend in JavaScript or hosting a live backend server (such as Dash, Streamlit, Shiny, or hosted Pluto) that uses server memory for every visitor. Static WasmGC compilation adds a third path for pure Julia code that compiles cleanly: interactive figures, embedded Pluto notebooks, and small web apps hosted as plain static files on GitHub Pages.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits alongside other WasmGC ecosystems. "),
                        "Therapy.jl joins a wider group of languages building web tools on WasmGC. Dart's ",
                        A(
                            :href => "https://dart.dev/web/wasm",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "dart2wasm",
                        ),
                        " compiler powers Flutter Web and also builds static HTML sites with ",
                        A(
                            :href => "https://jaspr.site/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Jaspr",
                        ),
                        " (including Google's own ",
                        Code(:class => "db-code", "dart.dev"),
                        " documentation site). Kotlin/Wasm backs Compose Multiplatform on canvas alongside DOM frameworks such as ",
                        A(
                            :href => "https://kilua.dev/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Kilua",
                        ),
                        ", and MoonBit targets both JavaScript and WasmGC for browser apps such as Rabbita and Chai. Those three ecosystems have one practical advantage over Therapy.jl today: Dart, Kotlin/Wasm, and MoonBit can all fall back to compiled JavaScript on older browsers, whereas Therapy.jl emits WasmGC only. We also did not benchmark Therapy.jl compared with Jaspr, Kilua, or MoonBit, so these numbers make no claim about how Therapy.jl compares with other WasmGC stacks.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Why Pluto.jl fits naturally with this model. "),
                        A(
                            :href => "https://github.com/fonsp/Pluto.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Pluto.jl",
                        ),
                        " pairs naturally with ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " because Pluto already tracks which cells depend on each variable before the notebook runs. In a Pluto notebook, each ",
                        Code(:class => "db-code", "@bind"),
                        " slider or toggle works like a Therapy.jl signal, and each group of linked inputs maps cleanly to one isolated WasmGC island. ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " uses that static cell graph to extract and compile only the downstream cells that need to recalculate when a visitor moves a slider.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " also builds on the protocol created by the ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " and ",
                        A(
                            :href => "https://github.com/JuliaPluto/PlutoSliderServer.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "PlutoSliderServer.jl",
                        ),
                        " maintainers. Because ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " separated static notebook HTML from live slider updates, ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " can either run those updates locally in WasmGC (forwarding any uncompilable cells to a live ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " backend) or export lean ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " components (",
                        Code(:class => "db-code", "export_notebook(...)"),
                        ") that match the host site's fonts and theme directly.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Building out the rest of the full stack on existing Julia foundations. "),
                        "A real web application needs more than fast pages and browser widgets. Every production app also needs HTTP servers, databases, sign-in, cloud storage, and deployment. On the server side, Julia already has mature packages maintained over many years, including ",
                        A(
                            :href => "https://github.com/JuliaWeb/HTTP.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "HTTP.jl",
                        ),
                        " (which ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " uses directly), ",
                        A(
                            :href => "https://github.com/JuliaDatabases",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "JuliaDatabases",
                        ),
                        " (",
                        Code(:class => "db-code", "SQLite.jl"),
                        ", ",
                        Code(:class => "db-code", "LibPQ.jl"),
                        ", and the newer pure-Julia ",
                        Code(:class => "db-code", "Postgres.jl"),
                        "), and ",
                        A(
                            :href => "https://github.com/JuliaServices",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "JuliaServices",
                        ),
                        " (for cloud storage and OAuth). What has been missing is a layer connecting those backend pieces to reactive browser views. As an early step, ",
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Recall.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Recall.jl",
                        ),
                        " adds typed ",
                        Code(:class => "db-code", "@table"),
                        " schemas, migrations, and live ",
                        Code(:class => "db-code", "@query"),
                        ", ",
                        Code(:class => "db-code", "@mutation"),
                        ", and ",
                        Code(:class => "db-code", "@action"),
                        " functions that push database updates to open browser tabs over WebSockets. We are using ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " and ",
                        Code(:class => "db-code", "Recall.jl"),
                        " together to build ",
                        A(
                            :href => "https://snapshot.show",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "snapshot.show",
                        ),
                        " (with static hosting on Cloudflare). The maturity gap here is worth keeping in mind: ",
                        Code(:class => "db-code", "HTTP.jl"),
                        ", ",
                        Code(:class => "db-code", "SQLite.jl"),
                        ", ",
                        Code(:class => "db-code", "LibPQ.jl"),
                        ", and ",
                        Code(:class => "db-code", "JuliaServices"),
                        " have years of production use, whereas ",
                        Code(:class => "db-code", "Postgres.jl"),
                        ", ",
                        Code(:class => "db-code", "Therapy.jl"),
                        ", ",
                        Code(:class => "db-code", "Recall.jl"),
                        ", and ",
                        Code(:class => "db-code", "snapshot.show"),
                        " are still young and early-stage.",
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
                        ", Tim Holy noted that AI agents could eventually make Julia more useful rather than less, partly because debugging a single-language codebase avoids tracing inputs across wrapper layers between a high-level language and C++. Whether a similar advantage holds for full-stack scientific web apps, where the simulation, plots, server routes, and browser widgets all live in Julia, is not something these benchmarks test, and that question remains open. Still, being able to trace a bug from physics code to browser widget in one language is a big part of why this experiment felt worth building.",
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
                        "Separating current engineering gaps from built-in trade-offs makes the limits of this stack easier to judge.",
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
                                "Therapy.jl v0.5.0 reloads CSS, routes, components, and cached islands inside one running process. The dev server has mostly been tested on small sites, can still hit edge cases on larger apps, and still needs a restart when package dependencies change in ",
                                Code(:class => "db-code", "Manifest.toml"),
                                ".",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Shared code across many islands. "),
                                "Today each ",
                                Code(:class => "db-code", "@island"),
                                " builds its own standalone ",
                                Code(:class => "db-code", ".wasm"),
                                " file. On pages with many islands, Astro shares one JavaScript runtime across all of them. Splitting shared WasmGC helpers into one common module can narrow that gap, though we have not built or measured that change yet.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Smaller plotting and table binaries. "),
                                "A simple counter island compiles to 0.53 KB compressed, whereas the 10,000-row table sits at 11.09 KB (larger than SolidJS at 4.88 KB and Svelte at 10.62 KB). The 3D WasmMakie plot sits around 770 to 805 KB compressed, and the two-plot Pluto notebook in Figure 5 downloads roughly 3.1 MB because each plot ships its own copy of WasmMakie and inline fonts. Sharing common modules and fonts can cut those downloads down, though plotting code will always be larger than a small button or counter.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Browser events, fallbacks, and UI primitives. "),
                                "Standard clicks and form inputs compile directly, while richer pointer and wheel gestures (such as the 50-line ",
                                Code(:class => "db-code", "bindOrbit3D"),
                                " helper in Figure 4) still use small JavaScript wrappers. Plain ",
                                Code(:class => "db-code", "<form>"),
                                " fallbacks for older browsers and accessible UI primitives (dialogs, menus, focus traps) are still missing or early-stage.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Cross-browser benchmarks and debugging. "),
                                "All benchmarks in Section 3 ran in Chrome on Apple Silicon. We have not yet benchmarked Firefox or Safari, submitted an official pull request to ",
                                Code(:class => "db-code", "krausest/js-framework-benchmark"),
                                ", or built Julia-to-WasmGC source maps for browser step-debugging.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Real-world mileage. "),
                                "Therapy.jl's compiled WasmGC architecture is roughly a week old. The framework still needs larger multi-page apps running in production before its strengths and rough edges are fully understood.",
                            ),
                        ),
                        Div(
                            :style => "border-top:1px solid var(--hairline);padding-top:1rem;",
                            :class => "space-y-4",
                            P(:class => "db-eyebrow", "Structural Trade-Offs (By Design)"),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Dynamic reactive graphs. "),
                                "Compiling reactive dependencies ahead of time is what keeps runtime overhead low. Apps that create thousands of independent reactive signals on the fly inside arbitrary loops are still a better fit for SolidJS, Svelte 5, or Vue 3.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Compile time. "),
                                "Compiling Julia through type inference and ",
                                Code(:class => "db-code", "wasm-opt"),
                                " will always take longer on a cold build than bundling plain JavaScript with Vite or esbuild.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Heavy row shuffles. "),
                                "Each call from WebAssembly to the browser DOM adds a small fixed cost. When many existing table rows move in one frame, hand-written JavaScript stayed slightly faster in our tests (7.52 ms compared with 8.07 ms).",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Pure, well-typed Julia only. "),
                                "WasmTarget.jl compiles pure Julia whose types can be determined at compile time. Code that depends on runtime ",
                                Code(:class => "db-code", "eval"),
                                ", dynamic dispatch, large dynamic packages (such as ",
                                Code(:class => "db-code", "DataFrames.jl"),
                                " or ",
                                Code(:class => "db-code", "DifferentialEquations.jl"),
                                "), or C, C++, and Fortran libraries (including upstream ",
                                Code(:class => "db-code", "Makie.jl"),
                                ", ",
                                Code(:class => "db-code", "Plots.jl"),
                                ", ",
                                Code(:class => "db-code", "FFTW.jl"),
                                ", ",
                                Code(:class => "db-code", "CUDA.jl"),
                                ", and BLAS/LAPACK ",
                                Code(:class => "db-code", "LinearAlgebra"),
                                " routines) stays on the server.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "WasmGC trade-offs and browser support. "),
                                "Compared with linear-memory WebAssembly (such as Rust or C++), WasmGC currently gives up shared multi-threaded memory across GC objects, direct SIMD vector instructions over GC arrays, zero-copy memory sharing with WebGL or WebGPU, and deterministic memory cleanup without browser garbage collection. Requiring ",
                                Code(:class => "db-code", "wasm:js-string"),
                                " with no JavaScript fallback also limits support to recent browsers (Chrome 130+, Firefox 134+, and Safari 26.2+, with Safari 26.6+ needed for streaming compile options).",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Live Julia server trade-offs. "),
                                "When run as a live server instead of a static site generator, a Julia process uses roughly 150 to 300+ MB of baseline RAM, pays startup precompilation time on cold containers, and cannot run on JavaScript edge workers such as Cloudflare Workers or Deno Deploy. Static HTML paired with WasmGC islands is therefore the main sweet spot today.",
                            ),
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-1",
                        "Even with those limits, the stack is already practical for small static scientific dashboards, interactive papers and docs, personal Julia sites, and compatible Pluto notebooks embedded inside larger pages, as long as you are comfortable with early-stage tooling.",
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
                        "WasmGC and JS String Builtins remove much of the runtime overhead that kept garbage-collected languages out of lightweight browser interfaces. By pairing server-rendered HTML with statically compiled islands, Therapy.jl matches hand-written JavaScript on keyed table frame times (1.06x), uses a third of the JavaScript engine memory (3.51 MB), and ships smaller single-island pages (2.63 KB compressed) than the Astro 5 and Qwik 1.12 setups we tested. Those gains come with real trade-offs, and mature JavaScript frameworks still win on table bundle size, localhost server timing, multi-island sharing, and ecosystem depth. Together with Snapshot.jl for compatible Pluto notebooks and WasmMakie.jl for interactive browser plots, this stack is a practical early starting point for publishing interactive web pages straight from pure Julia.",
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
                        "The Therapy.jl keyed table benchmark island, the strict ",
                        Code(:class => "db-code", "<tr>"),
                        " DOM identity check, the differential fuzzer, and the island test suite are all public in the ",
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
                        "). The local Chromium timing and server-rendering comparison scripts are not packaged in the repository yet, and an official pull request to ",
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
                            ") and ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.7.0 in Chromium 149.0.7827.55 on Apple Silicon macOS, compared with upstream ",
                            Code(:class => "db-code", "krausest/js-framework-benchmark"),
                            " builds of vanillajs, SolidJS 1.9.3, Svelte 5.42.1, Vue 3.5.39, Leptos 0.7.0 (CSR), and React 19.0.0, plus local server-rendered builds of Astro 5 and Qwik 1.12. Release v0.5.0 added single-process hot reload and dev-server tooling on top of the v0.4.0 island compiler, and re-running the full benchmark suite on v0.5.0 with ",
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
