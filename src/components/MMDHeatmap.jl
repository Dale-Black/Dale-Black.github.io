# MMDHeatmap.jl: Interactive Multi-Material Decomposition (MMD) Heatmap @island.
# Pure-Julia WasmMakie 2-panel Figure compiled to WasmGC + Canvas2D,
# bleeding seamlessly into the page paper via transparent canvas rendering.

import WasmMakie as WM
using WasmMakie: heatmap!, lines!, vlines!

function _mmd_cmap(basis_idx::Int64)::WM.ColormapSpec
    if basis_idx == Int64(2)
        return WM.to_colormap_spec(:viridis)
    elseif basis_idx == Int64(3)
        return WM.to_colormap_spec(:magma)
    elseif basis_idx == Int64(4)
        return WM.to_colormap_spec(:coolwarm)
    end
    return WM.to_colormap_spec(:inferno)
end

function _mu_water(e::Float64)::Float64
    return 0.165 + 38.0 / (e * e * 0.12 + 45.0) + 1800.0 / (e * e * e)
end

function _mu_lipid(e::Float64)::Float64
    return 0.155 + 22.0 / (e * e * 0.12 + 55.0) + 900.0 / (e * e * e)
end

function _mu_calcium(e::Float64)::Float64
    return 0.18 + 95000.0 / (e * e * e)
end

function _mu_iodine(e::Float64)::Float64
    base = 0.22 + 125000.0 / (e * e * e)
    if e >= 33.2
        return base + 420000.0 / (e * e * e)
    end
    return base * 0.34
end

function _build_mmd_heatmap(basis_idx::Int64, pcct_mode::Int64, thresh_kev::Int64)
    cmap = _mmd_cmap(basis_idx)
    ink = (0.45, 0.47, 0.51, 1.0)
    spine_c = (0.45, 0.47, 0.51, 0.32)
    grid_c = (0.45, 0.47, 0.51, 0.13)

    fig = WM.Figure(
        size = (760.0, 440.0),
        backgroundcolor = :transparent,
        figure_padding = 10.0,
        colgap = 16.0,
    )

    basis_title = if basis_idx == Int64(1)
        "Calcium Map"
    elseif basis_idx == Int64(2)
        "Iodine Dye Map"
    elseif basis_idx == Int64(3)
        "Fatty Plaque Map"
    else
        "Estimation Error"
    end

    ax_hm = WM.Axis(
        fig[1, 1];
        title = basis_title,
        aspect = WM.DataAspect(),
        backgroundcolor = :transparent,
        textcolor = ink,
        topspinecolor = spine_c,
        bottomspinecolor = spine_c,
        leftspinecolor = spine_c,
        rightspinecolor = spine_c,
    )
    WM.hidedecorations!(ax_hm)

    nx = Int64(68)
    ny = Int64(68)
    xe = Vector{Float64}(undef, nx + Int64(1))
    ye = Vector{Float64}(undef, ny + Int64(1))
    k = Int64(0)
    while k <= nx
        v = -4.0 + 8.0 * Float64(k) / Float64(nx)
        xe[k + Int64(1)] = v
        ye[k + Int64(1)] = v
        k = k + Int64(1)
    end

    crosstalk = pcct_mode == Int64(1) ? 0.035 : 0.22
    noise_amp = pcct_mode == Int64(1) ? 0.020 : 0.080
    th_pen = abs(Float64(thresh_kev) - 62.0) / 140.0
    noise_amp = noise_amp * (1.0 + th_pen)

    seed = UInt64(135792468)
    vals = Vector{Float64}(undef, nx * ny)

    iy = Int64(0)
    while iy < ny
        y = -4.0 + (Float64(iy) + 0.5) * 8.0 / Float64(ny)
        ix = Int64(0)
        while ix < nx
            x = -4.0 + (Float64(ix) + 0.5) * 8.0 / Float64(nx)
            r = sqrt(x * x + y * y)
            ang = atan(y, x)

            # Eccentric iodine-filled arterial lumen
            rlum = sqrt((x - 0.52) * (x - 0.52) + (y + 0.14) * (y + 0.14))
            f_iod = exp(-max(0.0, rlum - 1.12)^2 / 0.08)
            if rlum > 1.70
                f_iod = 0.0
            end

            # Crescentic calcified plaque arc along upper-left arterial wall
            d_ca1 = ((r - 2.02) / 0.36)^2 + ((ang - 2.22) / 0.68)^2
            d_ca2 = ((x - 1.42) / 0.38)^2 + ((y - 1.32) / 0.38)^2
            f_ca = min(1.0, 0.94 * exp(-d_ca1) + 0.72 * exp(-d_ca2))

            # Vulnerable lipid-rich necrotic core along lower-left wall
            d_lip = ((x + 1.24) / 0.92)^2 + ((y + 0.94) / 0.68)^2
            f_lip = 0.90 * exp(-d_lip) * (1.0 - 0.78 * f_iod)

            seed = seed * UInt64(6364136223846793005) + UInt64(1442695040888963407)
            u1 = Float64(seed >> 33) / 2147483648.0
            seed = seed * UInt64(6364136223846793005) + UInt64(1442695040888963407)
            u2 = Float64(seed >> 33) / 2147483648.0
            nval = (u1 + u2 - 1.0) * noise_amp

            out = if basis_idx == Int64(1)
                clamp(f_ca + crosstalk * 0.45 * f_iod + nval, 0.0, 1.0)
            elseif basis_idx == Int64(2)
                clamp(f_iod + crosstalk * 0.42 * f_ca + nval, 0.0, 1.0)
            elseif basis_idx == Int64(3)
                clamp(f_lip - crosstalk * 0.15 * f_ca + nval, 0.0, 1.0)
            else
                crosstalk * (f_ca - f_iod) * 0.8 + 1.6 * nval
            end

            vals[ix + Int64(1) + iy * nx] = out
            ix = ix + Int64(1)
        end
        iy = iy + Int64(1)
    end

    cr = basis_idx == Int64(4) ? (-0.35, 0.35) : (0.0, 1.0)
    hm = heatmap!(ax_hm, xe, ye, vals, nx, ny; colormap = cmap, colorrange = cr)
    WM.Colorbar(fig[1, 2], hm; label = basis_idx == Int64(4) ? "Error" : "Share", ticklabelcolor = ink, tickcolor = spine_c, spinecolor = spine_c)

    # Right panel: X-ray absorption curves & detector energy thresholds
    mode_tag = pcct_mode == Int64(1) ? "Photon-Counting" : "Dual-Energy"
    ax_sp = WM.Axis(
        fig[1, 3];
        title = "X-Ray Absorption · $(mode_tag)",
        xlabel = "X-ray energy (keV)",
        ylabel = "Relative absorption (log)",
        backgroundcolor = :transparent,
        textcolor = ink,
        xticklabelcolor = ink,
        yticklabelcolor = ink,
        xtickcolor = spine_c,
        ytickcolor = spine_c,
        xgridcolor = grid_c,
        ygridcolor = grid_c,
        topspinevisible = false,
        rightspinevisible = false,
        bottomspinecolor = spine_c,
        leftspinecolor = spine_c,
    )

    ne = Int64(95)
    es = Vector{Float64}(undef, ne)
    y_iod = Vector{Float64}(undef, ne)
    y_ca = Vector{Float64}(undef, ne)
    y_w = Vector{Float64}(undef, ne)
    y_lip = Vector{Float64}(undef, ne)
    ie = Int64(1)
    while ie <= ne
        e = 25.0 + 115.0 * Float64(ie - Int64(1)) / Float64(ne - Int64(1))
        es[ie] = e
        y_iod[ie] = log10(_mu_iodine(e))
        y_ca[ie] = log10(_mu_calcium(e))
        y_w[ie] = log10(_mu_water(e))
        y_lip[ie] = log10(_mu_lipid(e))
        ie = ie + Int64(1)
    end

    lines!(ax_sp, es, y_iod; color = (0.18, 0.36, 0.78, 1.0), linewidth = 2.2, label = "Iodine")
    lines!(ax_sp, es, y_ca; color = (0.78, 0.24, 0.22, 1.0), linewidth = 2.2, label = "Calcium")
    lines!(ax_sp, es, y_w; color = (0.38, 0.56, 0.44, 1.0), linewidth = 1.8, label = "Water")
    lines!(ax_sp, es, y_lip; color = (0.64, 0.52, 0.32, 1.0), linewidth = 1.8, label = "Fat")

    th = Float64(thresh_kev)
    if pcct_mode == Int64(1)
        vlines!(ax_sp, [33.2, th, min(125.0, th + 26.0)]; color = (0.45, 0.47, 0.51, 0.55), linestyle = :dash)
    else
        vlines!(ax_sp, [th]; color = (0.45, 0.47, 0.51, 0.65), linestyle = :dash)
    end
    WM.axislegend(ax_sp; position = :rt, framevisible = false, backgroundcolor = :transparent)

    return fig
end

@island hydrate = :eager function MMDHeatmap()
    basis_idx, set_basis_idx = create_signal(Int64(1))
    pcct_mode, set_pcct_mode = create_signal(Int64(1))
    thresh_kev, set_thresh_kev = create_signal(Int64(62))

    create_effect(
        () -> begin
            ctx = WM.WasmCtx()
            WM.clear_rect(ctx, 0.0, 0.0, 760.0, 440.0)
            fig = _build_mmd_heatmap(basis_idx(), pcct_mode(), thresh_kev())
            WM.render!(fig, ctx)
        end,
    )

    return Div(
        :class => "w-full",
        Div(
            :class => "relative w-full",
            Canvas(
                :width => 760,
                :height => 440,
                :style => "display:block;width:100%;height:auto;",
            ),
        ),
        Div(
            :class =>
                "flex flex-wrap items-center justify-between gap-x-4 gap-y-2 pt-3 mt-1 border-t border-[var(--hairline)]",
            Div(
                :class => "flex flex-wrap items-center gap-1.5",
                Button(
                    :type => "button",
                    :on_click => () -> set_basis_idx(Int64(1)),
                    :class => "db-btn-sm font-mono",
                    "Calcium",
                ),
                Button(
                    :type => "button",
                    :on_click => () -> set_basis_idx(Int64(2)),
                    :class => "db-btn-sm font-mono",
                    "Iodine",
                ),
                Button(
                    :type => "button",
                    :on_click => () -> set_basis_idx(Int64(3)),
                    :class => "db-btn-sm font-mono",
                    "Fat",
                ),
                Button(
                    :type => "button",
                    :on_click => () -> set_basis_idx(Int64(4)),
                    :class => "db-btn-sm font-mono",
                    "Error",
                ),
            ),
            Div(
                :class => "flex flex-wrap items-center gap-3",
                Div(
                    :class => "flex items-center gap-2",
                    Span(:class => "text-[11px] font-mono db-muted", "cutoff keV"),
                    Input(
                        :type => "range",
                        :min => "40",
                        :max => "95",
                        :step => "2",
                        :value => "62",
                        :on_input => set_thresh_kev,
                        :class => "db-range w-20",
                        Symbol("aria-label") => "Detector energy cutoff in keV",
                    ),
                    Span(
                        :class => "text-xs font-mono tabular-nums text-[var(--text)] min-w-[3ch] text-right",
                        thresh_kev,
                    ),
                ),
                Button(
                    :type => "button",
                    :on_click => () -> set_pcct_mode(Int64(1) - pcct_mode()),
                    :class => "db-btn-sm font-mono",
                    "Switch Scanner",
                ),
            ),
        ),
    )
end
