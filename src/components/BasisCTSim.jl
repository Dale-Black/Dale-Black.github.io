# BasisCTSim.jl: Interactive Polychromatic CT Simulator @island.
# Pure-Julia WasmMakie 2-panel Figure compiled to WasmGC + Canvas2D,
# bleeding directly into the page paper via transparent canvas rendering.

import WasmMakie as WM
using WasmMakie: heatmap!

function _smooth_mask(d::Float64, edge::Float64)::Float64
    # Smooth anti-aliased transition across anatomical boundary
    t = clamp((1.0 - d) / edge + 0.5, 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)
end

function _ct_phantom_hu(x::Float64, y::Float64, kev::Float64)::Float64
    # Anthropomorphic cardiac thorax phantom in [-1, 1]^2 with smooth edges
    rt = (x * x) / (0.88 * 0.88) + (y * y) / (0.70 * 0.70)
    body_w = _smooth_mask(rt, 0.055)
    if body_w <= 0.001
        return -1000.0
    end

    # Subcutaneous adipose rim -> soft tissue interior
    rt_in = (x * x) / (0.81 * 0.81) + (y * y) / (0.63 * 0.63)
    in_w = _smooth_mask(rt_in, 0.055)
    hu = -85.0 * (1.0 - in_w) + 28.0 * in_w

    # Bilateral lung fields (-780 HU) with subtle vascular markings
    rl1 = ((x + 0.36) * (x + 0.36)) / (0.28 * 0.28) + ((y - 0.02) * (y - 0.02)) / (0.39 * 0.39)
    rl2 = ((x - 0.37) * (x - 0.37)) / (0.27 * 0.27) + ((y - 0.02) * (y - 0.02)) / (0.39 * 0.39)
    lw = max(_smooth_mask(rl1, 0.08), _smooth_mask(rl2, 0.08))
    if lw > 0.001
        vessel_tex = 48.0 * exp(-((x + 0.28)^2 + (y + 0.02)^2) / 0.006) +
                     45.0 * exp(-((x - 0.29)^2 + (y + 0.01)^2) / 0.006)
        hu = hu * (1.0 - lw) + (-785.0 + vessel_tex) * lw
    end

    e_ratio = 70.0 / kev
    bone_scale = 0.28 + 0.72 * (e_ratio * e_ratio * e_ratio)
    iodine_scale = 0.18 + 0.82 * (e_ratio * e_ratio * e_ratio)

    # Thoracic vertebral body + spinal canal + posterior process
    rsp = (x * x) / (0.14 * 0.14) + ((y + 0.42) * (y + 0.42)) / (0.105 * 0.105)
    sp_w = _smooth_mask(rsp, 0.10)
    if sp_w > 0.001
        rcanal = (x * x + (y + 0.45)^2) / (0.048 * 0.048)
        canal_w = _smooth_mask(rcanal, 0.18)
        spine_hu = 740.0 * bone_scale * (1.0 - canal_w) + 24.0 * canal_w
        hu = hu * (1.0 - sp_w) + spine_hu * sp_w
    end

    # Symmetric rib arc cross-sections around thorax wall
    r_ang = atan(y / 0.70, x / 0.88)
    r_shell = abs(sqrt((x / 0.815)^2 + (y / 0.635)^2) - 1.0)
    if r_shell < 0.032 && abs(sin(5.0 * r_ang)) > 0.76 && y < 0.42
        rib_w = _smooth_mask(r_shell / 0.032, 0.35)
        hu = max(hu, 660.0 * bone_scale * rib_w)
    end

    # Descending thoracic aorta (iodine-enhanced)
    raorta = ((x + 0.11)^2 + (y + 0.26)^2) / (0.068 * 0.068)
    ao_w = _smooth_mask(raorta, 0.14)
    if ao_w > 0.001
        hu = hu * (1.0 - ao_w) + (320.0 * iodine_scale) * ao_w
    end

    # Cardiac silhouette (myocardium + iodine-enhanced LV & RV cavities)
    hx = (x - 0.05) / 0.29
    hy = (y - 0.13) / 0.26
    rh = hx * hx + hy * hy
    hw = _smooth_mask(rh, 0.09)
    if hw > 0.001
        card_hu = 58.0
        # Left ventricular blood pool
        rlv = ((x - 0.11)^2 + (y - 0.10)^2) / (0.125 * 0.125)
        lv_w = _smooth_mask(rlv, 0.12)
        # Right ventricular blood pool
        rrv = ((x + 0.07)^2 + (y - 0.19)^2) / (0.105 * 0.105)
        rv_w = _smooth_mask(rrv, 0.14)
        pool_w = max(lv_w, 0.78 * rv_w)
        card_hu = card_hu * (1.0 - pool_w) + (350.0 * iodine_scale) * pool_w
        hu = hu * (1.0 - hw) + card_hu * hw
    end

    # Coronary artery calcified plaques (anterior LAD & lateral LCx)
    rc1 = ((x - 0.21)^2 + (y - 0.29)^2) / (0.044 * 0.044)
    c1_w = _smooth_mask(rc1, 0.22)
    if c1_w > 0.001
        hu = hu * (1.0 - c1_w) + (680.0 * bone_scale) * c1_w
    end

    rc2 = ((x + 0.16)^2 + (y - 0.25)^2) / (0.032 * 0.032)
    c2_w = _smooth_mask(rc2, 0.25)
    if c2_w > 0.001
        hu = hu * (1.0 - c2_w) + (520.0 * bone_scale) * c2_w
    end

    return -1000.0 * (1.0 - body_w) + hu * body_w
end

function _build_basis_ct_sim(kev_i::Int64, dose_pct::Int64, bhc_on::Int64)
    kev = Float64(kev_i)
    dose = Float64(dose_pct) / 100.0
    ink = (0.45, 0.47, 0.51, 1.0)
    spine_c = (0.45, 0.47, 0.51, 0.32)

    fig = WM.Figure(
        size = (760.0, 440.0),
        backgroundcolor = :transparent,
        figure_padding = 10.0,
        colgap = 18.0,
    )

    # Left panel: Raw X-ray projection data (sinogram)
    ax_sino = WM.Axis(
        fig[1, 1];
        title = "X-Ray Projections",
        xlabel = "Scan angle (deg)",
        ylabel = "Detector position",
        backgroundcolor = :transparent,
        textcolor = ink,
        xticklabelcolor = ink,
        yticklabelcolor = ink,
        xtickcolor = spine_c,
        ytickcolor = spine_c,
        topspinevisible = false,
        rightspinevisible = false,
        bottomspinecolor = spine_c,
        leftspinecolor = spine_c,
        xgridvisible = false,
        ygridvisible = false,
    )

    na = Int64(56)
    nu = Int64(52)
    a_edges = Vector{Float64}(undef, na + Int64(1))
    ia = Int64(0)
    while ia <= na
        a_edges[ia + Int64(1)] = Float64(ia) / Float64(na) * 180.0
        ia = ia + Int64(1)
    end
    u_edges = Vector{Float64}(undef, nu + Int64(1))
    iu = Int64(0)
    while iu <= nu
        u_edges[iu + Int64(1)] = -1.0 + 2.0 * Float64(iu) / Float64(nu)
        iu = iu + Int64(1)
    end

    sino = Vector{Float64}(undef, na * nu)
    nsamp = Int64(28)
    ds = 2.0 / Float64(nsamp)
    mu_w = 0.192 * (0.72 + 0.28 * (70.0 / kev))
    iu = Int64(0)
    while iu < nu
        u = -1.0 + (Float64(iu) + 0.5) * 2.0 / Float64(nu)
        ia = Int64(0)
        while ia < na
            th = (Float64(ia) + 0.5) / Float64(na) * 3.141592653589793
            ct = cos(th)
            st = sin(th)
            acc = 0.0
            k = Int64(0)
            while k < nsamp
                s = -1.0 + (Float64(k) + 0.5) * ds
                x = u * ct - s * st
                y = u * st + s * ct
                hu = _ct_phantom_hu(x, y, kev)
                mu = max(0.0, mu_w * (1.0 + hu / 1000.0))
                acc = acc + mu * ds * 14.0
                k = k + Int64(1)
            end
            if bhc_on == Int64(0)
                acc = acc - 0.044 * acc * acc
            end
            sino[ia + Int64(1) + iu * na] = acc
            ia = ia + Int64(1)
        end
        iu = iu + Int64(1)
    end

    heatmap!(ax_sino, a_edges, u_edges, sino, na, nu; colormap = :magma)

    # Right panel: Reconstructed CT slice
    mode_lbl = bhc_on == Int64(1) ? "Corrected CT" : "Raw CT"
    ax_ct = WM.Axis(
        fig[1, 2];
        title = "$(mode_lbl) · $(kev_i) keV",
        aspect = WM.DataAspect(),
        backgroundcolor = :transparent,
        textcolor = ink,
        topspinecolor = spine_c,
        bottomspinecolor = spine_c,
        leftspinecolor = spine_c,
        rightspinecolor = spine_c,
    )
    WM.hidedecorations!(ax_ct)

    nx = Int64(72)
    ny = Int64(72)
    xe = Vector{Float64}(undef, nx + Int64(1))
    ye = Vector{Float64}(undef, ny + Int64(1))
    i = Int64(0)
    while i <= nx
        v = -16.0 + 32.0 * Float64(i) / Float64(nx)
        xe[i + Int64(1)] = v
        ye[i + Int64(1)] = v
        i = i + Int64(1)
    end

    noise_sigma = 16.0 / sqrt(max(0.12, dose))
    seed = UInt64(918273645)
    img = Vector{Float64}(undef, nx * ny)

    iy = Int64(0)
    while iy < ny
        y = -1.0 + (Float64(iy) + 0.5) * 2.0 / Float64(ny)
        ix = Int64(0)
        while ix < nx
            x = -1.0 + (Float64(ix) + 0.5) * 2.0 / Float64(nx)
            hu = _ct_phantom_hu(x, y, kev)

            if bhc_on == Int64(0)
                rt = (x * x) / (0.88 * 0.88) + (y * y) / (0.70 * 0.70)
                if rt < 1.0
                    hu = hu - 88.0 * (1.0 - rt)
                    dist_line = abs(0.71 * x - 0.21 * (y + 0.42)) / 0.74
                    if y > -0.40 && y < 0.29 && dist_line < 0.075
                        hu = hu - 135.0 * (1.0 - dist_line / 0.075)
                    end
                end
            end

            seed = seed * UInt64(6364136223846793005) + UInt64(1442695040888963407)
            u1 = Float64(seed >> 33) / 2147483648.0
            seed = seed * UInt64(6364136223846793005) + UInt64(1442695040888963407)
            u2 = Float64(seed >> 33) / 2147483648.0
            g = (u1 + u2 - 1.0) * 1.732
            val = clamp(hu + noise_sigma * g, -380.0, 960.0)
            img[ix + Int64(1) + iy * nx] = val
            ix = ix + Int64(1)
        end
        iy = iy + Int64(1)
    end

    hm_ct = heatmap!(ax_ct, xe, ye, img, nx, ny; colormap = :grays, colorrange = (-380.0, 960.0))
    WM.Colorbar(fig[1, 3], hm_ct; label = "HU", ticklabelcolor = ink, tickcolor = spine_c, spinecolor = spine_c)
    return fig
end

@island hydrate = :eager function BasisCTSim()
    kev_i, set_kev_i = create_signal(Int64(70))
    dose_pct, set_dose_pct = create_signal(Int64(80))
    bhc_on, set_bhc_on = create_signal(Int64(1))

    create_effect(
        () -> begin
            ctx = WM.WasmCtx()
            WM.clear_rect(ctx, 0.0, 0.0, 760.0, 440.0)
            fig = _build_basis_ct_sim(kev_i(), dose_pct(), bhc_on())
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
                "flex flex-wrap items-center justify-between gap-x-5 gap-y-2 pt-3 mt-1 border-t border-[var(--hairline)]",
            Div(
                :class => "flex flex-wrap items-center gap-4",
                Div(
                    :class => "flex items-center gap-2",
                    Span(:class => "text-[11px] font-mono db-muted", "energy keV"),
                    Input(
                        :type => "range",
                        :min => "45",
                        :max => "120",
                        :step => "5",
                        :value => "70",
                        :on_input => set_kev_i,
                        :class => "db-range w-24",
                        Symbol("aria-label") => "X-ray energy in keV",
                    ),
                    Span(
                        :class => "text-xs font-mono tabular-nums text-[var(--text)] min-w-[3ch] text-right",
                        kev_i,
                    ),
                ),
                Div(
                    :class => "flex items-center gap-2",
                    Span(:class => "text-[11px] font-mono db-muted", "dose %"),
                    Input(
                        :type => "range",
                        :min => "15",
                        :max => "100",
                        :step => "5",
                        :value => "80",
                        :on_input => set_dose_pct,
                        :class => "db-range w-20",
                        Symbol("aria-label") => "Relative CT radiation dose percentage",
                    ),
                    Span(
                        :class => "text-xs font-mono tabular-nums text-[var(--text)] min-w-[3ch] text-right",
                        dose_pct,
                    ),
                ),
            ),
            Div(
                :class => "flex items-center gap-1.5",
                Button(
                    :type => "button",
                    :on_click => () -> set_bhc_on(Int64(1)),
                    :class => "db-btn-sm font-mono",
                    "Corrected",
                ),
                Button(
                    :type => "button",
                    :on_click => () -> set_bhc_on(Int64(0)),
                    :class => "db-btn-sm font-mono",
                    "Raw Scan",
                ),
            ),
        ),
    )
end
