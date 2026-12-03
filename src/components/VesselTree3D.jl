# VesselTree3D.jl: Interactive 3D Coronary Vascular Tree @island.
# Pure-Julia WasmMakie Axis3 with Blinn-Phong shaded 3D cylindrical arterial tubes
# wrapping an anatomical left-ventricular myocardial surface, bleeding directly into paper.

import WasmMakie as WM
using WasmMakie: mesh!, lines!, scatter!, wireframe!

function _lv_surface_radius(z::Float64)::Float64
    # Anatomical prolate left-ventricular profile: fuller near base, tapered at apex (z = -1.40)
    t = clamp((z + 1.40) / 2.75, 0.0, 1.0)
    base_shape = sqrt(max(0.0, 1.0 - ((z - 0.02) / 1.42)^2))
    apex_taper = 0.72 + 0.34 * sqrt(t)
    return 0.98 * base_shape * apex_taper
end

function _project_to_heart(x::Float64, y::Float64, z::Float64, wall_scale::Float64)
    zc = clamp(z, -1.36, 1.32)
    r_target = max(0.08, _lv_surface_radius(zc) * wall_scale)
    r_xy = sqrt(x * x + y * y)
    if r_xy < 1.0e-5
        return (x, y, zc)
    end
    blend = 0.78
    s = (1.0 - blend) + blend * (r_target / r_xy)
    return (x * s, y * s, zc)
end

function _append_tube_ring!(
    vx::Vector{Float64},
    vy::Vector{Float64},
    vz::Vector{Float64},
    vc::Vector{Float64},
    cx::Float64,
    cy::Float64,
    cz::Float64,
    tx::Float64,
    ty::Float64,
    tz::Float64,
    rad::Float64,
    pres::Float64,
    nsides::Int64,
)
    # Construct orthonormal frame (e1, e2) perpendicular to tangent (tx, ty, tz)
    tn = sqrt(tx * tx + ty * ty + tz * tz)
    if tn < 1.0e-7
        tx = 0.0; ty = 0.0; tz = 1.0
    else
        tx = tx / tn; ty = ty / tn; tz = tz / tn
    end
    # Pick reference vector not parallel to tangent
    rx = abs(tz) < 0.85 ? 0.0 : 1.0
    ry = 0.0
    rz = abs(tz) < 0.85 ? 1.0 : 0.0
    e1x = ty * rz - tz * ry
    e1y = tz * rx - tx * rz
    e1z = tx * ry - ty * rx
    e1n = sqrt(e1x * e1x + e1y * e1y + e1z * e1z)
    e1x = e1x / e1n; e1y = e1y / e1n; e1z = e1z / e1n

    e2x = ty * e1z - tz * e1y
    e2y = tz * e1x - tx * e1z
    e2z = tx * e1y - ty * e1x

    base_idx = length(vx)
    k = Int64(0)
    while k < nsides
        ang = 6.283185307179586 * Float64(k) / Float64(nsides)
        ca = cos(ang)
        sa = sin(ang)
        push!(vx, cx + rad * (ca * e1x + sa * e2x))
        push!(vy, cy + rad * (ca * e1y + sa * e2y))
        push!(vz, cz + rad * (ca * e1z + sa * e2z))
        push!(vc, pres)
        k = k + Int64(1)
    end
    return base_idx
end

function _append_tube_segment!(
    vx::Vector{Float64},
    vy::Vector{Float64},
    vz::Vector{Float64},
    vc::Vector{Float64},
    faces::Vector{Int64},
    x0::Float64,
    y0::Float64,
    z0::Float64,
    r0::Float64,
    p0::Float64,
    x1::Float64,
    y1::Float64,
    z1::Float64,
    r1::Float64,
    p1::Float64,
    wall_scale::Float64,
)
    nsides = Int64(6)
    # Smooth curved midpoint hugging the epicardial curvature
    mx_raw = 0.5 * (x0 + x1)
    my_raw = 0.5 * (y0 + y1)
    mz_raw = 0.5 * (z0 + z1)
    mx, my, mz = _project_to_heart(mx_raw, my_raw, mz_raw, wall_scale + 0.012)
    rm = 0.5 * (r0 + r1)
    pm = 0.5 * (p0 + p1)

    b0 = _append_tube_ring!(vx, vy, vz, vc, x0, y0, z0, mx - x0, my - y0, mz - z0, r0, p0, nsides)
    b1 = _append_tube_ring!(vx, vy, vz, vc, mx, my, mz, x1 - x0, y1 - y0, z1 - z0, rm, pm, nsides)
    b2 = _append_tube_ring!(vx, vy, vz, vc, x1, y1, z1, x1 - mx, y1 - my, z1 - mz, r1, p1, nsides)

    # Connect ring b0 -> b1 and b1 -> b2
    k = Int64(0)
    while k < nsides
        kn = (k + Int64(1)) % nsides
        # First half
        a = b0 + k + Int64(1)
        b = b0 + kn + Int64(1)
        c = b1 + kn + Int64(1)
        d = b1 + k + Int64(1)
        push!(faces, a); push!(faces, b); push!(faces, c)
        push!(faces, a); push!(faces, c); push!(faces, d)
        # Second half
        a2 = b1 + k + Int64(1)
        b2v = b1 + kn + Int64(1)
        c2 = b2 + kn + Int64(1)
        d2 = b2 + k + Int64(1)
        push!(faces, a2); push!(faces, b2v); push!(faces, c2)
        push!(faces, a2); push!(faces, c2); push!(faces, d2)
        k = k + Int64(1)
    end
    return nothing
end

function _push_fine_line!(
    lx::Vector{Float64},
    ly::Vector{Float64},
    lz::Vector{Float64},
    lc::Vector{Float64},
    x0::Float64,
    y0::Float64,
    z0::Float64,
    p0::Float64,
    x1::Float64,
    y1::Float64,
    z1::Float64,
    p1::Float64,
    wall_scale::Float64,
)
    mx, my, mz = _project_to_heart(0.5 * (x0 + x1), 0.5 * (y0 + y1), 0.5 * (z0 + z1), wall_scale)
    pm = 0.5 * (p0 + p1)
    push!(lx, x0); push!(ly, y0); push!(lz, z0); push!(lc, p0)
    push!(lx, mx); push!(ly, my); push!(lz, mz); push!(lc, pm)
    push!(lx, x1); push!(ly, y1); push!(lz, z1); push!(lc, p1)
    push!(lx, NaN); push!(ly, NaN); push!(lz, NaN); push!(lc, p1)
    return nothing
end

function _build_vessel_tree_3d(
    az_deg::Int64,
    el_deg::Int64,
    zoom_pct::Int64,
    max_gen::Int64,
    spread_deg::Int64,
    show_shell::Int64,
)
    az = Float64(az_deg) * 0.017453292519943295
    el = Float64(el_deg) * 0.017453292519943295
    zm = Float64(zoom_pct) / 100.0
    spread = Float64(spread_deg) * 0.017453292519943295

    fig = WM.Figure(
        size = (760.0, 480.0),
        backgroundcolor = :transparent,
        figure_padding = 2.0,
    )
    ax = WM.Axis3(
        fig[1, 1];
        azimuth = az,
        elevation = el,
        zoom_mult = zm,
        perspectiveness = 0.34,
        aspect = :data,
        protrusions = 0.0,
        limits = (-1.18, 1.18, -1.18, 1.18, -1.52, 1.52),
        backgroundcolor = :transparent,
        xypanelvisible = false,
        yzpanelvisible = false,
        xzpanelvisible = false,
        xgridvisible = false,
        ygridvisible = false,
        zgridvisible = false,
    )
    WM.hidedecorations!(ax)
    WM.hidespines!(ax)

    # Translucent sculpted anatomical left-ventricular myocardium shell
    if show_shell == Int64(1)
        nu = Int64(28)
        nv = Int64(18)
        sx = Vector{Float64}(undef, nu * nv)
        sy = Vector{Float64}(undef, nu * nv)
        sz = Vector{Float64}(undef, nu * nv)
        sfaces = Int64[]
        iv = Int64(1)
        while iv <= nv
            frac_v = Float64(iv - Int64(1)) / Float64(nv - Int64(1))
            zval = -1.36 + 2.66 * frac_v
            rval = _lv_surface_radius(zval) * 0.96
            iu = Int64(1)
            while iu <= nu
                theta = 6.283185307179586 * Float64(iu - Int64(1)) / Float64(nu)
                k = iu + (iv - Int64(1)) * nu
                sx[k] = rval * cos(theta)
                sy[k] = rval * sin(theta)
                sz[k] = zval
                iu = iu + Int64(1)
            end
            iv = iv + Int64(1)
        end
        iv = Int64(1)
        while iv < nv
            iu = Int64(1)
            while iu <= nu
                iu_next = iu == nu ? Int64(1) : iu + Int64(1)
                a = iu + (iv - Int64(1)) * nu
                b = iu_next + (iv - Int64(1)) * nu
                c = iu_next + iv * nu
                d = iu + iv * nu
                push!(sfaces, a); push!(sfaces, b); push!(sfaces, c)
                push!(sfaces, a); push!(sfaces, c); push!(sfaces, d)
                iu = iu + Int64(1)
            end
            iv = iv + Int64(1)
        end
        mesh!(
            ax,
            sx,
            sy,
            sz,
            sfaces;
            color = (0.52, 0.56, 0.64, 0.13),
            shading = true,
            transparency = true,
            diffuse = 0.65,
            specular = 0.22,
            shininess = 18.0,
        )
        # Subtle latitude contour rings on the LV epicardium
        ru = Int64(25)
        rv = Int64(9)
        wx = Vector{Float64}(undef, ru * rv)
        wy = Vector{Float64}(undef, ru * rv)
        wz = Vector{Float64}(undef, ru * rv)
        iv = Int64(1)
        while iv <= rv
            zval = -1.24 + 2.42 * Float64(iv - Int64(1)) / Float64(rv - Int64(1))
            rval = _lv_surface_radius(zval) * 0.97
            iu = Int64(1)
            while iu <= ru
                theta = 6.283185307179586 * Float64(iu - Int64(1)) / Float64(ru - Int64(1))
                k = iu + (iv - Int64(1)) * ru
                wx[k] = rval * cos(theta)
                wy[k] = rval * sin(theta)
                wz[k] = zval
                iu = iu + Int64(1)
            end
            iv = iv + Int64(1)
        end
        wireframe!(ax, wx, wy, wz, ru, rv; color = (0.45, 0.49, 0.56, 0.085), linewidth = 0.45)
    end

    # BFS coronary arterial network (LAD + LCx + RCA + diagonal / marginal branches)
    qx = Float64[]; qy = Float64[]; qz = Float64[]
    qdx = Float64[]; qdy = Float64[]; qdz = Float64[]
    qlen = Float64[]; qrad = Float64[]; qpres = Float64[]
    qgen = Int64[]; qseed = Int64[]

    # 3D shaded tube mesh buffers (generations 1..4)
    vx = Float64[]; vy = Float64[]; vz = Float64[]; vc = Float64[]
    faces = Int64[]

    # Fine distal arteriole line buffers (generations 5..6)
    f1x = Float64[]; f1y = Float64[]; f1z = Float64[]; f1c = Float64[]
    f2x = Float64[]; f2y = Float64[]; f2z = Float64[]; f2c = Float64[]
    tx = Float64[]; ty = Float64[]; tz = Float64[]; tc = Float64[]

    # Aortic root ostium -> Left Main + RCA
    root_x = 0.0
    root_y = 0.08
    root_z = 1.32

    # Trunk 1: LAD (anterior interventricular groove)
    p1x, p1y, p1z = _project_to_heart(0.36, 0.56, 0.90, 1.02)
    _append_tube_segment!(vx, vy, vz, vc, faces, root_x, root_y, root_z, 0.068, 100.0, p1x, p1y, p1z, 0.056, 94.0, 1.02)
    push!(qx, p1x); push!(qy, p1y); push!(qz, p1z)
    push!(qdx, 0.24); push!(qdy, 0.40); push!(qdz, -0.88)
    push!(qlen, 0.58); push!(qrad, 0.056); push!(qpres, 94.0); push!(qgen, Int64(1)); push!(qseed, Int64(11))

    # Trunk 2: LCx (left circumflex wrapping lateral wall)
    p2x, p2y, p2z = _project_to_heart(-0.62, 0.26, 0.88, 1.02)
    _append_tube_segment!(vx, vy, vz, vc, faces, root_x, root_y, root_z, 0.064, 100.0, p2x, p2y, p2z, 0.051, 93.0, 1.02)
    push!(qx, p2x); push!(qy, p2y); push!(qz, p2z)
    push!(qdx, -0.56); push!(qdy, -0.32); push!(qdz, -0.76)
    push!(qlen, 0.55); push!(qrad, 0.051); push!(qpres, 93.0); push!(qgen, Int64(1)); push!(qseed, Int64(29))

    # Trunk 3: RCA / Posterior descending
    p3x, p3y, p3z = _project_to_heart(0.42, -0.56, 0.84, 1.02)
    _append_tube_segment!(vx, vy, vz, vc, faces, root_x, root_y, root_z, 0.062, 100.0, p3x, p3y, p3z, 0.049, 92.0, 1.02)
    push!(qx, p3x); push!(qy, p3y); push!(qz, p3z)
    push!(qdx, 0.26); push!(qdy, -0.52); push!(qdz, -0.81)
    push!(qlen, 0.54); push!(qrad, 0.049); push!(qpres, 92.0); push!(qgen, Int64(1)); push!(qseed, Int64(47))

    head = Int64(1)
    while head <= length(qx)
        x0 = qx[head]; y0 = qy[head]; z0 = qz[head]
        dx = qdx[head]; dy = qdy[head]; dz = qdz[head]
        seg_len = qlen[head]
        rad0 = qrad[head]
        pres = qpres[head]
        gen = qgen[head]
        sid = qseed[head]
        head = head + Int64(1)

        if gen >= max_gen
            push!(tx, x0); push!(ty, y0); push!(tz, z0); push!(tc, pres)
            continue
        end

        dnorm = sqrt(dx * dx + dy * dy + dz * dz)
        if dnorm < 1.0e-6
            continue
        end
        ux = dx / dnorm; uy = dy / dnorm; uz = dz / dnorm

        # Outward surface normal on heart wall
        nx = x0
        ny = y0
        nz = z0 * 0.45
        nn = sqrt(nx * nx + ny * ny + nz * nz)
        if nn < 1.0e-6
            nx = 0.0; ny = 1.0; nz = 0.0
        else
            nx = nx / nn; ny = ny / nn; nz = nz / nn
        end

        # Sideways epicardial tangent b = normalize(u x n)
        bx = uy * nz - uz * ny
        by = uz * nx - ux * nz
        bz = ux * ny - uy * nx
        bn = sqrt(bx * bx + by * by + bz * bz)
        if bn < 1.0e-5
            bx = 1.0; by = 0.0; bz = 0.0
        else
            bx = bx / bn; by = by / bn; bz = bz / bn
        end

        # Asymmetric Murray's-law bifurcation (major continuation + side daughter)
        side = Int64(0)
        while side <= Int64(1)
            sign_f = side == Int64(0) ? 1.0 : -1.0
            hash_v = sin(Float64(sid * Int64(41) + side * Int64(17) + gen * Int64(13)))
            asym = side == Int64(0) ? 0.68 : 1.18
            ang = sign_f * spread * asym + 0.14 * hash_v
            ca = cos(ang)
            sa = sin(ang)

            inward = gen >= Int64(4) ? -0.10 : -0.02
            ndx = ca * ux + sa * bx + inward * nx
            ndy = ca * uy + sa * by + inward * ny
            ndz = ca * uz + sa * bz + inward * nz - 0.16
            ndn = sqrt(ndx * ndx + ndy * ndy + ndz * ndz)
            ndx = ndx / ndn; ndy = ndy / ndn; ndz = ndz / ndn

            child_len = seg_len * (side == Int64(0) ? 0.80 : 0.72)
            # Murray's law: r_major^3 + r_minor^3 = r_parent^3 (0.86^3 + 0.71^3 ≈ 0.994)
            child_rad = rad0 * (side == Int64(0) ? 0.84 : 0.68)
            wall_s = gen >= Int64(4) ? 0.94 : 1.01
            cx, cy, cz = _project_to_heart(x0 + ndx * child_len, y0 + ndy * child_len, z0 + ndz * child_len, wall_s)

            dp = (side == Int64(0) ? 8.5 : 12.5) + 1.4 * Float64(gen)
            cpres = max(26.0, pres - dp)
            cgen = gen + Int64(1)

            if cgen <= Int64(4)
                _append_tube_segment!(vx, vy, vz, vc, faces, x0, y0, z0, rad0, pres, cx, cy, cz, child_rad, cpres, wall_s)
            elseif cgen == Int64(5)
                _push_fine_line!(f1x, f1y, f1z, f1c, x0, y0, z0, pres, cx, cy, cz, cpres, wall_s)
            else
                _push_fine_line!(f2x, f2y, f2z, f2c, x0, y0, z0, pres, cx, cy, cz, cpres, wall_s)
            end

            push!(qx, cx); push!(qy, cy); push!(qz, cz)
            push!(qdx, cx - x0); push!(qdy, cy - y0); push!(qdz, cz - z0)
            push!(qlen, child_len); push!(qrad, child_rad); push!(qpres, cpres); push!(qgen, cgen)
            push!(qseed, sid * Int64(3) + side + Int64(7))

            side = side + Int64(1)
        end
    end

    # Rich oxygenated arterial crimson-to-scarlet range on :reds
    cr = (-32.0, 108.0)
    mesh!(
        ax,
        vx,
        vy,
        vz,
        faces;
        color = vc,
        colormap = :reds,
        colorrange = cr,
        shading = true,
        diffuse = 0.72,
        specular = 0.42,
        shininess = 32.0,
    )
    if !isempty(f1x)
        lines!(ax, f1x, f1y, f1z; color = f1c, colormap = :reds, colorrange = cr, linewidth = 1.65)
    end
    if !isempty(f2x)
        lines!(ax, f2x, f2y, f2z; color = f2c, colormap = :reds, colorrange = cr, linewidth = 1.05)
    end
    if !isempty(tx)
        scatter!(
            ax,
            tx,
            ty,
            tz;
            color = tc,
            colormap = :reds,
            colorrange = cr,
            markersize = 3.2,
        )
    end

    return fig
end

@island hydrate = :eager function VesselTree3D()
    az_deg, set_az_deg = create_signal(Int64(232))
    el_deg, set_el_deg = create_signal(Int64(16))
    zoom_pct, set_zoom_pct = create_signal(Int64(114))
    max_gen, set_max_gen = create_signal(Int64(5))
    spread_deg, set_spread_deg = create_signal(Int64(28))
    show_shell, set_show_shell = create_signal(Int64(1))

    create_effect(
        () -> begin
            ctx = WM.WasmCtx()
            WM.clear_rect(ctx, 0.0, 0.0, 760.0, 480.0)
            fig = _build_vessel_tree_3d(
                az_deg(),
                el_deg(),
                zoom_pct(),
                max_gen(),
                spread_deg(),
                show_shell(),
            )
            WM.render!(fig, ctx)
        end,
    )

    return Div(
        Symbol("data-orbit3d") => "1",
        :class => "w-full",
        Div(
            :class => "relative w-full",
            Canvas(
                :width => 760,
                :height => 480,
                :class => "db-orbit-canvas",
                :style => "display:block;width:100%;height:auto;",
            ),
            Span(
                :class => "pointer-events-none absolute bottom-2 right-2 text-[11px] font-mono db-muted",
                "Drag to orbit · Scroll to zoom",
            ),
        ),
        Div(
            :class =>
                "flex flex-wrap items-center justify-between gap-x-5 gap-y-2 pt-3 mt-1 border-t border-[var(--hairline)]",
            Div(
                :class => "flex flex-wrap items-center gap-4",
                Div(
                    :class => "flex items-center gap-2",
                    Span(:class => "text-[11px] font-mono db-muted", "branches"),
                    Input(
                        :type => "range",
                        :min => "2",
                        :max => "6",
                        :step => "1",
                        :value => "5",
                        :on_input => set_max_gen,
                        :class => "db-range w-20",
                        Symbol("aria-label") => "Vessel tree branching depth",
                    ),
                    Span(
                        :class => "text-xs font-mono tabular-nums text-[var(--text)] min-w-[1.5ch] text-right",
                        max_gen,
                    ),
                ),
                Div(
                    :class => "flex items-center gap-2",
                    Span(:class => "text-[11px] font-mono db-muted", "angle °"),
                    Input(
                        :type => "range",
                        :min => "14",
                        :max => "44",
                        :step => "2",
                        :value => "28",
                        :on_input => set_spread_deg,
                        :class => "db-range w-20",
                        Symbol("aria-label") => "Vessel branching angle in degrees",
                    ),
                    Span(
                        :class => "text-xs font-mono tabular-nums text-[var(--text)] min-w-[2.5ch] text-right",
                        spread_deg,
                    ),
                ),
            ),
            Div(
                :class => "flex items-center gap-1.5",
                Input(
                    :type => "hidden",
                    :value => "232",
                    Symbol("data-orbit-az") => "1",
                    Symbol("data-default") => "232",
                    :on_input => set_az_deg,
                ),
                Input(
                    :type => "hidden",
                    :value => "16",
                    Symbol("data-orbit-el") => "1",
                    Symbol("data-default") => "16",
                    :on_input => set_el_deg,
                ),
                Input(
                    :type => "hidden",
                    :value => "114",
                    Symbol("data-orbit-zoom") => "1",
                    Symbol("data-default") => "114",
                    :on_input => set_zoom_pct,
                ),
                Button(
                    :type => "button",
                    :on_click => () -> set_show_shell(Int64(1) - show_shell()),
                    :class => "db-btn-sm font-mono",
                    "Heart Shell",
                ),
                Button(
                    :type => "button",
                    Symbol("data-orbit-reset") => "1",
                    :class => "db-btn-sm font-mono",
                    "Reset",
                ),
            ),
        ),
    )
end
