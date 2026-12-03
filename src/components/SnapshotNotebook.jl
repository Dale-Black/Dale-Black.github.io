# SnapshotNotebook.jl: Inline component for mounting Snapshot.jl Pluto notebook fragments
# directly inside Therapy.jl routes (works with released Therapy v0.4.0+ without iframes).

function SnapshotNotebook(
    fragment_path::AbstractString;
    assets_base::AbstractString = "/notebooks-static",
    class::AbstractString = "",
    placeholder::AbstractString = "__PI_ASSETS_BASE__",
)
    slug = replace(basename(String(fragment_path)), ".fragment.html" => "", ".html" => "")
    wrapper_class = isempty(strip(class)) ?
        "therapy-snapshot-notebook w-full" :
        "therapy-snapshot-notebook w-full $(strip(class))"

    if !isfile(fragment_path)
        return Div(
            :class => wrapper_class,
            Symbol("data-snapshot-notebook") => slug,
            Symbol("data-snapshot-missing") => "true",
            P(
                :class => "text-sm db-muted p-4 border border-[var(--hairline)] rounded-lg",
                "Snapshot notebook export pending (",
                Code(:class => "db-code", basename(String(fragment_path))),
                "). Run ",
                Code(:class => "db-code", "export_notebooks.jl"),
                " to generate it.",
            ),
        )
    end

    raw_html = read(fragment_path, String)
    clean_base = rstrip(String(assets_base), '/')
    rewritten = replace(raw_html, placeholder => clean_base)

    return Div(
        :class => wrapper_class,
        Symbol("data-snapshot-notebook") => slug,
        RawHtml(rewritten),
    )
end
