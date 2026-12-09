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
        ("results-speed", "Results: Speed & Memory"),
        ("results-loading", "Results: Islands & Engines"),
        ("results-addons", "Results: Notebooks & 3D"),
        ("discussion", "Discussion"),
        ("limitations", "Limitations & Roadmap"),
        ("conclusion", "Conclusion"),
        ("reproduce", "Reproduce & Disclosures"),
    ]

    # Verified benchmark data from GroupTherapyOrg/Therapy.jl/benchmarks/results/
    # Official krausest/js-framework-benchmark webdriver-ts (PR #2181), Google Chrome 158.0.8127.108,
    # macOS arm64 (Apple Silicon), official throttling & weights, n = 15 (25 on select), plus
    # 10,000-row performance.measureUserAgentSpecificMemory() from benchmarks/results/keyed_cdp.json.
    KEYED_ROWS = [
        (
            name = "vanillajs",
            sub = "Hand-written JS",
            frame_geo = 1.04,
            cpu_geo = 1.23,
            create1k = "19.5 ± 0.5",
            create10k = "207.0 ± 8.9",
            mem1k = 2.31,
            mem10k = 13.21,
            mem10k_str = "13.21 MB",
            transfer = "2.5 KB",
            is_therapy = false,
        ),
        (
            name = "Therapy.jl",
            sub = "v0.5.0 · WasmGC",
            frame_geo = 1.09,
            cpu_geo = 1.14,
            create1k = "20.0 ± 0.4",
            create10k = "221.6 ± 15.5",
            mem1k = 2.33,
            mem10k = 13.45,
            mem10k_str = "13.45 MB",
            transfer = "10.9 KB",
            is_therapy = true,
        ),
        (
            name = "SolidJS 1.9",
            sub = "Fine-grained JS",
            frame_geo = 1.13,
            cpu_geo = 2.01,
            create1k = "21.0 ± 0.6",
            create10k = "226.6 ± 8.6",
            mem1k = 3.15,
            mem10k = 20.72,
            mem10k_str = "20.72 MB",
            transfer = "4.5 KB",
            is_therapy = false,
        ),
        (
            name = "Svelte 5.42",
            sub = "Compiled JS",
            frame_geo = 1.14,
            cpu_geo = 2.52,
            create1k = "21.1 ± 0.4",
            create10k = "227.1 ± 9.0",
            mem1k = 3.33,
            mem10k = 21.10,
            mem10k_str = "21.10 MB",
            transfer = "9.7 KB",
            is_therapy = false,
        ),
        (
            name = "NetWasm UI",
            sub = "v0.16 · C# Wasm",
            frame_geo = 1.15,
            cpu_geo = 2.18,
            create1k = "22.1 ± 1.4",
            create10k = "237.6 ± 11.1",
            mem1k = 3.47,
            mem10k = 14.15,
            mem10k_str = "14.15 MB",
            transfer = "119.1 KB",
            is_therapy = false,
        ),
        (
            name = "Vue 3.5",
            sub = "Virtual DOM JS",
            frame_geo = 1.24,
            cpu_geo = 3.84,
            create1k = "23.3 ± 0.5",
            create10k = "247.3 ± 9.2",
            mem1k = 4.43,
            mem10k = 29.56,
            mem10k_str = "29.56 MB",
            transfer = "23.3 KB",
            is_therapy = false,
        ),
        (
            name = "Leptos 0.7",
            sub = "Rust -> linear Wasm",
            frame_geo = 1.26,
            cpu_geo = 3.52,
            create1k = "26.4 ± 2.4",
            create10k = "272.4 ± 8.8",
            mem1k = 3.19,
            mem10k = 19.73,
            mem10k_str = "19.73 MB",
            transfer = "48.8 KB",
            is_therapy = false,
        ),
        (
            name = "React 19.2",
            sub = "Hooks VDOM",
            frame_geo = 1.41,
            cpu_geo = 6.10,
            create1k = "24.6 ± 1.0",
            create10k = "344.7 ± 9.2",
            mem1k = 4.89,
            mem10k = 31.56,
            mem10k_str = "31.56 MB",
            transfer = "51.4 KB",
            is_therapy = false,
        ),
    ]

    # Chart rows: all 8 official krausest frameworks on the exact same total-browser-memory scale
    # (measureUserAgentSpecificMemory includes V8 JS + WasmGC + Blink DOM + Rust/C# linear Wasm).
    CHART_FWS = [
        (label = "vanillajs (Hand-written)", frame = 1.04, cpu = 1.23, mem10k = 13.21, mem_txt = "13.21 MB", kind = :vanilla),
        (label = "Therapy.jl v0.5.0", frame = 1.09, cpu = 1.14, mem10k = 13.45, mem_txt = "13.45 MB", kind = :therapy),
        (label = "SolidJS 1.9", frame = 1.13, cpu = 2.01, mem10k = 20.72, mem_txt = "20.72 MB", kind = :peer),
        (label = "Svelte 5.42", frame = 1.14, cpu = 2.52, mem10k = 21.10, mem_txt = "21.10 MB", kind = :peer),
        (label = "NetWasm UI 0.16 (C#)", frame = 1.15, cpu = 2.18, mem10k = 14.15, mem_txt = "14.15 MB", kind = :peer),
        (label = "Vue 3.5", frame = 1.24, cpu = 3.84, mem10k = 29.56, mem_txt = "29.56 MB", kind = :peer),
        (label = "Leptos 0.7 (Rust)", frame = 1.26, cpu = 3.52, mem10k = 19.73, mem_txt = "19.73 MB", kind = :peer),
        (label = "React 19.2 (Hooks)", frame = 1.41, cpu = 6.10, mem10k = 31.56, mem_txt = "31.56 MB", kind = :peer),
    ]

    fmt2(x::Real) = begin
        v = round(Int, x * 100)
        "$(div(v, 100)).$(lpad(mod(v, 100), 2, '0'))"
    end

    # 40 static <article> sections + 1 interactive Counter island (Chrome 158, n = 15 cold loads).
    # Source: Therapy.jl/benchmarks/results/ssr_islands.json
    SSR_ROWS = [
        (name = "Therapy.jl v0.5.0", sub = "1 island · eager", html = 0.79, jswasm = 2.46, prefetch = 0.0, total = 3.25, ready = "19.1 ± 3.7 ms", click1 = "42.3 ± 6.9 ms", ratio = "1.0x", is_therapy = true),
        (name = "Astro 5 + Preact", sub = "client:load", html = 2.31, jswasm = 7.25, prefetch = 0.0, total = 9.56, ready = "22.0 ± 1.4 ms", click1 = "38.9 ± 1.0 ms", ratio = "2.9x", is_therapy = false),
        (name = "Astro 5 + SolidJS", sub = "client:load", html = 2.51, jswasm = 7.58, prefetch = 0.0, total = 10.09, ready = "21.4 ± 3.5 ms", click1 = "39.8 ± 5.4 ms", ratio = "3.1x", is_therapy = false),
        (name = "Astro 5 + Svelte 5", sub = "client:load", html = 2.32, jswasm = 13.14, prefetch = 0.0, total = 15.46, ready = "24.6 ± 6.6 ms", click1 = "38.1 ± 2.0 ms", ratio = "4.8x", is_therapy = false),
        (name = "Qwik 1.12", sub = "Resumable SSR*", html = 1.49, jswasm = 3.69, prefetch = 18.74, total = 23.92, ready = "22.9 ± 2.4 ms", click1 = "106.6 ± 28.8 ms", ratio = "7.4x*", is_therapy = false),
    ]

    # Multi-island scaling across 1, 3, 5, and 10 distinct islands (plus 10 shared instances of one @island)
    SSR_SCALING_ROWS = [
        (name = "Therapy.jl v0.5.0", sub = "Distinct @islands", n1 = "3.25 KB", n3 = "6.32 KB", n5 = "9.36 KB", n10 = "16.96 KB", delta = "+1.52 KB", is_therapy = true),
        (name = "Therapy.jl v0.5.0", sub = "10 shared instances", n1 = "3.25 KB", n3 = "3.27 KB", n5 = "3.28 KB", n10 = "3.31 KB", delta = "+0.01 KB", is_therapy = true),
        (name = "Astro 5 + Preact", sub = "Shared Preact runtime", n1 = "9.56 KB", n3 = "10.25 KB", n5 = "10.92 KB", n10 = "12.61 KB", delta = "+0.34 KB", is_therapy = false),
        (name = "Astro 5 + SolidJS", sub = "Shared Solid runtime", n1 = "10.09 KB", n3 = "10.82 KB", n5 = "11.54 KB", n10 = "13.34 KB", delta = "+0.36 KB", is_therapy = false),
        (name = "Astro 5 + Svelte 5", sub = "Shared Svelte runtime", n1 = "15.46 KB", n3 = "16.29 KB", n5 = "17.11 KB", n10 = "19.14 KB", delta = "+0.41 KB", is_therapy = false),
        (name = "Qwik 1.12", sub = "Resumable SSR*", n1 = "23.92 KB*", n3 = "24.03 KB*", n5 = "24.13 KB*", n10 = "24.36 KB*", delta = "+0.05 KB", is_therapy = false),
    ]

    # Cross-browser WasmGC verification (Chromium 158 V8 + WebKit 26.5 Safari / JSC, n = 10 runs)
    # Source: Therapy.jl/benchmarks/results/cross_browser.json
    XB_ROWS = [
        (name = "Therapy.jl v0.5.0", c1k = "22.7 ms", cRepl = "19.8 ms", c10k = "215.0 ms", w1k = "55.5 ms", wRepl = "51.5 ms", w10k = "773.5 ms", is_therapy = true),
        (name = "VanillaJS", c1k = "22.5 ms", cRepl = "19.8 ms", c10k = "208.0 ms", w1k = "52.0 ms", wRepl = "50.0 ms", w10k = "740.0 ms", is_therapy = false),
        (name = "SolidJS 1.9", c1k = "24.0 ms", cRepl = "21.1 ms", c10k = "227.0 ms", w1k = "53.0 ms", wRepl = "53.0 ms", w10k = "729.0 ms", is_therapy = false),
        (name = "Svelte 5.42", c1k = "27.1 ms", cRepl = "23.6 ms", c10k = "196.2 ms", w1k = "53.5 ms", wRepl = "60.0 ms", w10k = "768.0 ms", is_therapy = false),
        (name = "Leptos 0.7 (Rust)", c1k = "33.6 ms", cRepl = "29.7 ms", c10k = "240.7 ms", w1k = "61.0 ms", wRepl = "62.0 ms", w10k = "803.0 ms", is_therapy = false),
    ]

    STRESS_ROWS = [
        (
            test = "Emoji and Multibyte Text Updates (1,000 Rows)",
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
            test = "Random Shuffle and Full Reverse (1,000 Rows)",
            peer = "vanillajs: 7.52 / 7.40 ms, SolidJS: 7.87 / 7.56 ms",
            therapy = "8.07 / 7.83 ms total",
            note = "Hand-written JavaScript and SolidJS stay slightly faster when almost every existing table row moves in a single frame.",
        ),
        (
            test = "Reactive Graphs Built at Runtime",
            peer = "SolidJS: dynamic chain of 1,000 nodes in 66.8 ms",
            therapy = "Fixed graphs wired at compile time only (up to 130 effects tested)",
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
        "default", "if", "else", "true", "false", "null", "undefined", "as",
    ])
    RUST_KEYWORDS = Set([
        "pub", "fn", "let", "mut", "move", "impl", "return", "struct", "use",
        "if", "else", "for", "in", "true", "false", "match",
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
            elseif c == '<' && nextind(code, i) <= last_i && code[nextind(code, i)] == '!'
                close_r = findnext("-->", code, i)
                j = isnothing(close_r) ? nextind(code, last_i) : nextind(code, last(close_r))
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("cmt", slice))
                prev_char = '>'
                i = j
            elseif c == '$' && nextind(code, i) <= last_i && is_id_start(code[nextind(code, i)])
                j = nextind(code, i)
                while j <= last_i && (isletter(code[j]) || isdigit(code[j]) || code[j] == '_')
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("macro", slice))
                prev_char = 'a'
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
                while j <= last_i && (isletter(code[j]) || isdigit(code[j]) || code[j] == '_' || (in_tag && brace_depth == 0 && code[j] == ':'))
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
                elseif in_tag && brace_depth == 0 && (next_c == '=' || occursin(':', word))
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

    function highlight_rust(code::String)
        io = IOBuffer()
        i = firstindex(code)
        last_i = lastindex(code)
        prev_char = '\0'
        after_fn = false
        in_tag = false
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
            elseif c == '#' && nextind(code, i) <= last_i && code[nextind(code, i)] == '['
                j = nextind(code, i)
                while j <= last_i && code[j] != ']'
                    j = nextind(code, j)
                end
                j = j <= last_i ? nextind(code, j) : j
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("macro", slice))
                prev_char = ']'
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
                    prev_char = 'a'
                    i = k
                else
                    write(io, esc_html("<"))
                    prev_char = '<'
                    i = n1
                end
            elseif in_tag && c == '>'
                write(io, tok_span("punct", ">"))
                in_tag = false
                prev_char = '>'
                i = nextind(code, i)
            elseif (c == '-' && nextind(code, i) <= last_i && code[nextind(code, i)] == '>') ||
                   (c == '=' && nextind(code, i) <= last_i && code[nextind(code, i)] == '=')
                j = nextind(code, i)
                write(io, tok_span("op", SubString(code, i, j)))
                prev_char = code[j]
                i = nextind(code, j)
            elseif isdigit(c) && !is_id_char(prev_char)
                j = nextind(code, i)
                while j <= last_i && (isdigit(code[j]) || isletter(code[j]))
                    j = nextind(code, j)
                end
                slice = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                write(io, tok_span("num", slice))
                prev_char = '0'
                i = j
            elseif is_id_start(c)
                j = nextind(code, i)
                while j <= last_i && (isletter(code[j]) || isdigit(code[j]) || code[j] == '_' || code[j] == '!' || (in_tag && code[j] == ':'))
                    j = nextind(code, j)
                end
                word = j <= last_i ? SubString(code, i, prevind(code, j)) : SubString(code, i, last_i)
                next_c = j <= last_i ? code[j] : '\0'
                if endswith(word, "!")
                    write(io, tok_span("macro", word))
                elseif word in RUST_KEYWORDS
                    write(io, tok_span("kw", word))
                    after_fn = (word == "fn")
                elseif after_fn
                    write(io, tok_span("fn", word))
                    after_fn = false
                elseif in_tag && (next_c == '=' || occursin(':', word))
                    write(io, tok_span("sym", word))
                elseif isuppercase(first(word))
                    write(io, tok_span("type", word))
                elseif next_c == '('
                    write(io, tok_span("fn", word))
                else
                    write(io, esc_html(word))
                end
                prev_char = 'a'
                i = j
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

    function highlight_code(code::String, lang::String)
        l = lowercase(lang)
        if l == "julia"
            return highlight_julia(code)
        elseif l == "jsx" || l == "tsx" || l == "js" || l == "svelte" || l == "astro"
            return highlight_jsx(code)
        elseif l == "rust" || l == "rs"
            return highlight_rust(code)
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

    tabbed_compare_box(chart_id::String, aria_label::String, tabs::Vector, therapy_title::String, therapy_code::String) = Div(
        :class => "grid grid-cols-1 md:grid-cols-2 gap-4",
        :style => "align-items:stretch;",
        Div(
            Symbol("data-blog-chart") => chart_id,
            :class => "blog-code-box",
            :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;overflow:hidden;display:flex;flex-direction:column;",
            Div(
                :style => "padding:0.36rem 0.75rem;border-bottom:1px solid var(--hairline);background:var(--surface-2);display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:0.5rem;",
                Div(
                    :role => "group",
                    Symbol("aria-label") => aria_label,
                    :style => "display:flex;flex-wrap:wrap;align-items:center;gap:0.25rem;",
                    [
                        Button(
                            :type => "button",
                            Symbol("data-blog-chart-tab") => t.id,
                            Symbol("data-lang") => t.lang,
                            Symbol("data-active") => idx == 1 ? "true" : "false",
                            Symbol("aria-pressed") => idx == 1 ? "true" : "false",
                            :class => "blog-syn-tab",
                            t.label,
                        )
                        for (idx, t) in enumerate(tabs)
                    ]...,
                ),
                Span(Symbol("data-blog-chart-badge") => "1", :class => "font-mono text-[11px] db-muted", tabs[1].lang),
            ),
            [
                Div(
                    Symbol("data-blog-chart-panel") => t.id,
                    :style => idx == 1 ? "display:block;flex:1;" : "display:none;flex:1;",
                    Pre(
                        :style => "margin:0;padding:0.8rem 0.85rem;overflow-x:auto;font-size:0.72rem;line-height:1.58;font-family:var(--font-mono);background:transparent;",
                        Code(:class => "db-syn", RawHtml(highlight_code(t.code, t.lang))),
                    ),
                )
                for (idx, t) in enumerate(tabs)
            ]...,
        ),
        Div(
            :class => "blog-code-box",
            :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;overflow:hidden;display:flex;flex-direction:column;",
            Div(
                :style => "padding:0.48rem 0.9rem;border-bottom:1px solid var(--hairline);background:var(--surface-2);display:flex;justify-content:space-between;align-items:center;gap:0.75rem;",
                Span(:class => "font-mono text-xs font-medium text-[var(--text)]", therapy_title),
                Span(:class => "font-mono text-[11px] db-muted", "julia"),
            ),
            Pre(
                :style => "margin:0;padding:0.8rem 0.85rem;overflow-x:auto;font-size:0.72rem;line-height:1.58;font-family:var(--font-mono);flex:1;background:transparent;",
                Code(:class => "db-syn", RawHtml(highlight_code(therapy_code, "julia"))),
            ),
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
  <text x="326" y="321" font-size="10" font-family="var(--font-mono)" fill="var(--text-2)">Counter: 0.53 KB gz (+1.93 KB JS)</text>
  <text x="326" y="341" font-size="10" font-family="var(--font-mono)" fill="var(--text-2)">Keyed 10k table: 10.9 KB gz</text>

  <!-- Lane 2 Column 3 (browser runtime cards) -->
  <rect x="626" y="196" width="230" height="76" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="219" font-size="12.5" font-weight="600" fill="var(--text)">DOM Updates via JS Imports</text>
  <text x="640" y="237" font-size="11" fill="var(--text-2)">Browser GC + wasm:js-string</text>
  <text x="640" y="256" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">Static signals · zero VDOM</text>

  <rect x="626" y="288" width="230" height="76" rx="5" fill="var(--surface)" stroke="var(--hairline-strong)" stroke-width="1.15"/>
  <text x="640" y="311" font-size="12.5" font-weight="600" fill="var(--text)">Notebooks &amp; Canvas2D</text>
  <text x="640" y="329" font-size="11" fill="var(--text-2)">Native DOM components</text>
  <text x="640" y="348" font-size="10" font-family="var(--font-mono)" fill="var(--text-3)">No iframes · Julia cells</text>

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
  var badge=box.querySelector('[data-blog-chart-badge]');
  var lang=btn.getAttribute('data-lang');
  if(badge&&lang)badge.textContent=lang;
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

        frame_items = [(label = r.label, val = r.frame, txt = "$(fmt2(r.frame))x", kind = r.kind) for r in CHART_FWS]
        cpu_items = [(label = r.label, val = r.cpu, txt = "$(fmt2(r.cpu))x", kind = r.kind) for r in CHART_FWS]
        mem_items = [(label = r.label, val = r.mem10k, txt = r.mem_txt, kind = r.kind) for r in CHART_FWS]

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
                        Span("December 9, 2026"),
                        Span("·"),
                        Span("Dale Black"),
                        Span("·"),
                        Span("18 min read"),
                    ),
                    H1(
                        :class => "db-display text-3xl sm:text-[2.6rem] leading-[1.09]",
                        "Julia with WasmGC Now Has the Fastest Full-Stack Web Framework in the World*",
                    ),
                    P(
                        :class => "db-lede text-[1.03rem]",
                        "Compiling interactive web pages, embedded Pluto notebooks, and 2D and 3D plots straight from Julia for modern browsers, with no JavaScript framework and no live Julia server required.",
                    ),
                ),

                # Abstract & The Asterisk
                Section(
                    :id => "tldr",
                    :class => "db-divider pt-8 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "Abstract · Summary & The Asterisk"),
                    Div(
                        :class => "space-y-4",
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "* Yes, that headline is intentionally hyperbolic. "),
                            "Do not take \"fastest in the world\" too seriously. Therapy.jl's browser compiler is still brand new, has almost no outside users yet, and is nowhere near replacing React, Svelte, or SolidJS for production web teams. We submitted an official entry (",
                            A(:href => "https://github.com/krausest/js-framework-benchmark/pull/2181", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "PR #2181"),
                            ") to ",
                            Code(:class => "db-code", "krausest/js-framework-benchmark"),
                            " and measured both Chrome 158 and Safari (WebKit 26.5) on one Apple Silicon Mac, while leaving backend servers and Firefox (blocked in headless mode by our local test sandbox) untested. Even inside these tests, hand-written JavaScript stays faster overall (1.04x compared with 1.09x), SolidJS and Svelte 5 ship smaller bundles for the 10,000-row table with faster cold startup, Astro 5 with Preact or SolidJS drops below Therapy.jl in download size once a page has 6 to 7 distinct islands, and VanillaJS and SolidJS stay 4% to 6% faster on Safari at 10,000 rows.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Why the result still matters. "),
                            "Even with those caveats, a brand-new Julia framework compiling to WebAssembly finished right behind hand-written JavaScript on the official Chrome 158 table benchmark (1.09x weighted response time compared with 1.04x for VanillaJS, ahead of SolidJS at 1.13x, Svelte 5 at 1.14x, C# NetWasm UI at 1.15x, Vue 3 at 1.24x, Rust Leptos at 1.26x, and React 19 at 1.41x). Looking only at framework execution time (each framework's own code running before Chrome lays out and draws the page), Therapy.jl led the table at 1.14x (ahead of VanillaJS at 1.23x). Measuring total memory inside the browser tab (JavaScript, WasmGC, shared page layout memory, and Rust or C# linear memory together) showed Therapy.jl at 2.33 MB for 1,000 rows and 13.45 MB for 10,000 rows, matching VanillaJS (13.21 MB) and cutting total tab memory by 32% to 57% compared with Leptos (19.73 MB), SolidJS (20.72 MB), Svelte 5 (21.10 MB), Vue 3 (29.56 MB), and React 19 (31.56 MB). On a long static article page with one interactive counter, the total download was 3.25 KB (three to five times smaller than Astro 5), and the same keyed table ran cleanly on Safari's WebKit 26.5 engine. For people who already work in Julia, this opens a practical way to publish fast interactive pages without maintaining a separate JavaScript codebase or running live servers.",
                        ),
                        P(
                            :class => "db-body text-[15px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "What builds on top of the same compiler. "),
                            "Everything here rests on ",
                            A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                            ", a registered Julia compiler that turns clean Julia code into modern browser WebAssembly (WebAssembly Garbage Collection, or WasmGC). Companion packages build straight on top of that compiler. ",
                            Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                            " embeds interactive ",
                            Code(:class => "db-code", "Pluto.jl"),
                            " notebooks directly into pages without iframes, compiling supported slider cells to run locally in the browser. ",
                            Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                            " reimplements a subset of Makie's plotting API in Julia to draw interactive 2D and 3D figures straight onto an HTML canvas (92.5 KB compressed for the live 3D plot in this post). ",
                            A(:href => "https://github.com/GroupTherapyOrg/Recollect.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Recollect.jl"),
                            " adds a registered typed reactive database layer, and ",
                            A(:href => "https://snapshot.show", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "snapshot.show"),
                            " brings the whole stack together so you can publish Pluto notebooks, Therapy.jl websites, and live demos straight from GitHub (Section 4). Honest limits sit in Sections 4 and 5, and Section 7 links directly to PR #2181, every benchmark script, and all raw JSON datasets on GitHub.",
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
                        "For the past decade, web development has balanced two competing goals: loading pages quickly and keeping clicks smooth once the page opens. Early websites built on the server sent plain HTML immediately, which loaded fast but forced a full page reload on every small interaction. Single-page JavaScript apps solved that by moving rendering into the browser, yet they added heavy overhead. Even a simple page with a few buttons began downloading large JavaScript runtimes, keeping a second virtual copy of the page in memory (a Virtual DOM), and comparing old and new copies after every click.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Over the last few years, web frameworks have worked hard to strip away that overhead, using different strategies for different jobs. Rendering on the server sends ready-to-read HTML on the first request so visitors view content right away. Tools like HTMX skip browser compilers altogether when interactions can simply ask a server for fresh HTML. For interactions that should run locally in the browser without waiting on a server, Astro's islands pattern keeps static text as plain HTML and sends code only for the interactive pieces. Alongside that, targeted signal frameworks (such as SolidJS, Svelte 5, and Rust's Leptos) update only the exact text or attribute that changed instead of comparing virtual page trees.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Scientific computing and Julia users have mostly watched this progress from the sidelines. Researchers who already write simulations, data pipelines, and plots in Julia rarely have time to maintain a second TypeScript and React app just to share an interactive figure or dashboard. Tools such as Dash, Streamlit, Shiny, and hosted Pluto servers avoid the language split by running code on a remote machine, but every visitor then uses live server memory and waits on network round trips. Earlier WebAssembly compilers for garbage-collected languages ran into a different wall: browsers did not manage WebAssembly objects natively, so compiled apps had to bundle an entire runtime and memory manager inside the download, turning small widgets into downloads several megabytes in size.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Modern Chrome, Firefox, and Safari now include two browser features that remove that wall: WebAssembly Garbage Collection (WasmGC) and built-in JavaScript string helpers (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "). Instead of shipping a private memory manager, compiled WebAssembly code stores its data directly inside the browser's own garbage collector, passes text natively to the page, and updates HTML elements through small JavaScript helper calls. Built on our Julia compiler for WasmGC (",
                        A(:href => "https://github.com/GroupTherapyOrg/WasmTarget.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "WasmTarget.jl"),
                        "), ",
                        Strong(:class => "text-[var(--text)]", "Therapy.jl"),
                        " brings static HTML from the server, interactive islands, and signals wired at compile time together in Julia. Alongside it, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " embeds compatible ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks directly into pages, and ",
                        Strong(:class => "text-[var(--text)]", "WasmMakie.jl"),
                        " draws interactive 2D and 3D plots onto an HTML canvas. Within the slice of Julia that compiles cleanly, these packages let you publish interactive pages, notebooks, and figures from one language without building a separate JavaScript app.",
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
                        " tells the compiler to turn only that interactive piece into WebAssembly. Note that Section 3 benchmarks only the browser pieces (the official keyed table, pages with multiple islands, Chrome and Safari tests, and targeted stress tests) and runs the two live scientific demos, while server throughput, routing, and hot reload were not benchmarked.",
                    ),

                    # Collapsible example: plain Julia SSR function and @island
                    RawHtml("""<details class="blog-details">
  <summary>
    <span>Example: plain Julia component (server HTML only) compared with <code class="db-code">@island</code> (compiled to WasmGC)</span>
    <span class="blog-chev" aria-hidden="true">▸</span>
  </summary>
  <div class="blog-details-body space-y-3">
    <p class="db-body text-sm leading-relaxed" style="margin:0;">A regular Julia function renders once on the server or at build time and sends plain HTML with zero browser bytes. Adding <code class="db-code">@island</code> compiles only that interactive widget to a standalone <code class="db-code">.wasm</code> file, and both compose naturally inside the same page route:</p>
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
() -> MainEl(GreetingCard("Julia"), LikeButton())""", "julia"))</code></pre>
    </div>
  </div>
</details>"""),

                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "For interactive components, the nested HTML structure looks much like JSX while the reactive signals follow SolidJS, shown side by side below:",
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
                            " is a plain Julia function that returns HTML, including dynamic route folders (",
                            Code(:class => "db-code", "[param]"),
                            " and ",
                            Code(:class => "db-code", "[...slug]"),
                            "), nested ",
                            Code(:class => "db-code", "_layout.jl"),
                            " shells, and JSON API routes in ",
                            Code(:class => "db-code", "Therapy.jl v0.5.3"),
                            ". Static pages stay pure HTML with no browser code unless you add an interactive island or turn on smooth page navigation. For live servers, the HTTP routing, middleware (such as cross-origin rules, rate limiting, and authentication), and WebSocket handling were ported from ",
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
                            "Normal sites with multiple pages reload the entire document every time you click a link. Modeled on Astro 5's ",
                            Code(:class => "db-code", "<ClientRouter />"),
                            ", Therapy.jl includes an optional small navigation script that fetches the next HTML page in the background, swaps the page body smoothly with the browser's View Transitions API, and starts the new page's islands. Because this script uses JavaScript to fetch pages, it stays turned off on plain static benchmarks such as the 3.25 KB counter test in Section 3.3.",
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
                            " compiler, which showed that a garbage-collected language can run cleanly in modern browsers without bundling its own memory manager. Julia normally compiles code in four steps: parsing, lowering, type inference, and native code generation. ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " steps in right after type inference and writes browser WebAssembly (WasmGC) instead of native code. Where Julia's standard library or scientific packages would normally call a C library, ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " substitutes Julia replacements (the same overlay pattern used by ",
                            Code(:class => "db-code", "CUDA.jl"),
                            " and ",
                            A(
                                :href => "https://github.com/JuliaGPU/GPUCompiler.jl",
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-link",
                                "GPUCompiler.jl",
                            ),
                            "). As of ",
                            Code(:class => "db-code", "v0.8.1"),
                            ", those overlays cover a growing slice of scientific Julia (including dense ",
                            Code(:class => "db-code", "LinearAlgebra"),
                            ", ",
                            Code(:class => "db-code", "Statistics"),
                            ", ",
                            Code(:class => "db-code", "SparseArrays"),
                            ", ",
                            Code(:class => "db-code", "ImageFiltering"),
                            ", Julia FFTs, and parts of the SciML ODE and linear solver stack). Code that still calls C or Fortran libraries without an overlay, uses runtime ",
                            Code(:class => "db-code", "eval"),
                            ", or relies on dynamic dispatch stays on the server.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Compiled interactive islands (SolidJS, JSX, and Leptos). "),
                            "Interactive widgets look much like JSX component trees and use targeted signals modeled on SolidJS (",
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
                            ", paired with a tiny JavaScript runtime and loader (1.93 KB compressed in total for the counter test) that connects WebAssembly to the page.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Fast keyed tables without a Virtual DOM. "),
                            "When rendering a list of rows with ",
                            Code(:class => "db-code", "For"),
                            ", Therapy.jl stamps each new row from a single prebuilt HTML ",
                            Code(:class => "db-code", "<template>"),
                            " and keeps existing table rows in place during updates and swaps. Instead of attaching a separate click handler to every row, Therapy.jl attaches one shared listener to the table body. Julia text strings pass straight into browser text nodes through the browser's built-in WebAssembly string helpers using a small reused buffer.",
                        ),
                        P(
                            :class => "db-body text-[15.5px] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Pluto notebooks and canvas plots on the same compiler. "),
                            "Snapshot.jl inspects a Pluto notebook's cell graph, finds the cells controlled by ",
                            Code(:class => "db-code", "@bind"),
                            " sliders or buttons, and compiles compatible Julia groups to run locally in the browser. Groups that rely on C libraries without an overlay or unsupported packages (such as ",
                            Code(:class => "db-code", "Plots.jl"),
                            ", ",
                            Code(:class => "db-code", "CairoMakie.jl"),
                            ", or ",
                            Code(:class => "db-code", "DataFrames.jl"),
                            ") either display their static output from build time or forward slider changes to a live ",
                            Code(:class => "db-code", "PlutoSliderServer.jl"),
                            " backend. For browser plotting, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " does not compile upstream ",
                            Code(:class => "db-code", "Makie.jl"),
                            ". Instead, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " is a standalone Julia reimplementation of a subset of Makie's ",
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
                            " files by content hash so unchanged widgets skip recompilation. Build errors and browser crashes show up both in an overlay on the page and at simple JSON endpoints (",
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
                        "All primary speed, memory, island scaling, and browser engine numbers in Section 3 were measured on one Apple Silicon Mac in Google Chrome 158 (",
                        Code(:class => "db-code", "158.0.8127.108"),
                        ", V8) and WebKit 26.5 (Safari's JavaScriptCore engine). Headless Firefox failed to start under our local macOS runner sandbox and remains untested here, though the browser benchmark script supports Firefox locally. Four targeted stress tests (Table 5) were recorded earlier on the same laptop in Chromium 149.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "For the keyed table benchmark, we submitted ",
                        Code(:class => "db-code", "frameworks/keyed/therapy/"),
                        " as ",
                        A(:href => "https://github.com/krausest/js-framework-benchmark/pull/2181", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "PR #2181"),
                        " to ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        ", passed its ",
                        Code(:class => "db-code", "npm run rebuild-ci keyed/therapy"),
                        " verification gate (keyed row identity and strict security checks), and ran the official ",
                        Code(:class => "db-code", "webdriver-ts"),
                        " runner directly across eight frameworks: vanillajs, Therapy.jl v0.5.0, SolidJS 1.9, Svelte 5.42, C# NetWasm UI 0.16, Vue 3.5, Rust Leptos 0.7 (the pinned upstream entry), and React 19.2. Those runs use the official 2x to 4x CPU throttling on small interactions, official weighted geometric means, 15 runs per test (25 on row selection), and Chrome's ",
                        Code(:class => "db-code", "performance.measureUserAgentSpecificMemory()"),
                        " counter. Because the official suite measures memory only up to 1,000 rows, we added a matching Chrome 158 script (",
                        Code(:class => "db-code", "benchmarks/run_keyed_cdp.mjs"),
                        ") that measures ",
                        Code(:class => "db-code", "measureUserAgentSpecificMemory()"),
                        " at 10,000 rows so JavaScript heaps, WasmGC objects, shared Blink DOM layout memory, and Rust or C# linear WebAssembly memory all sit on one scale.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "To verify that fast table numbers come from real keyed rendering rather than benchmark tricks, every Therapy.jl table build passes official ",
                        Code(:class => "db-code", "krausest"),
                        " keyed checks, our Chrome and Safari compliance check (",
                        Code(:class => "db-code", "verify_keyed_compliance.mjs"),
                        ") verifying strict HTML ",
                        Code(:class => "db-code", "<tr>"),
                        " identity across swaps and updates, and a fuzzer running 480 random edits (",
                        Code(:class => "db-code", "test/test_keyed_for_fuzz.jl"),
                        ") that compares every edit with a reference Julia model. We also ran a direct comparison at 10,000 rows between the default batched build and the simpler unbatched build (",
                        Code(:class => "db-code", "--no-batch"),
                        "). To measure how downloads scale as pages add widgets, we built matching local server apps for Astro 5 (Preact, SolidJS, and Svelte 5), Qwik 1.12, and Therapy.jl v0.5.0 across 1, 3, 5, and 10 distinct counter islands (plus 10 reused instances of one island) over 15 fresh uncached loads in Chrome 158.",
                    ),
                ),

                # 3.1 Results: Ergonomics
                Section(
                    :id => "results-ergonomics",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.1 Results · Developer Ergonomics"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Writing Pages, Interactive Islands, and Reactive Lists in Plain Julia"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Before looking at speed and memory numbers, it helps to see what everyday code in Therapy.jl looks like beside established web frameworks. Therapy.jl borrows three familiar ideas: routes organized as files (Next.js), static pages with optional islands (Astro), and targeted reactive signals (SolidJS and Leptos), all written with ordinary Julia function calls instead of a separate template language. Click any framework tab below to compare two common patterns side by side.",
                    ),

                    H3(:class => "db-title text-lg pt-1", "Pattern 1: Separating Static HTML from Browser Interactivity"),
                    tabbed_compare_box(
                        "ergo-island-cmp",
                        "Page and island framework comparison",
                        [
                            (
                                id = "astro",
                                label = "Astro 5",
                                lang = "astro",
                                code = """---
// src/pages/index.astro (static HTML by default)
import Stepper from "../components/Stepper.tsx";
---
<main>
  <div class="space-y-1">
    <h1>Experiment</h1>
    <p>Plain HTML, zero client code.</p>
  </div>
  <Stepper client:load init={1} />
</main>

// Stepper.tsx lives in a separate Solid, Svelte,
// or React file and loads in the browser""",
                            ),
                            (
                                id = "nextjs",
                                label = "Next.js (RSC)",
                                lang = "tsx",
                                code = """// app/page.tsx (React Server Component)
// Keeps page code on the server, while Next.js
// still ships the React client runtime
import { Stepper } from "./Stepper";

export default function Page() {
  return (
    <main>
      <div className="space-y-1">
        <h1>Experiment</h1>
        <p>Plain HTML from the server.</p>
      </div>
      <Stepper init={1} />
    </main>
  );
}

// app/Stepper.tsx starts with "use client"
// and holds useState plus the click handler""",
                            ),
                            (
                                id = "sveltekit",
                                label = "SvelteKit",
                                lang = "svelte",
                                code = """<!-- src/routes/+page.svelte (loads browser code for route) -->
<script>
  let step = \$state(1);
  let scaled = \$derived(step * 10);
</script>

<main>
  <div class="space-y-1">
    <h1>Experiment</h1>
    <p>Plain HTML, zero client code.</p>
  </div>
  <button onclick={() => step++}>
    Step: {step} ({scaled} ms)
  </button>
</main>""",
                            ),
                        ],
                        "Therapy.jl (formatted with Fatou)",
                        """# Plain Julia -> static HTML (0 bytes JS)
function PageHeader(title::String)
    Div(
        :class => "space-y-1",
        H1(title),
        P("Plain HTML, zero client code."),
    )
end

# @island -> compiled to WasmGC
@island function Stepper(; init::Int = 1)
    step, set_step = create_signal(init)
    scaled = create_memo(() -> step() * 10)
    return Button(
        :on_click => () -> set_step(step() + 1),
        "Step: ",
        step,
        " (",
        scaled,
        " ms)",
    )
end

() -> MainEl(
    PageHeader("Experiment"),
    Stepper(),
)""",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Each framework handles the split between server and browser differently. Astro 5 uses islands: static HTML sends zero browser runtime, and interactive widgets live in separate component files. Next.js uses React Server Components rather than islands, keeping server component code off the browser while still sending the React browser runtime and placing interactive widgets in separate ",
                        Code(:class => "db-code", "\"use client\""),
                        " files. SvelteKit keeps everything in one compact file and loads browser code to wire up the whole route. Therapy.jl keeps plain server functions and ",
                        Code(:class => "db-code", "@island"),
                        " widgets together in one Julia file with no extra template syntax, compiling only the ",
                        Code(:class => "db-code", "@island"),
                        " block to WebAssembly. Paired with ",
                        A(
                            :href => "https://github.com/jolars/fatou",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Fatou",
                        ),
                        " (a Julia formatter and language server written in Rust and modeled on Prettier), nested element calls format automatically into clean indented trees that look much like JSX formatted with Prettier. The honest trade-off is that deeply nested markup stays slightly more compact in JSX or ",
                        Code(:class => "db-code", ".svelte"),
                        " files, and Astro lets teams mix React, Svelte, and SolidJS widgets inside one site.",
                    ),

                    H3(:class => "db-title text-lg pt-2", "Pattern 2: Reactive Lists, Keyed Updates, and Row Selection"),
                    tabbed_compare_box(
                        "ergo-list-cmp",
                        "Reactive list framework comparison",
                        [
                            (
                                id = "solid",
                                label = "SolidJS",
                                lang = "jsx",
                                code = """function SelectableList() {
  const [items, setItems] = createSignal(seed());
  const [sel, setSel] = createSignal(0);
  const isSel = createSelector(sel);

  return (
    <ul>
      <For each={items()}>
        {(row) => (
          <li classList={{ active: isSel(row.id) }}>
            <button onClick={() => setSel(row.id)}>
              {row.name}
            </button>
          </li>
        )}
      </For>
    </ul>
  );
}""",
                            ),
                            (
                                id = "svelte5",
                                label = "Svelte 5",
                                lang = "svelte",
                                code = """<script>
  let items = \$state(seed());
  let sel = \$state(0);
</script>

<ul>
  {#each items as row (row.id)}
    <li class:active={sel === row.id}>
      <button onclick={() => (sel = row.id)}>
        {row.name}
      </button>
    </li>
  {/each}
</ul>""",
                            ),
                            (
                                id = "react19",
                                label = "React 19",
                                lang = "jsx",
                                code = """function SelectableList() {
  const [items, setItems] = useState(seed);
  const [sel, setSel] = useState(0);

  return (
    <ul>
      {items.map((row) => (
        <li
          key={row.id}
          className={sel === row.id ? "active" : ""}
        >
          <button onClick={() => setSel(row.id)}>
            {row.name}
          </button>
        </li>
      ))}
    </ul>
  );
}""",
                            ),
                            (
                                id = "leptos",
                                label = "Leptos (Rust)",
                                lang = "rust",
                                code = """#[component]
pub fn SelectableList() -> impl IntoView {
    let (items, _) = signal(seed());
    let (sel, set_sel) = signal(0i64);

    view! {
        <ul>
            <For
                each=move || items.get()
                key=|row| row.id
                let:row
            >
                <li class:active=move || {
                    sel.get() == row.id
                }>
                    <button on:click=move |_| {
                        set_sel.set(row.id)
                    }>
                        {row.name}
                    </button>
                </li>
            </For>
        </ul>
    }
}""",
                            ),
                        ],
                        "Therapy.jl (formatted with Fatou)",
                        """@island function SelectableList()
    items, _ = create_signal(seed())
    sel, set_sel = create_signal(Int64(0))
    is_sel = create_selector(sel)

    return Ul(
        For(items; key = r -> r.id) do row
            Li(
                :class => BindClass(
                    is_sel,
                    row.id,
                    "active",
                    "",
                ),
                Button(
                    :on_click =>
                        () -> set_sel(row.id),
                    row.name,
                ),
            )
        end,
    )
end""",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Across reactive lists, Svelte 5 takes the fewest lines because its compiler turns plain variable assignments and template rules (",
                        Code(:class => "db-code", "class:active"),
                        ") into reactive updates automatically. React 19 uses ordinary ",
                        Code(:class => "db-code", ".map()"),
                        " calls, though updating ",
                        Code(:class => "db-code", "sel"),
                        " re-runs the component and compares virtual elements across the list unless rows are memoized separately. Therapy.jl sits closest to SolidJS and Rust's Leptos: Therapy.jl pairs ",
                        Code(:class => "db-code", "create_signal"),
                        ", ",
                        Code(:class => "db-code", "create_selector"),
                        ", and keyed ",
                        Code(:class => "db-code", "For"),
                        " with explicit class bindings (",
                        Code(:class => "db-code", "BindClass"),
                        ") so the compiler can wire page updates ahead of time without a Virtual DOM or a separate live signal for every row. That static design keeps compiled code fast and light on memory, with one clear trade-off: reactive dependencies must be visible at compile time rather than created dynamically inside loops while the page runs.",
                    ),

                    H3(:class => "db-title text-lg pt-2", "The Exact Component Tested in Section 3.2"),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "That same keyed list pattern runs the 10,000-row table benchmark directly below, with no manual DOM calls and no JavaScript build step. Direct ",
                        Code(:class => "db-code", "row.id"),
                        " references inside click handlers compile to one shared listener on the table body, ",
                        Code(:class => "db-code", "BindClass"),
                        " updates the highlighted row class directly, and ",
                        Code(:class => "db-code", "create_selector"),
                        " touches only the previous and newly selected rows in constant time.",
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
                        " file are worth stating openly before looking at the timings in Section 3.2. First, the helper functions that create, update, swap, and remove rows use arrays allocated up front, ",
                        Code(:class => "db-code", "while"),
                        " copy loops, and a small inline random generator instead of higher-level helpers like ",
                        Code(:class => "db-code", "vcat"),
                        " or ",
                        Code(:class => "db-code", "filter"),
                        ", which keeps memory allocations low under ",
                        Code(:class => "db-code", "WasmTarget.jl"),
                        ". Second, Therapy.jl puts the static header buttons directly into ",
                        Code(:class => "db-code", "index.html"),
                        " on the server, whereas the browser-only ",
                        Code(:class => "db-code", "krausest"),
                        " competitors generate that header inside their JavaScript or WebAssembly bundle.",
                    ),
                ),

                # 3.2 Results: Official Keyed Table Speed & Total Browser Memory
                Section(
                    :id => "results-speed",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.2 Results · Official Keyed Table Benchmark"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "Right Behind Hand-Written JavaScript on Official Chrome Tests (1.09x) and Matching Its Memory at 10,000 Rows (13.45 MB)"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "This benchmark measures how quickly each framework builds and edits a large interactive table of 1,000 to 10,000 rows across nine standard operations: creating, replacing, updating, selecting, swapping, removing, appending, and clearing rows. Under the official ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        " ",
                        Code(:class => "db-code", "webdriver-ts"),
                        " runner on Google Chrome 158 (PR #2181, official 2x to 4x throttling and weights), Therapy.jl v0.5.0 scored ",
                        Strong(:class => "text-[var(--text)]", "1.09x"),
                        " weighted frame time (where 1.00x is fastest). That puts Therapy.jl right behind hand-written JavaScript (1.04x) and ahead of SolidJS 1.9 (1.13x), Svelte 5.42 (1.14x), C# NetWasm UI 0.16 (1.15x), Vue 3.5 (1.24x), Rust Leptos 0.7 (1.26x), and React 19.2 (1.41x). Individual frameworks still win specific actions (for instance, Rust Leptos led row selection at 4.7 ms). On bundle size and cold startup for this 10,000-row table, SolidJS (4.5 KB, 38.3 ms) and Svelte 5 (9.7 KB, 41.6 ms) also beat Therapy.jl (10.9 KB, 76.7 ms). Full numbers appear in Table 1.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Once any framework edits a large table, Chrome spends most of the clock time laying out and painting HTML elements, which pulls total frame times close together. Looking only at framework execution time (each framework's own JavaScript or WebAssembly code running before Chrome lays out and draws the page) shows where the designs separate. Across the official suite, Therapy.jl led the entire table at ",
                        Strong(:class => "text-[var(--text)]", "1.14x"),
                        ", ahead of hand-written JavaScript (1.23x), SolidJS (2.01x), C# NetWasm UI (2.18x), Svelte 5 (2.52x), Rust Leptos (3.52x), Vue 3 (3.84x), and React 19 (6.10x). To check whether batched row creation drove that result, our direct comparison at 10,000 rows in Chrome 158 (",
                        Code(:class => "db-code", "benchmarks/run_keyed_cdp.mjs"),
                        ") compared the default batched build with the simpler unbatched build (",
                        Code(:class => "db-code", "--no-batch"),
                        "). Both builds stayed nearly identical in framework execution time (14.08 ms batched compared with 14.21 ms unbatched) and total browser memory (13.45 MB compared with 13.34 MB).",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "Measuring total memory inside the browser tab with ",
                        Code(:class => "db-code", "performance.measureUserAgentSpecificMemory()"),
                        " puts every framework on one fair scale, counting JavaScript objects, Therapy.jl's WasmGC structs, Chrome's shared Blink DOM layout memory, and Rust or C# linear WebAssembly heaps together. At 1,000 rows in the official ",
                        Code(:class => "db-code", "krausest"),
                        " run, Therapy.jl used ",
                        Strong(:class => "text-[var(--text)]", "2.33 MB"),
                        " (1.02x), matching hand-written JavaScript (2.31 MB, 1.00x) and staying below SolidJS (3.15 MB), Leptos (3.19 MB), Svelte 5 (3.33 MB), NetWasm UI (3.47 MB), Vue 3 (4.43 MB), and React 19 (4.89 MB). At 10,000 rows, Blink DOM layout adds roughly 9.4 to 9.6 MB equally to every framework. Even with that shared baseline included, Therapy.jl stayed at ",
                        Strong(:class => "text-[var(--text)]", "13.45 MB"),
                        " (13.34 MB unbatched), matching VanillaJS (13.21 MB) and cutting total tab memory by 32% compared with Leptos (19.73 MB), 35% to 36% compared with SolidJS (20.72 MB) and Svelte 5 (21.10 MB), and 55% to 57% compared with Vue 3 (29.56 MB) and React 19 (31.56 MB). Clearing all 10,000 rows returned Therapy.jl to 1.23 MB (matching VanillaJS at 1.10 MB and SolidJS at 1.29 MB). Part of this saving reflects a design trade-off: Therapy.jl tracks one list signal over plain row structs instead of creating a separate live signal for every row, which is what lets SolidJS, Svelte 5, and Leptos nest stateful child components inside dynamic lists.",
                    ),

                    # Figure 2: Interactive Toggleable Bar Chart
                    Div(
                        Symbol("data-blog-chart") => "1",
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-4",
                        Div(
                            :class => "flex flex-wrap items-center justify-between gap-2 pb-3 border-b border-[var(--hairline)]",
                            Span(:class => "text-xs font-mono font-semibold text-[var(--text)]", "Figure 2 · Official Keyed Table Performance (Chrome 158)"),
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
                                    "Framework Code Time",
                                ),
                                Button(
                                    :type => "button",
                                    Symbol("data-blog-chart-tab") => "mem",
                                    Symbol("data-active") => "false",
                                    Symbol("aria-pressed") => "false",
                                    :class => "db-viz-tab",
                                    "10k Total Memory",
                                ),
                            ),
                        ),
                        render_metric_bars(
                            "frame",
                            "Official krausest weighted geometric mean of total time from click to paint across 9 operations (lower is faster, n = 15, 25 on select).",
                            frame_items,
                            1.50;
                            visible = true,
                        ),
                        render_metric_bars(
                            "cpu",
                            "Official krausest weighted geometric mean of framework execution time excluding Chrome layout and paint (lower is faster).",
                            cpu_items,
                            6.50;
                            visible = false,
                        ),
                        render_metric_bars(
                            "mem",
                            "Total browser tab memory at 10,000 rows in MB (performance.measureUserAgentSpecificMemory: V8 + WasmGC + Blink DOM + linear Wasm).",
                            mem_items,
                            33.0;
                            visible = false,
                            footnote = "All 8 frameworks sit on one total memory scale including ~9.5 MB of shared Blink DOM layout memory and Rust or C# linear WebAssembly heaps.",
                        ),
                        P(
                            :class => "text-xs db-muted pt-2 border-t border-[var(--hairline)] leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Figure 2. Official krausest/js-framework-benchmark results (PR #2181) in Google Chrome 158 (Apple Silicon, official throttling and weights). "),
                            "Hand-written JavaScript (dark ink, 1.04x) appears first alongside Therapy.jl v0.5.0 (cobalt, 1.09x total frame time and 1.14x framework code time), with six peer frameworks in grey. Use the buttons above to switch between total frame time, framework code time (excluding browser layout and paint), and total browser memory at 10,000 rows.",
                        ),
                    ),

                    # Table 1: Official Keyed Table Benchmark Summary
                    Div(
                        :class => "space-y-2.5",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 1. Official Keyed Table Benchmark Summary (Google Chrome 158, Apple Silicon, official webdriver-ts throttling and weights). "),
                            "Rows are sorted by Frame Geo (official weighted geometric mean of total time from click to paint, lower is faster). Framework Geo isolates each framework's own code execution time before Chrome lays out and draws the page. Therapy.jl is highlighted in cobalt, and the lowest value in each column is bold. Create 1k and Create 10k show median ± IQR in milliseconds. 1k Mem (UA) reports official krausest total browser memory after 1,000 rows, and 10k Mem (UA) reports the matching Chrome 158 total browser memory after 10,000 rows (including Blink DOM and Rust or C# linear Wasm). On cold first paint (43_first-paint), SolidJS (38.3 ms), Svelte 5 (41.6 ms), and VanillaJS (49.1 ms) led Therapy.jl (76.7 ms), ahead of Vue 3 (100.3 ms), React 19 (204.0 ms), Leptos (249.5 ms), and NetWasm UI (468.1 ms).",
                        ),
                        Div(
                            :style => "overflow-x:auto;border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;",
                            Table(
                                :style => "width:100%;border-collapse:collapse;font-size:0.78rem;",
                                Thead(
                                    Tr(
                                        :style => "border-bottom:1px solid var(--hairline-strong);text-align:left;",
                                        Th(:style => "padding:0.65rem 0.7rem;font-weight:600;color:var(--text);", "Framework"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Frame Geo"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Framework Geo"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Create 1k (ms)"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Create 10k (ms)"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "1k Mem (UA)"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "10k Mem (UA)"),
                                        Th(:style => "padding:0.65rem 0.7rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Bundle (gz)"),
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
                                                    :style => "padding:0.55rem 0.7rem;white-space:nowrap;",
                                                    Div(
                                                        :style => r.is_therapy ? "font-weight:600;color:var(--accent);" : "font-weight:500;color:var(--text);",
                                                        r.name,
                                                    ),
                                                    Div(:class => "text-[11px] db-muted", r.sub),
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.frame_geo == 1.04 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    "$(fmt2(r.frame_geo))x",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.cpu_geo == 1.14 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    "$(fmt2(r.cpu_geo))x",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (c1k_val == 19.5 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.create1k,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (c10k_val == 207.0 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.create10k,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.mem1k == 2.31 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    "$(fmt2(r.mem1k)) MB",
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.mem10k == 13.21 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.mem10k_str,
                                                ),
                                                Td(
                                                    :style => "padding:0.55rem 0.7rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (xfer_val == 2.5 ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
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

                # 3.3 Results: Island Scaling, Browser Engines & Stress Tests
                Section(
                    :id => "results-loading",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-5",
                    P(:class => "db-eyebrow", "3.3 Results · Island Scaling, Browser Engines & Stress Tests"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "A 3.25 KB Download for One Island, the Exact Scaling Crossover, and Safari Verification"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "This test measures how much data a framework downloads when a long static article page needs interactive islands. Each framework served 40 static HTML sections paired with 1, 3, 5, and 10 distinct counter islands (plus 10 shared instances of one counter) across 15 fresh uncached loads in Chrome 158 with smooth page transitions turned off. Two caveats apply up front. First, a five-line hand-written ",
                        Code(:class => "db-code", "<script>"),
                        " would beat every framework here under 1 KB. Second, a single counter is the best case for Therapy.jl because it skips a shared JavaScript framework runtime, whereas scaling up to multiple distinct islands tests where Astro's shared runtime catches up.",
                    ),
                    P(
                        :class => "db-body text-[15px] leading-relaxed",
                        "On a page with one counter island (Figure 3 and Table 2), Therapy.jl v0.5.0 downloaded ",
                        Strong(:class => "text-[var(--text)]", "3.25 KB"),
                        " compressed (0.79 KB HTML, 0.97 KB shared runtime, 0.96 KB island loader, and 0.53 KB compiled counter). That is 2.9x smaller than Astro 5 with Preact (9.56 KB), 3.1x smaller than Astro 5 with SolidJS (10.09 KB), and 4.8x smaller than Astro 5 with Svelte 5 (15.46 KB). Qwik 1.12 sends 1.49 KB of HTML without startup setup, 3.69 KB of route code, and 18.74 KB of runtime prefetched in the background (23.92 KB total, without blocking initial paint). On a fast local server, all five setups finished initial browser setup within 19 to 25 ms. Therapy.jl led Ready time (19.1 ms), while Astro 5 with Svelte 5 led completing the first click (38.1 ms compared with Therapy.jl at 42.3 ms and Qwik at 106.6 ms while its first click loads the handler).",
                    ),

                    # Figure 3: Stacked Transfer Breakdown (visually distinguishing Qwik background prefetch)
                    Div(
                        :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;padding:1.25rem;",
                        :class => "space-y-4",
                        Div(
                            :class => "flex flex-wrap items-center justify-between gap-2 pb-2 border-b border-[var(--hairline)]",
                            Span(:class => "text-xs font-mono font-semibold text-[var(--text)]", "Figure 3 · Cold Download Size for a Single Island (Compressed KB)"),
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
                            Strong(:class => "text-[var(--text)]", "Figure 3. Total download size for 40 static HTML sections plus one interactive counter (Chrome 158, 15 uncached local loads). "),
                            "Astro embeds its island helper directly inside the HTML file, whereas Therapy.jl loads its 1.93 KB runtime and loader plus 0.53 KB counter separately, so total transfer is the fair comparison. *Qwik 1.12 sends 1.49 KB of HTML without startup setup, 3.69 KB of route code (solid grey), and 18.74 KB of runtime prefetched in the background (hatched), totaling 23.92 KB. Full timing numbers appear in Table 2.",
                        ),
                    ),

                    # Table 2: Single-Island Timing + Transfer Table
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 2. Download Size and Local Load Speed for a Single Island (Chrome 158, 15 uncached runs). "),
                            "Totals are rounded from raw gzip bytes. Ready measures load completion plus initial browser setup, and 1st Click measures time from page load through the first verified counter increment (median ± IQR). Lowest values are bold. *Qwik 1.12 JS + Wasm combines 3.69 KB of route code with 18.74 KB of background prefetch.",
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
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Ready"),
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
                                                    :style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.is_therapy ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"),
                                                    r.ready,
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
                        Strong(:class => "text-[var(--text)]", "Measuring the exact crossover as pages add islands. "),
                        "Because Therapy.jl emits a standalone ",
                        Code(:class => "db-code", ".wasm"),
                        " file and loader for each distinct ",
                        Code(:class => "db-code", "@island"),
                        " type (+1.52 KB compressed per distinct island), Astro 5 with Preact (+0.34 KB) and Astro 5 with SolidJS (+0.36 KB) become smaller once a page has ",
                        Strong(:class => "text-[var(--text)]", "6 to 7 distinct islands"),
                        " (Table 3). Therapy.jl stays smaller than Astro 5 with Svelte 5 (19.14 KB) and Qwik 1.12 (24.36 KB*) through 10 distinct islands. When a page reuses the same ",
                        Code(:class => "db-code", "@island"),
                        " component 10 times (such as 10 interactive cards or counters sharing one definition), Therapy.jl downloads that module once and stays flat at ",
                        Strong(:class => "text-[var(--text)]", "3.31 KB"),
                        " (+0.01 KB per extra instance).",
                    ),

                    # Table 3: Multi-Island Scaling
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 3. Download Scaling Across 1, 3, 5, and 10 Islands (Chrome 158, gzip KB). "),
                            "Distinct islands compile separate components on one page. The 10 shared instances row reuses one Therapy.jl @island definition ten times. Astro + Preact and Astro + SolidJS drop below Therapy.jl between 6 and 7 distinct islands.",
                        ),
                        Div(
                            :style => "overflow-x:auto;border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;",
                            Table(
                                :style => "width:100%;border-collapse:collapse;font-size:0.78rem;",
                                Thead(
                                    Tr(
                                        :style => "border-bottom:1px solid var(--hairline-strong);text-align:left;",
                                        Th(:style => "padding:0.65rem 0.75rem;font-weight:600;color:var(--text);", "Framework"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "1 Island"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "3 Islands"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "5 Islands"),
                                        Th(:style => "padding:0.65rem 0.55rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "10 Islands"),
                                        Th(:style => "padding:0.65rem 0.75rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Per Extra"),
                                    ),
                                ),
                                Tbody(
                                    [
                                        begin
                                            row_bg = r.is_therapy ? "background:color-mix(in srgb, var(--accent) 4%, transparent);" : ""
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
                                                Td(:style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;color:var(--text-2);", r.n1),
                                                Td(:style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;color:var(--text-2);", r.n3),
                                                Td(:style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;color:var(--text-2);", r.n5),
                                                Td(:style => "padding:0.55rem 0.55rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.n10 == "3.31 KB" || r.n10 == "12.61 KB" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.n10),
                                                Td(:style => "padding:0.55rem 0.75rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;color:var(--text-2);", r.delta),
                                            )
                                        end
                                        for r in SSR_SCALING_ROWS
                                    ]...,
                                ),
                            ),
                        ),
                    ),

                    P(
                        :class => "db-body text-[15px] leading-relaxed pt-2",
                        Strong(:class => "text-[var(--text)]", "Running natively on Safari (WebKit 26.5) as well as Chrome. "),
                        "Because WasmGC and ",
                        Code(:class => "db-code", "wasm:js-string"),
                        " are still recent browser features, we also tested five frameworks across both Chromium 158 (V8) and Playwright WebKit 26.5 (Safari's JavaScriptCore engine) over 10 runs per operation (Table 4). All five frameworks passed strict ",
                        Code(:class => "db-code", "<tr>"),
                        " keyed row checks on both engines with zero errors. On Safari, Therapy.jl matched SolidJS and Svelte 5 when creating 1,000 rows (55.5 ms compared with 53.0 ms and 53.5 ms), beat Svelte 5 and Leptos when replacing 1,000 rows (51.5 ms compared with 60.0 ms and 62.0 ms), and finished 10,000 rows in 773.5 ms (ahead of Leptos at 803.0 ms, and 4% to 6% behind VanillaJS at 740.0 ms and SolidJS at 729.0 ms). Headless Firefox did not launch inside our local macOS runner sandbox and remains untested here.",
                    ),

                    # Table 4: Cross-Browser Engine Verification
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 4. WasmGC Verification Across Chromium 158 (V8) and WebKit 26.5 (Safari / JSC), n = 10 medians. "),
                            "All five frameworks passed strict keyed DOM identity checks on both engines. Timings measure time from click to layout inside the page (MessageChannel plus forced layout) so both browser engines follow identical measurement rules.",
                        ),
                        Div(
                            :style => "overflow-x:auto;border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;",
                            Table(
                                :style => "width:100%;border-collapse:collapse;font-size:0.78rem;",
                                Thead(
                                    Tr(
                                        :style => "border-bottom:1px solid var(--hairline-strong);text-align:left;",
                                        Th(:style => "padding:0.65rem 0.7rem;font-weight:600;color:var(--text);", "Framework"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Chrome 1k"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Chrome Repl"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Chrome 10k"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Safari 1k"),
                                        Th(:style => "padding:0.65rem 0.5rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Safari Repl"),
                                        Th(:style => "padding:0.65rem 0.7rem;text-align:right;font-weight:600;color:var(--text);white-space:nowrap;", "Safari 10k"),
                                    ),
                                ),
                                Tbody(
                                    [
                                        begin
                                            row_bg = r.is_therapy ? "background:color-mix(in srgb, var(--accent) 4%, transparent);" : ""
                                            Tr(
                                                :style => "border-top:1px solid var(--hairline);" * row_bg,
                                                Td(
                                                    :style => "padding:0.55rem 0.7rem;white-space:nowrap;" * (r.is_therapy ? "font-weight:600;color:var(--accent);" : "font-weight:500;color:var(--text);"),
                                                    r.name,
                                                ),
                                                Td(:style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.c1k == "22.5 ms" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.c1k),
                                                Td(:style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.cRepl == "19.8 ms" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.cRepl),
                                                Td(:style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.c10k == "196.2 ms" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.c10k),
                                                Td(:style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.w1k == "52.0 ms" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.w1k),
                                                Td(:style => "padding:0.55rem 0.5rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.wRepl == "50.0 ms" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.wRepl),
                                                Td(:style => "padding:0.55rem 0.7rem;text-align:right;font-family:var(--font-mono);white-space:nowrap;" * (r.w10k == "729.0 ms" ? "font-weight:700;color:var(--text);" : "color:var(--text-2);"), r.w10k),
                                            )
                                        end
                                        for r in XB_ROWS
                                    ]...,
                                ),
                            ),
                        ),
                    ),

                    P(
                        :class => "db-body text-[15px] leading-relaxed pt-2",
                        "To see where Therapy.jl's WebAssembly design slows down or hits hard boundaries, we also recorded four targeted stress tests (Table 5, measured earlier in Chromium 149 on the same laptop). Updating 1,000 rows of emoji and non-English text stayed within 4% of hand-written JavaScript, and bundling 32,000 floating-point numbers saved 12.5% in compressed size compared with inline JavaScript numbers (with 3.3 ms slower startup). Shuffling an entire 1,000-row list favored JavaScript and SolidJS, and creating new signals dynamically at runtime remains outside Therapy.jl's model.",
                    ),

                    # Table 5: Targeted Stress Tests
                    Div(
                        :class => "space-y-2.5 pt-1",
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Table 5. Targeted Stress Tests (Chromium 149, 15 runs, medians). "),
                            "Four focused tests checking heavy text updates, large embedded number arrays, shuffling a full table, and reactive graphs built at runtime.",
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
                            Strong(:class => "text-[var(--text)]", "Figure 4. Live 3D WasmMakie.jl plot embedded directly in this post (92.5 KB compressed, 260.1 KB raw). "),
                            "Drag to rotate, scroll to zoom, or move the branching sliders. Under ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.8.1 and ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " v0.3.3, this compiled 3D island dropped 8.4x from its initial ~770 to 805 KB release. A small 50-line JavaScript listener forwards mouse drag and scroll gestures into the island's signals, while all 3D vessel geometry, projection, lighting, and canvas drawing run in compiled Julia with no Three.js and no server.",
                        ),
                    ),

                    P(
                        :class => "db-body text-[15.5px] leading-relaxed pt-2",
                        "Second, ",
                        Strong(:class => "text-[var(--text)]", "Snapshot.jl"),
                        " turns compatible ",
                        Code(:class => "db-code", "Pluto.jl"),
                        " notebooks into native page components. The notebook below uses two slider groups written in Julia and ",
                        Code(:class => "db-code", "WasmMakie.jl"),
                        " so both compile directly for the browser (notebooks that rely on C libraries or unsupported packages such as ",
                        Code(:class => "db-code", "Plots.jl"),
                        ", ",
                        Code(:class => "db-code", "CairoMakie.jl"),
                        ", ",
                        Code(:class => "db-code", "DataFrames.jl"),
                        ", or ",
                        Code(:class => "db-code", "CUDA.jl"),
                        " either show static output or connect to a live ",
                        Code(:class => "db-code", "PlutoSliderServer.jl"),
                        " backend). Notice that this notebook is not trapped inside an iframe: it shares this site's fonts and dark mode, keeps its own inner table of contents, and recomputes its CT physics plots locally whenever you drag a slider. Once ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        " exports the static HTML fragment and its compiled ",
                        Code(:class => "db-code", ".islands/"),
                        " folder, mounting it inside a route takes one call to this site's ",
                        Code(:class => "db-code", "SnapshotNotebook"),
                        " helper:",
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

                    # Figure 5: Live Snapshot.jl Embedded Pluto Notebook
                    Div(
                        :class => "space-y-2.5",
                        Div(
                            :class => "db-notebook-shell",
                            Div(
                                :class => "db-notebook-bar",
                                Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "basissim_ct_physics.jl"),
                                Span(:class => "font-mono text-[11px] db-muted", "Live Pluto Notebook · Snapshot.jl (2 Julia Bond Groups)"),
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
                            Strong(:class => "text-[var(--text)]", "Figure 5. Live Pluto.jl notebook embedded as a native component via Snapshot.jl v0.4.2 (180.3 KB notebook and islands + 74.8 KB shared cached fonts.json = 255.1 KB on a first visit). "),
                            "Moving any slider runs the notebook's Julia physics code locally in your browser. Under ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.8.1, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " v0.3.3, and ",
                            Code(:class => "db-code", "Snapshot.jl"),
                            " v0.4.2 (which subsets and hoists Pluto's WOFF2 fonts into one shared file), the download on a first visit dropped more than 12x from the initial 3.1 MB build (22.3 KB HTML, 67.2 KB and 65.1 KB compiled plot groups, 21.3 KB shim, and 4.3 KB metadata). Because every notebook shares one cached ",
                            Code(:class => "db-code", "fonts.json"),
                            ", adding a second interactive notebook on the ",
                            A(:href => site_href("/software/"), :class => "db-link", "Software showcase"),
                            " (with both a 2D plot and a 3D plot) costs only 208.2 KB extra. Shared WebAssembly module splitting between the two plot groups remains future work.",
                        ),
                    ),

                    P(
                        :class => "db-body text-[14.5px] leading-relaxed pt-1",
                        Strong(:class => "text-[var(--text)]", "What this blog post itself downloads. "),
                        "If you inspect this page in browser DevTools, you will see a clear contrast between the 3.25 KB counter test in Section 3.3 and this showcase article. Because this post embeds the live 3D vessel plot (92.5 KB compressed) and the interactive Pluto notebook (180.3 KB compressed plus the shared 74.8 KB font bundle), it downloads 347.6 KB compressed of scientific plotting assets on a first visit (more than 11x smaller than the initial ~3.9 MB build), on top of the page's styles, fonts, math formatting, and the looping ",
                        Code(:class => "db-code", "play.snapshot.show"),
                        " preview video in Section 4.",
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
                        "To test Therapy.jl under one browser setup, we compared Therapy.jl with frameworks across five common browser approaches. On the official ",
                        Code(:class => "db-code", "krausest/js-framework-benchmark"),
                        " suite, we measured hand-written JavaScript, Virtual DOM frameworks (React 19.2 and Vue 3.5), reactive JavaScript frameworks (SolidJS 1.9 and Svelte 5.42), WebAssembly with linear memory through Rust's Leptos 0.7.0, and C# WebAssembly through NetWasm UI 0.16. The Leptos entry uses the pinned browser build from ",
                        Code(:class => "db-code", "js-framework-benchmark"),
                        ", rather than newer Leptos 0.8+ releases or Leptos ",
                        Code(:class => "db-code", "#[island]"),
                        " server builds. For island scaling, we compared Therapy.jl across 1, 3, 5, and 10 islands with local server builds of Astro 5 (paired with Preact, SolidJS, and Svelte 5) and Qwik 1.12, and verified five keyed frameworks on both Chrome 158 and Safari (WebKit 26.5). We did not test server frameworks such as Next.js, SvelteKit, SolidStart, or Phoenix LiveView, and we did not include minimal low-level libraries (such as ",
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
                        "Three design choices explain the speed and memory results in Section 3. First, Therapy.jl wires reactive updates at compile time and keeps table rows in one flat WebAssembly list, instead of creating separate live signals and click handlers for every row while the page runs. That static design puts Therapy.jl ahead of every tested peer on framework execution time at 1.14x (ahead of VanillaJS at 1.23x, SolidJS at 2.01x, and Svelte 5 at 2.52x in Table 1). Second, WasmGC shares the browser's built-in garbage collector and browser strings directly (",
                        Code(:class => "db-code", "wasm:js-string"),
                        "), keeping total memory inside the browser tab at 2.33 MB for 1,000 rows and 13.45 MB for 10,000 rows (including shared Blink DOM layout memory), right alongside VanillaJS at 13.21 MB. On a page with one island, Therapy.jl also skips a JavaScript framework runtime, shipping 3.25 KB compressed in total and staying flat at 3.31 KB for 10 reused instances (Tables 2 and 3). Third, total frame times stay close across the fastest frameworks (1.04x to 1.15x) because Chrome's layout and painting step takes most of the clock time once any framework updates the page.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where these gains actually matter. "),
                        "Lower total browser memory, less framework execution time, and small island downloads help most in three situations. On pages with large datasets, interactive plots, or older laptops and phones, cutting total tab memory by 32% to 57% at 10,000 rows compared with Leptos, SolidJS, Svelte 5, Vue 3, and React 19 leaves more room for the actual calculation and causes fewer garbage-collection pauses. On article and documentation pages with one to six distinct islands (or any number of reused instances of one island), shipping static HTML plus a few kilobytes of compiled WebAssembly keeps initial downloads tiny. And when a widget runs Julia math (such as a physics model, a 3D plot, or a compatible Pluto notebook), compiling that code to WasmGC runs every slider move locally in the browser instead of paying for a live server and network round trips.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Where these gains do not matter, and where other frameworks won. "),
                        "Our measurements also show clear boundaries. Hand-written JavaScript stayed fastest overall (1.04x compared with 1.09x). SolidJS (4.5 KB, 38.3 ms first paint) and Svelte 5 (9.7 KB, 41.6 ms) beat Therapy.jl (10.9 KB, 76.7 ms) on bundle size and cold startup for the 10,000-row table, and Rust Leptos led row selection (4.7 ms). Astro 5 paired with Svelte 5 led completing the first click on a single counter (38.1 ms compared with 42.3 ms in Table 2). Once a page has 6 to 7 distinct islands, Astro 5 with Preact or SolidJS drops below Therapy.jl in total download size because Therapy.jl emits a separate ",
                        Code(:class => "db-code", ".wasm"),
                        " file for each distinct island (Table 3). On Safari (WebKit 26.5) at 10,000 rows, VanillaJS (740.0 ms) and SolidJS (729.0 ms) finished 4% to 6% ahead of Therapy.jl (773.5 ms, Table 4). When a page shuffles many existing rows at once, hand-written JavaScript (7.52 ms) and SolidJS (7.87 ms) stay slightly ahead of Therapy.jl (8.07 ms, Table 5) because each call from WebAssembly into the browser DOM adds a small fixed cost. On an ordinary page with a simple form or a few buttons, no visitor will notice the difference between 1.04x and 1.14x frame time. Most importantly, synthetic benchmarks do not measure accessible UI libraries, JavaScript integrations, or years of browser bug fixes. Mature JavaScript frameworks have that foundation today, and Therapy.jl is not a replacement for React, Svelte, or SolidJS on general web teams.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "How this fits into scientific computing and Julia. "),
                        "This approach is most useful in a focused niche: researchers, teachers, and engineers who already write simulations, data pipelines, and notebooks in Julia and need to share interactive work on the web. In the past, sharing an interactive Julia tool meant either rebuilding the interface in JavaScript or hosting a live backend server (such as Dash, Streamlit, Shiny, or hosted Pluto) that uses server memory for every visitor. Static WasmGC compilation adds a third path for Julia code that compiles cleanly: interactive figures, embedded Pluto notebooks, and small web apps hosted as plain static files.",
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
                        " uses that static cell graph to extract and compile only the downstream cells that need to recalculate when a visitor moves a slider. With ",
                        Code(:class => "db-code", "Snapshot.jl v0.4.2"),
                        " updated for ",
                        Code(:class => "db-code", "Pluto 1.1+"),
                        " and ",
                        Code(:class => "db-code", "HTTP 2.x"),
                        ", ",
                        Code(:class => "db-code", "Pluto.jl"),
                        ", ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        ", and ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " now resolve together inside one Julia project environment.",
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

                    H3(:class => "db-title text-lg pt-2", "Putting the Whole Stack Together on snapshot.show"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Fast pages and small WebAssembly plots are only half of the story. A full web workflow also needs databases, live sync, and a simple way to publish from GitHub without wiring up deployment scripts by hand. On the server side, Julia already has mature packages built over many years, including ",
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
                        ", and the newer Julia driver ",
                        Code(:class => "db-code", "Postgres.jl"),
                        "), and ",
                        A(
                            :href => "https://github.com/JuliaServices",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "JuliaServices",
                        ),
                        " (for cloud storage and OAuth). To connect those foundations to reactive browser views, ",
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Recollect.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Recollect.jl",
                        ),
                        " (now registered in Julia General) adds typed ",
                        Code(:class => "db-code", "@table"),
                        " schemas, migrations, and live ",
                        Code(:class => "db-code", "@query"),
                        ", ",
                        Code(:class => "db-code", "@mutation"),
                        ", and ",
                        Code(:class => "db-code", "@action"),
                        " functions backed by SQLite or PostgreSQL. Updates push to open browser tabs over WebSockets and decode straight into typed WasmGC structs without JSON parsing.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "To experiment with running ",
                        Code(:class => "db-code", "Therapy.jl"),
                        ", ",
                        Code(:class => "db-code", "Snapshot.jl"),
                        ", ",
                        Code(:class => "db-code", "WasmMakie.jl"),
                        ", and ",
                        Code(:class => "db-code", "Recollect.jl"),
                        " together end to end, we also put together ",
                        A(
                            :href => "https://snapshot.show",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "snapshot.show",
                        ),
                        " as a small publishing playground on Cloudflare. Point it at a public GitHub repository with Pluto notebooks, a ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " site, or a ",
                        Code(:class => "db-code", "Recollect.jl"),
                        " app, and GitHub Actions builds and publishes the interactive page straight to a live URL using GitHub's built-in OpenID Connect (OIDC) login instead of API keys. The host is still an early experiment we are having fun building, and public repositories are free to try if you want to poke around or publish a notebook.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Several live examples on ",
                        A(
                            :href => "https://snapshot.show/examples",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "snapshot.show/examples",
                        ),
                        " show the kinds of experiments we have been testing through this same Julia toolchain. The 24-lesson ",
                        A(
                            :href => "https://dale-black.snapshot.show/snapshot-computational-thinking/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "MIT Computational Thinking (18.S191)",
                        ),
                        " course runs live in the browser with no Julia server behind it. Our lab's ",
                        A(
                            :href => "https://molloilab.snapshot.show/BasisSimulator.jl/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "BasisSimulator.jl",
                        ),
                        " package pairs scientific documentation with interactive CT physics demos. Standalone ",
                        A(
                            :href => "https://dale-black.snapshot.show/snapshot-app-demo/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Therapy.jl websites",
                        ),
                        " and ",
                        A(
                            :href => "https://dale-black.snapshot.show/snapshot-formal-demo/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "lab homepages",
                        ),
                        " deploy through the same pipeline. And the live ",
                        A(
                            :href => "https://snapshot.show/demos/recall",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Recollect.jl task tracker demo",
                        ),
                        " syncs edits live across open browser tabs using a Cloudflare Durable Object backed by SQLite (with custom WebAssembly mutations written by app authors still on the roadmap). Seeing a 24-lesson university course, package docs, small Julia websites, and a synced database toy app all come out of one toolchain is the part of this project that excites me most, even while keeping in mind that ",
                        Code(:class => "db-code", "Therapy.jl"),
                        ", ",
                        Code(:class => "db-code", "Recollect.jl"),
                        ", ",
                        Code(:class => "db-code", "Postgres.jl"),
                        ", and ",
                        Code(:class => "db-code", "snapshot.show"),
                        " are still rough, early, and changing fast.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "Just for fun, and to stress-test ",
                        Code(:class => "db-code", "Therapy.jl"),
                        " and ",
                        Code(:class => "db-code", "WasmTarget.jl"),
                        " on something weirder than tables and notebooks, we also put together a rough prototype browser 3D shooter at ",
                        A(
                            :href => "https://play.snapshot.show/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "play.snapshot.show",
                        ),
                        ". The demo is very much a scrappy toy rather than a finished game, though building it pushed the compiler hard in useful ways: movement, collision checks, bots, and 3D camera math compile from Julia into one WebAssembly file (",
                        Code(:class => "db-code", "playarena.wasm"),
                        ", 92 KB compressed and 563 KB raw) that draws through the browser's graphics interface (WebGPU) alongside basic WebSocket multiplayer rooms.",
                    ),
                    Div(
                        :class => "space-y-2.5 max-w-2xl mx-auto pt-1",
                        Div(
                            :style => "border:1px solid var(--hairline-strong);background:var(--surface);border-radius:0.5rem;overflow:hidden;",
                            Div(
                                :style => "padding:0.48rem 0.9rem;border-bottom:1px solid var(--hairline);background:var(--surface-2);display:flex;justify-content:space-between;align-items:center;gap:0.75rem;",
                                Span(:class => "font-mono text-xs font-medium text-[var(--text)]", "play.snapshot.show"),
                                A(
                                    :href => "https://play.snapshot.show/",
                                    :target => "_blank",
                                    :rel => "noopener noreferrer",
                                    :class => "font-mono text-[11px] db-link no-underline",
                                    "Try prototype ↗",
                                ),
                            ),
                            RawHtml("""<a href="https://play.snapshot.show/" target="_blank" rel="noopener noreferrer" aria-label="Open play.snapshot.show prototype in a new tab" style="display:block;background:#0e0f12;"><video autoplay loop muted playsinline preload="metadata" poster="$(site_href("/demos/play-snapshot.jpg"))" style="display:block;width:100%;aspect-ratio:16/9;object-fit:cover;"><source src="$(site_href("/demos/play-snapshot.mp4"))" type="video/mp4" /></video></a>"""),
                        ),
                        P(
                            :class => "text-xs db-muted leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Side experiment: play.snapshot.show. "),
                            "A rough browser 3D shooter prototype compiled from Julia with ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " and ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " (",
                            Code(:class => "db-code", "playarena.wasm"),
                            ", 92 KB compressed, drawing via WebGPU) and hosted on ",
                            Code(:class => "db-code", "snapshot.show"),
                            ". Click the preview above to poke around in a new tab.",
                        ),
                    ),

                    H3(:class => "db-title text-lg pt-2", "Why Build a Framework in Julia in the Age of Coding Agents?"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "A fair question today is why build a new web framework at all when coding agents can generate React and TypeScript apps in minutes. Part of the answer is simply that building Therapy.jl was fun, and Julia did not have a compiled web framework like this.",
                    ),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "There is also an open question worth testing about coding agents and keeping an entire stack in one language. In a ",
                        A(
                            :href => "https://discourse.julialang.org/t/is-julia-still-as-relevant-in-the-age-of-ai-agents/139889/22?u=dale_james_black",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Julia Discourse post",
                        ),
                        ", Tim Holy noted that AI agents could eventually make Julia more useful rather than less, partly because debugging a codebase written in one language avoids tracing inputs across wrapper layers between a high-level language and C++. Whether a similar advantage holds for scientific web apps, where the simulation, plots, server routes, and browser widgets all live in Julia, is not something these benchmarks test, and that question remains open. Still, being able to trace a bug from physics code to browser widget in one language is a big part of why this experiment felt worth building.",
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
                                "Therapy.jl reloads CSS, routes, components, and cached islands inside one running process. The dev server has mostly been tested on small sites, can still hit edge cases on larger apps, and still needs a restart when package dependencies change in ",
                                Code(:class => "db-code", "Manifest.toml"),
                                ".",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Shared code across distinct islands. "),
                                "Today each distinct ",
                                Code(:class => "db-code", "@island"),
                                " type builds its own standalone ",
                                Code(:class => "db-code", ".wasm"),
                                " file and loader (+1.52 KB compressed per distinct island). Reusing one island 10 times stays flat at 3.31 KB, while Astro 5 with Preact or SolidJS drops below Therapy.jl past 6 to 7 distinct islands (Table 3). Splitting shared WasmGC helpers into one common module can push that crossover much higher, though we have not built or measured that change yet.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Even smaller plotting and table binaries. "),
                                "Upgrading to ",
                                Code(:class => "db-code", "WasmTarget.jl"),
                                " v0.8.1, ",
                                Code(:class => "db-code", "WasmMakie.jl"),
                                " v0.3.3, and ",
                                Code(:class => "db-code", "Snapshot.jl"),
                                " v0.4.2 already cut Figure 4 by 8.4x (from ~770 to 805 KB down to 92.5 KB compressed) and cut Figure 5 by more than 12x (from 3.1 MB down to 180.3 KB plus one shared 74.8 KB ",
                                Code(:class => "db-code", "fonts.json"),
                                "). On Snapshot's own 19-notebook documentation suite, hoisting those subsetted WOFF2 fonts shrank total output from 114 MB to 18 MB (an 84% drop). Even so, the 10,000-row table bundle (10.9 KB) remains larger than SolidJS (4.5 KB) and Svelte 5 (9.7 KB), and notebooks with several plots still include a separate ~65 KB WasmMakie copy per plot group until shared WebAssembly module splitting lands.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Browser events, fallbacks, and reusable UI components. "),
                                "Standard clicks and form inputs compile directly, while richer pointer and wheel gestures (such as the 50-line ",
                                Code(:class => "db-code", "bindOrbit3D"),
                                " helper in Figure 4) still use small JavaScript wrappers. Plain ",
                                Code(:class => "db-code", "<form>"),
                                " fallbacks for older browsers and accessible UI building blocks (dialogs, menus, focus traps) are still missing or early.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Firefox benchmarks, upstream review, and debugging. "),
                                "We have submitted ",
                                A(:href => "https://github.com/krausest/js-framework-benchmark/pull/2181", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "PR #2181"),
                                " to ",
                                Code(:class => "db-code", "krausest/js-framework-benchmark"),
                                " (passing ",
                                Code(:class => "db-code", "rebuild-ci"),
                                ", awaiting maintainer review) and verified both Chrome 158 and Safari (WebKit 26.5). Headless Firefox benchmarks (blocked by our local macOS runner sandbox) and source maps for browser debugging remain open.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "Real-world mileage. "),
                                "Therapy.jl's compiled WasmGC design is still brand new. The framework needs larger apps running in production before its strengths and rough edges are fully understood.",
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
                                Strong(:class => "text-[var(--text)]", "Well-typed Julia only. "),
                                "WasmTarget.jl compiles Julia whose types can be determined at compile time, plus packages that have Julia overlays (such as dense ",
                                Code(:class => "db-code", "LinearAlgebra"),
                                ", ",
                                Code(:class => "db-code", "Statistics"),
                                ", ",
                                Code(:class => "db-code", "SparseArrays"),
                                ", ",
                                Code(:class => "db-code", "ImageFiltering"),
                                ", Julia FFTs, and parts of SciML). Code that relies on runtime ",
                                Code(:class => "db-code", "eval"),
                                ", dynamic dispatch, large dynamic packages (such as ",
                                Code(:class => "db-code", "DataFrames.jl"),
                                "), or C, C++, and Fortran libraries without an overlay (including upstream ",
                                Code(:class => "db-code", "Makie.jl"),
                                ", ",
                                Code(:class => "db-code", "Plots.jl"),
                                ", ",
                                Code(:class => "db-code", "CUDA.jl"),
                                ", SuiteSparse C solvers, and native BLAS or LAPACK routines that do not have a pure-Julia overlay) stays on the server.",
                            ),
                            P(
                                :class => "text-sm db-body leading-relaxed",
                                Strong(:class => "text-[var(--text)]", "WasmGC trade-offs and browser support. "),
                                "Compared with linear WebAssembly (such as Rust or C++), WasmGC currently gives up shared memory across threads for GC objects, direct SIMD vector instructions over GC arrays, zero-copy sharing of GC arrays into WebGL or WebGPU (",
                                Code(:class => "db-code", "WasmTarget.jl v0.8.1"),
                                " adds an optional linear memory exported only when used, so Julia can stage data into linear buffers that WebGPU, WebGL, WebAudio, or Canvas read through zero-copy ",
                                Code(:class => "db-code", "TypedArray"),
                                " views, as used by ",
                                Code(:class => "db-code", "play.snapshot.show"),
                                "), and manual memory cleanup without browser garbage collection. Requiring ",
                                Code(:class => "db-code", "wasm:js-string"),
                                " with no JavaScript fallback also limits support to recent browsers (Chrome 130+, Firefox 134+, and Safari 26.2+, with ",
                                Code(:class => "db-code", "Therapy.jl v0.5.1+"),
                                " adding an automatic ",
                                Code(:class => "db-code", "ArrayBuffer"),
                                " fallback and module caching so Safari 26.2+ works cleanly even without streaming compile options).",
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
                        "Even with those limits, the stack is already practical for scientific dashboards, interactive papers and docs, personal Julia sites, and compatible Pluto notebooks embedded inside larger pages or published straight through ",
                        A(:href => "https://snapshot.show", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "snapshot.show"),
                        ", as long as you are comfortable with young tooling.",
                    ),
                ),

                # 6. Conclusion
                Section(
                    :id => "conclusion",
                    :class => "db-divider pt-10 scroll-mt-24 space-y-4",
                    P(:class => "db-eyebrow", "6. Conclusion"),
                    H2(:class => "db-title text-2xl sm:text-3xl", "An Early Starting Point for Julia Web Apps"),
                    P(
                        :class => "db-body text-[15.5px] leading-relaxed",
                        "WasmGC and built-in JavaScript string helpers remove much of the runtime overhead that kept garbage-collected languages out of lightweight browser interfaces. By pairing static HTML with islands compiled ahead of time, Therapy.jl finishes right behind hand-written JavaScript on the official Chrome 158 table benchmark (1.09x weighted frame time, leading framework execution time at 1.14x), matches VanillaJS on total browser memory at 10,000 rows (13.45 MB compared with 13.21 MB, saving 32% to 57% compared with Leptos, SolidJS, Svelte 5, Vue 3, and React 19), runs cleanly on Safari's WebKit 26.5 engine, and ships a 3.25 KB page for a single island (3.31 KB for 10 reused instances). Those gains come with clear trade-offs: mature JavaScript frameworks still win on bundle size and cold startup for the 10,000-row table, pages with more than 6 to 7 distinct islands, peak Safari speed at 10,000 rows, and ecosystem depth. Paired with ",
                        Code(:class => "db-code", "WasmMakie.jl v0.3.3"),
                        " for 92.5 KB interactive 3D plots, ",
                        Code(:class => "db-code", "Snapshot.jl v0.4.2"),
                        " for live embedded Pluto notebooks, ",
                        Code(:class => "db-code", "Recollect.jl"),
                        " for synced databases, and ",
                        A(:href => "https://snapshot.show", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "snapshot.show"),
                        " for direct GitHub publishing, this registered Julia stack is a practical early starting point for sharing fast interactive work on the web from one language.",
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
                        "Every benchmark fixture, runner script, compliance check, and raw JSON dataset reported in Section 3 is public in the ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/tree/main/benchmarks", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Therapy.jl benchmarks directory"),
                        " and in ",
                        A(:href => "https://github.com/krausest/js-framework-benchmark/pull/2181", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "krausest/js-framework-benchmark PR #2181"),
                        ":",
                    ),
                    code_box(
                        """# 1. Build the keyed benchmark island (default batched and --no-batch comparison)
julia --project=. benchmarks/krausest_island.jl
julia --project=. benchmarks/krausest_island.jl benchmarks/dist/krausest-perrow --no-batch

# 2. Verify strict <tr> keyed DOM identity + run the 480-edit differential fuzzer
node benchmarks/verify_keyed_compliance.mjs benchmarks/dist/krausest
julia --project=. -e 'using Pkg; Pkg.test()'

# 3. Reproduce 10k total browser memory (measureUserAgentSpecificMemory) + unbatched check
node benchmarks/run_keyed_cdp.mjs

# 4. Reproduce 1/3/5/10 island SSR scaling + Chromium/WebKit/Firefox engines
node benchmarks/run_ssr_islands.mjs
node benchmarks/run_cross_browser.mjs""",
                        "bash",
                        "Reproduce locally from GroupTherapyOrg/Therapy.jl",
                    ),
                    P(
                        :class => "db-body text-[14.5px] leading-relaxed",
                        Strong(:class => "text-[var(--text)]", "Benchmark files and raw results on GitHub. "),
                        "Inspect the official submission in ",
                        A(:href => "https://github.com/krausest/js-framework-benchmark/pull/2181", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "krausest/js-framework-benchmark#2181"),
                        ", the island source and benchmark scripts in ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/tree/main/benchmarks", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "benchmarks/"),
                        " (including ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/README.md", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "benchmarks/README.md"),
                        ", ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/krausest_island.jl", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "krausest_island.jl"),
                        ", ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/run_keyed_cdp.mjs", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "run_keyed_cdp.mjs"),
                        ", ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/run_ssr_islands.mjs", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "run_ssr_islands.mjs"),
                        ", and ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/blob/main/benchmarks/run_cross_browser.mjs", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "run_cross_browser.mjs"),
                        "), the raw JSON datasets in ",
                        A(:href => "https://github.com/GroupTherapyOrg/Therapy.jl/tree/main/benchmarks/results", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "benchmarks/results/"),
                        ", and the full tables for each operation rendered live on the ",
                        A(:href => "https://grouptherapyorg.github.io/Therapy.jl/benchmarks/", :target => "_blank", :rel => "noopener noreferrer", :class => "db-link", "Therapy.jl benchmarks page"),
                        ".",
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
                            :href => "https://snapshot.show",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "snapshot.show ↗",
                        ),
                        A(
                            :href => "https://play.snapshot.show/",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "play.snapshot.show ↗",
                        ),
                        A(
                            :href => "https://github.com/krausest/js-framework-benchmark/pull/2181",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "krausest PR #2181 ↗",
                        ),
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Therapy.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "Therapy.jl ↗",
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
                        A(
                            :href => "https://github.com/GroupTherapyOrg/Recollect.jl",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "Recollect.jl ↗",
                        ),
                    ),
                    Div(
                        :style => "border-top:1px solid var(--hairline);padding-top:1.25rem;margin-top:0.5rem;",
                        :class => "space-y-4",
                        P(
                            :class => "text-sm db-body leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Versions at time of publication (December 9, 2026). "),
                            "The primary benchmark suites in Tables 1 through 4 were recorded on ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " v0.5.0 (",
                            Code(:class => "db-code", "2931c56"),
                            ") and ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.8.0. This site and the live interactive demos in Figures 4 and 5 build from the Julia General registry using ",
                            Code(:class => "db-code", "Therapy.jl"),
                            " v0.5.3, ",
                            Code(:class => "db-code", "WasmTarget.jl"),
                            " v0.8.1, ",
                            Code(:class => "db-code", "WasmMakie.jl"),
                            " v0.3.3, ",
                            Code(:class => "db-code", "Snapshot.jl"),
                            " v0.4.2, ",
                            Code(:class => "db-code", "Recollect.jl"),
                            " v0.1.1, Julia 1.12.7, and Binaryen (",
                            Code(:class => "db-code", "wasm-opt"),
                            ") 130. Primary measurements ran on Apple Silicon macOS in Google Chrome 158.0.8127.108 (V8) and Playwright WebKit 26.5 (JavaScriptCore), compared with official ",
                            Code(:class => "db-code", "krausest/js-framework-benchmark"),
                            " builds of vanillajs, SolidJS 1.9, Svelte 5.42, NetWasm UI 0.16, Vue 3.5, Leptos 0.7 (CSR), and React 19.2 (Hooks), plus local server builds of Astro 5 (Preact, SolidJS, Svelte 5) and Qwik 1.12 checked into ",
                            Code(:class => "db-code", "Therapy.jl/benchmarks/"),
                            ". The four stress tests in Table 5 were recorded earlier on the same machine in Chromium 149.0.7827.55.",
                        ),
                        P(
                            :class => "text-sm db-body leading-relaxed",
                            Strong(:class => "text-[var(--text)]", "Use of AI tools and demo disclaimer. "),
                            "AI coding tools helped with much of the software, benchmark scripts, and writing for this post. I guided the design, ran the benchmarks, and checked the main results and demos, though as a fast-moving solo project there could still be small bugs or details I missed, and corrections or pull requests are always welcome. AI tools also helped put together the illustrative toy notebooks and interactive demo figures shown in this post and across the site (such as the embedded CT physics notebook and 3D branching vessel visualization). Those demos are simplified examples meant for interactive visualization and software illustration, and were not verified with the rigor of a research study or clinical tool.",
                        ),
                    ),
                ),

                RawHtml(CHART_TOGGLE_JS),
            ),
        )
    end
end
