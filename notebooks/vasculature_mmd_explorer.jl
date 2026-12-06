### A Pluto.jl notebook ###
# v1.1.0

#> [frontmatter]
#> title = "Vascular Tree Hemodynamics & Myocardial Perfusion"
#> description = "Interactive Murray's-law arterial bifurcation scaling, Poiseuille pressure drops, and 3D myocardial perfusion deficit mapping, inspired by Vasculature.jl and compiled to WasmGC via Snapshot.jl."

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ c2000001-0000-4000-8000-000000000001
using PlutoUI, WasmMakie

# ╔═╡ c2000002-0000-4000-8000-000000000002
PlutoUI.TableOfContents()

# ╔═╡ c2000003-0000-4000-8000-000000000003
md"""
# Vascular Tree Hemodynamics & Myocardial Perfusion

In [`Vasculature.jl`](https://molloilab.github.io/Vasculature.jl/), synthetic coronary networks grow inside anatomical organs by minimizing intravascular volume subject to **Murray's Law** and **Poiseuille's Law**, then solve steady-state flow and contrast advection to produce ground-truth digital perfusion phantoms.

This second embedded Pluto notebook runs an independent WasmGC runtime and its own scoped `PlutoUI.TableOfContents()` right alongside the CT Physics notebook above.
"""

# ╔═╡ c2000004-0000-4000-8000-000000000004
md"""
## 1. Murray's Law Scaling Across Arterial Generations

At every vascular bifurcation, parent radius $r_0$ relates to daughter radii $r_1, r_2$ through the power-law optimality condition

$$r_0^\gamma = r_1^\gamma + r_2^\gamma$$

where $\gamma \approx 3.0$ minimizes the combined metabolic cost of blood volume and viscous dissipation. Adjust $\gamma$ and the bifurcation symmetry ratio below to see how lumen tapering governs downstream Poiseuille resistance ($R \propto L / r^4$).
"""

# ╔═╡ c2000005-0000-4000-8000-000000000005
md"""
**Murray exponent** $\gamma$ = $(@bind murray_gamma Slider(2.4:0.1:3.4, default = 3.0, show_value = true))
"""

# ╔═╡ c2000006-0000-4000-8000-000000000006
md"""
**Daughter symmetry ratio** $r_2 / r_1$ = $(@bind sym_ratio Slider(0.55:0.05:1.0, default = 0.80, show_value = true))
"""

# ╔═╡ c2000009-0000-4000-8000-000000000009
md"""
## 2. 3D Myocardial Perfusion Territory (`WasmMakie.Axis3`)

When a proximal coronary artery develops a focal stenosis, downstream myocardial blood flow (mL/min/g) falls non-linearly across the subtended vascular territory. Drag the stenosis severity and 3D camera azimuth sliders below to inspect the ischemic deficit in real time.
"""

# ╔═╡ c2000010-0000-4000-8000-000000000010
md"""
**Coronary diameter stenosis** (%) = $(@bind stenosis_pct Slider(0:5:85, default = 45, show_value = true))
"""

# ╔═╡ c2000011-0000-4000-8000-000000000011
md"""
**3D Camera azimuth** (deg) = $(@bind perf_az Slider(0:10:360, default = 230, show_value = true))
"""

# ╔═╡ c2000007-0000-4000-8000-000000000007
function build_murray_plot(gamma::Float64, alpha::Float64)
    fig = WasmMakie.Figure(size = (720.0, 330.0))

    # Left: Radius tapering across generations
    ax1 = WasmMakie.Axis(
        fig[1, 1];
        title = "Vessel Radius Tapering",
        xlabel = "Branching Generation k",
        ylabel = "Radius (mm)",
    )
    # Right: Mean intravascular pressure profile
    ax2 = WasmMakie.Axis(
        fig[1, 2];
        title = "Hemodynamic Pressure Drop",
        xlabel = "Branching Generation k",
        ylabel = "Pressure (mmHg)",
    )

    ng = Int64(10)
    gens = Vector{Float64}(undef, ng)
    r_major = Vector{Float64}(undef, ng)
    r_minor = Vector{Float64}(undef, ng)
    pres = Vector{Float64}(undef, ng)

    # r1/r0 = (1 + alpha^gamma)^(-1/gamma)
    scale_maj = (1.0 + alpha^gamma)^(-1.0 / gamma)
    scale_min = alpha * scale_maj

    rmaj = 1.85
    rmin = 1.85
    pcur = 100.0
    k = Int64(1)
    while k <= ng
        gens[k] = Float64(k - Int64(1))
        r_major[k] = rmaj
        r_minor[k] = rmin
        pres[k] = pcur

        # Poiseuille pressure drop increases sharply in small arterioles
        dp = 4.2 * (1.85 / rmaj)^1.15
        pcur = max(22.0, pcur - dp)
        rmaj = rmaj * scale_maj
        rmin = rmin * scale_min
        k = k + Int64(1)
    end

    WasmMakie.lines!(ax1, gens, r_major; color = WasmMakie.Cycled(1), linewidth = 2.4, label = "Major path")
    WasmMakie.lines!(ax1, gens, r_minor; color = WasmMakie.Cycled(2), linewidth = 2.2, linestyle = :dash, label = "Minor daughter")
    WasmMakie.scatter!(ax1, gens, r_major; color = WasmMakie.Cycled(1), markersize = 6.5)
    WasmMakie.axislegend(ax1; position = :rt)

    WasmMakie.lines!(ax2, gens, pres; color = WasmMakie.Cycled(3), linewidth = 2.4, label = "Mean P(k)")
    WasmMakie.scatter!(ax2, gens, pres; color = WasmMakie.Cycled(3), markersize = 6.5)
    WasmMakie.hlines!(ax2, [30.0]; color = (:gray, 0.55), linestyle = :dash)
    return fig
end

# ╔═╡ c2000008-0000-4000-8000-000000000008
build_murray_plot(Float64(murray_gamma), Float64(sym_ratio))

# ╔═╡ c2000012-0000-4000-8000-000000000012
function build_perfusion_3d(sten_i::Int64, az_i::Int64)
    sten = Float64(sten_i) / 100.0
    az = Float64(az_i) * 0.017453292519943295

    fig = WasmMakie.Figure(size = (720.0, 410.0))
    ax = WasmMakie.Axis3(
        fig[1, 1];
        title = "Myocardial Blood Flow Surface (mL/min/g)",
        xlabel = "Anterior-Posterior",
        ylabel = "Lateral-Septal",
        zlabel = "MBF",
        azimuth = az,
        elevation = 0.42,
        perspectiveness = 0.25,
    )

    nx = Int64(24)
    ny = Int64(24)
    xs = Vector{Float64}(undef, nx)
    ys = Vector{Float64}(undef, ny)
    i = Int64(1)
    while i <= nx
        xs[i] = -3.0 + 6.0 * Float64(i - Int64(1)) / Float64(nx - Int64(1))
        i = i + Int64(1)
    end
    j = Int64(1)
    while j <= ny
        ys[j] = -3.0 + 6.0 * Float64(j - Int64(1)) / Float64(ny - Int64(1))
        j = j + Int64(1)
    end

    # Nonlinear Gould-curve flow drop above ~40% stenosis
    deficit = 2.4 * (sten * sten * sten)
    zs = Vector{Float64}(undef, nx * ny)
    j = Int64(1)
    while j <= ny
        yj = ys[j]
        i = Int64(1)
        while i <= nx
            xi = xs[i]
            # Healthy stress myocardial blood flow ≈ 2.6 mL/min/g with gentle spatial variation
            base_mbf = 2.55 + 0.14 * sin(0.7 * xi) * cos(0.7 * yj)
            # Subtended LAD anterior ischemic territory centered at (0.8, 0.5)
            d2 = ((xi - 0.8) / 1.35)^2 + ((yj - 0.5) / 1.15)^2
            mbf = max(0.35, base_mbf - deficit * exp(-d2))
            zs[i + (j - Int64(1)) * nx] = mbf
            i = i + Int64(1)
        end
        j = j + Int64(1)
    end

    sf = WasmMakie.surface!(ax, xs, ys, zs, nx, ny; colormap = :inferno, colorrange = (0.3, 2.8))
    WasmMakie.wireframe!(ax, xs, ys, zs, nx, ny; color = (0.0, 0.0, 0.0, 0.20), linewidth = 0.55)
    WasmMakie.Colorbar(fig[1, 2], sf; label = "mL/min/g")
    return fig
end

# ╔═╡ c2000013-0000-4000-8000-000000000013
build_perfusion_3d(Int64(stenosis_pct), Int64(perf_az))

# ╔═╡ 00000000-0000-0000-0000-000000000001
PLUTO_PROJECT_TOML_CONTENTS = """
[deps]
PlutoUI = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
WasmMakie = "782397d3-b2e0-4093-86f4-3070b4a5c6bd"

[compat]
PlutoUI = "~0.7.84"
WasmMakie = "~0.3.3"
"""

# ╔═╡ 00000000-0000-0000-0000-000000000002
PLUTO_MANIFEST_TOML_CONTENTS = """
# This file is machine-generated - editing it directly is not advised

julia_version = "1.12.7"
manifest_format = "2.0"
project_hash = "b85486ad059a757e35b4434dc23512cc246c640e"

[[deps.AbstractPlutoDingetjes]]
git-tree-sha1 = "e71ee7b4aa06b045259a7d6101e1cb45ad140bce"
uuid = "6e696c72-6542-2067-7265-42206c756150"
version = "1.4.1"

[[deps.ArgTools]]
uuid = "0dad84c5-d112-42e6-8d28-ef12dabb789f"
version = "1.1.2"

[[deps.Artifacts]]
uuid = "56f22d72-fd6d-98f1-02f0-08ddc0907c33"
version = "1.11.0"

[[deps.Base64]]
uuid = "2a0f44e3-6c83-55bd-87e4-b1978d98bd5f"
version = "1.11.0"

[[deps.Binaryen_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "e249aa8bb57ada48a924e5bb02d141369c691a58"
uuid = "a54ac8ab-712d-5a0e-8e11-9296c0d3c20e"
version = "0.130.0+0"

[[deps.ColorTypes]]
deps = ["FixedPointNumbers", "Random"]
git-tree-sha1 = "af523e59de94de05b9b367a2ca4d63233aacd222"
uuid = "3da002f7-5984-5a60-b8a6-cbb66c0b333f"
version = "0.12.5"
weakdeps = ["StyledStrings"]

    [deps.ColorTypes.extensions]
    StyledStringsExt = "StyledStrings"

[[deps.CompilerSupportLibraries_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "e66e0078-7015-5450-92f7-15fbd957f2ae"
version = "1.3.1+2"

[[deps.Dates]]
deps = ["Printf"]
uuid = "ade2ca70-3891-5945-98fb-dc099432e06a"
version = "1.11.0"

[[deps.Downloads]]
deps = ["ArgTools", "FileWatching", "LibCURL", "NetworkOptions"]
uuid = "f43a241f-c20a-4ad4-852c-f6b1247861c6"
version = "1.7.0"

[[deps.FileWatching]]
uuid = "7b1f6079-737a-58dc-b8bc-7a2ca5c1b5ee"
version = "1.11.0"

[[deps.FixedPointNumbers]]
deps = ["Random", "Statistics"]
git-tree-sha1 = "59af96b98217c6ef4ae0dfe065ac7c20831d1a84"
uuid = "53c48c17-4a7d-5ca2-90c5-79b7896eea93"
version = "0.8.6"

[[deps.Hyperscript]]
deps = ["Test"]
git-tree-sha1 = "179267cfa5e712760cd43dcae385d7ea90cc25a4"
uuid = "47d2ed2b-36de-50cf-bf87-49c2cf4b8b91"
version = "0.0.5"

[[deps.HypertextLiteral]]
deps = ["Tricks"]
git-tree-sha1 = "d1a86724f81bcd184a38fd284ce183ec067d71a0"
uuid = "ac1192a8-f4b3-4bfe-ba22-af5b92cd3ab2"
version = "1.0.0"

[[deps.IOCapture]]
deps = ["Logging", "Random"]
git-tree-sha1 = "0ee181ec08df7d7c911901ea38baf16f755114dc"
uuid = "b5f81e59-6552-4d32-b1f0-c071b021bf89"
version = "1.0.0"

[[deps.InteractiveUtils]]
deps = ["Markdown"]
uuid = "b77e0a4c-d291-57a0-90e8-8db25a27a240"
version = "1.11.0"

[[deps.JLLWrappers]]
deps = ["Artifacts", "Preferences"]
git-tree-sha1 = "7204148362dafe5fe6a273f855b8ccbe4df8173e"
uuid = "692b3bcd-3c85-4b1f-b108-f13ce0eb3210"
version = "1.8.0"

[[deps.JuliaSyntaxHighlighting]]
deps = ["StyledStrings"]
uuid = "ac6e5ff7-fb65-4e79-a425-ec3bc9c03011"
version = "1.12.0"

[[deps.LibCURL]]
deps = ["LibCURL_jll", "MozillaCACerts_jll"]
uuid = "b27032c2-a3e7-50c8-80cd-2d36dbcbfd21"
version = "0.6.4"

[[deps.LibCURL_jll]]
deps = ["Artifacts", "LibSSH2_jll", "Libdl", "OpenSSL_jll", "Zlib_jll", "nghttp2_jll"]
uuid = "deac9b47-8bc7-5906-a0fe-35ac56dc84c0"
version = "8.15.0+0"

[[deps.LibSSH2_jll]]
deps = ["Artifacts", "Libdl", "OpenSSL_jll"]
uuid = "29816b5a-b9ab-546f-933c-edad1886dfa8"
version = "1.11.3+1"

[[deps.Libdl]]
uuid = "8f399da3-3557-5675-b5ff-fb832c97cbdb"
version = "1.11.0"

[[deps.LinearAlgebra]]
deps = ["Libdl", "OpenBLAS_jll", "libblastrampoline_jll"]
uuid = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
version = "1.12.0"

[[deps.Logging]]
uuid = "56ddb016-857b-54e1-b83d-db4d58db5568"
version = "1.11.0"

[[deps.MIMEs]]
git-tree-sha1 = "c64d943587f7187e751162b3b84445bbbd79f691"
uuid = "6c6e2e6c-3030-632d-7369-2d6c69616d65"
version = "1.1.0"

[[deps.Markdown]]
deps = ["Base64", "JuliaSyntaxHighlighting", "StyledStrings"]
uuid = "d6f4376e-aef5-505a-96c1-9c027394607a"
version = "1.11.0"

[[deps.MozillaCACerts_jll]]
uuid = "14a3606d-f60d-562e-9121-12d972cd8159"
version = "2025.11.4"

[[deps.NetworkOptions]]
uuid = "ca575930-c2e3-43a9-ace4-1e988b2c1908"
version = "1.3.0"

[[deps.OpenBLAS_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "4536629a-c528-5b80-bd46-f80d51c5b363"
version = "0.3.29+0"

[[deps.OpenSSL_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "458c3c95-2e84-50aa-8efc-19380b2a3a95"
version = "3.5.6+0"

[[deps.PlutoUI]]
deps = ["AbstractPlutoDingetjes", "Base64", "ColorTypes", "Dates", "Downloads", "FixedPointNumbers", "Hyperscript", "HypertextLiteral", "IOCapture", "InteractiveUtils", "Logging", "MIMEs", "Markdown", "Random", "Reexport", "URIs", "UUIDs"]
git-tree-sha1 = "9869376035f47756b8b8e711fd0d06a06d51da6f"
uuid = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
version = "0.7.84"

[[deps.Preferences]]
deps = ["TOML"]
git-tree-sha1 = "aef1987d90dcc2e2cbd919ad10b2d25bcce4f418"
uuid = "21216c6a-2e73-6563-6e65-726566657250"
version = "1.6.1"

[[deps.Printf]]
deps = ["Unicode"]
uuid = "de0858da-6303-5e67-8744-51eddeeeb8d7"
version = "1.11.0"

[[deps.Random]]
deps = ["SHA"]
uuid = "9a3f8284-a2c9-5f02-9a11-845980a1fd5c"
version = "1.11.0"

[[deps.Reexport]]
git-tree-sha1 = "45e428421666073eab6f2da5c9d310d99bb12f9b"
uuid = "189a3867-3050-52da-a836-e630ba90ab69"
version = "1.2.2"

[[deps.SHA]]
uuid = "ea8e919c-243c-51af-8825-aaa63cd721ce"
version = "0.7.0"

[[deps.Serialization]]
uuid = "9e88b42a-f829-5b0c-bbe9-9e923198166b"
version = "1.11.0"

[[deps.Statistics]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "e2b53ce13a53367e96601081e33d34746b571bad"
uuid = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
version = "1.11.5"

    [deps.Statistics.extensions]
    SparseArraysExt = ["SparseArrays"]

    [deps.Statistics.weakdeps]
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"

[[deps.StyledStrings]]
uuid = "f489334b-da3d-4c2e-b8f0-e476e12c162b"
version = "1.11.0"

[[deps.TOML]]
deps = ["Dates"]
uuid = "fa267f1f-6049-4f14-aa54-33bafae1ed76"
version = "1.0.3"

[[deps.Test]]
deps = ["InteractiveUtils", "Logging", "Random", "Serialization"]
uuid = "8dfed614-e22c-5e08-85e1-65c5234f0b40"
version = "1.11.0"

[[deps.Tricks]]
git-tree-sha1 = "311349fd1c93a31f783f977a71e8b062a57d4101"
uuid = "410a4b4d-49e4-4fbc-ab6d-cb71b17b3775"
version = "0.1.13"

[[deps.URIs]]
deps = ["Serialization"]
git-tree-sha1 = "eb3b85ca904a1d1647b15acc091b113b8874b648"
uuid = "5c2747f8-b7ea-4ff2-ba2e-563bfd36b1d4"
version = "1.7.3"

[[deps.UUIDs]]
deps = ["Random", "SHA"]
uuid = "cf7118a7-6976-5b1a-9a39-7adc72f591a4"
version = "1.11.0"

[[deps.Unicode]]
uuid = "4ec0a83e-493e-50e2-b9ac-8f72acf5a8f5"
version = "1.11.0"

[[deps.WasmMakie]]
deps = ["Base64", "WasmTarget"]
git-tree-sha1 = "cca2596df86ca8cdaf11484097d7e401ad666628"
uuid = "782397d3-b2e0-4093-86f4-3070b4a5c6bd"
version = "0.3.3"

    [deps.WasmMakie.extensions]
    WasmMakiePlutoExt = "AbstractPlutoDingetjes"
    WasmMakieTherapyExt = "Therapy"

    [deps.WasmMakie.weakdeps]
    AbstractPlutoDingetjes = "6e696c72-6542-2067-7265-42206c756150"
    Therapy = "b2c3d4e5-f6a7-8901-bcde-f12345678901"

[[deps.WasmTarget]]
deps = ["Binaryen_jll", "LinearAlgebra", "Random"]
git-tree-sha1 = "2c2f335b99d15dc1b2451fb47a57f4f12911da9f"
uuid = "9f3a1415-1112-405b-ae89-c61daf9872bd"
version = "0.8.0"

    [deps.WasmTarget.extensions]
    WasmTargetDiffEqBaseExt = "DiffEqBase"
    WasmTargetFFTLExt = "FFTL"
    WasmTargetFFTWFFTLExt = ["AbstractFFTs", "FFTW", "FFTL"]
    WasmTargetImageFilteringExt = "ImageFiltering"
    WasmTargetImageQualityIndexesExt = "ImageQualityIndexes"
    WasmTargetLazyModulesExt = "LazyModules"
    WasmTargetLinearSolveExt = "LinearSolve"
    WasmTargetLoggingExt = "Logging"
    WasmTargetPrintfExt = "Printf"
    WasmTargetSciMLBaseExt = "SciMLBase"
    WasmTargetSparseArraysExt = "SparseArrays"
    WasmTargetStatisticsExt = "Statistics"
    WasmTargetTOMLExt = "TOML"

    [deps.WasmTarget.weakdeps]
    AbstractFFTs = "621f4979-c628-5d54-868e-fcf4e3e8185c"
    DiffEqBase = "2b5f629d-d688-5b77-993f-72d75c75574e"
    FFTL = "b53ef638-a7f0-46a4-97a9-16ee08a896af"
    FFTW = "7a1cc6ca-52ef-59f5-83cd-3a7055c09341"
    ImageFiltering = "6a3955dd-da59-5b1f-98d4-e7296123deb5"
    ImageQualityIndexes = "2996bd0c-7a13-11e9-2da2-2f5ce47296a9"
    LazyModules = "8cdb02fc-e678-4876-92c5-9defec4f444e"
    LinearSolve = "7ed4a6bd-45f5-4d41-b270-4a48e9bafcae"
    Logging = "56ddb016-857b-54e1-b83d-db4d58db5568"
    Printf = "de0858da-6303-5e67-8744-51eddeeeb8d7"
    SciMLBase = "0bca4576-84f4-4d90-8ffe-ffa030f20462"
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"
    Statistics = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
    TOML = "fa267f1f-6049-4f14-aa54-33bafae1ed76"

[[deps.Zlib_jll]]
deps = ["Libdl"]
uuid = "83775a58-1f1d-513f-b197-d71354ab007a"
version = "1.3.1+2"

[[deps.libblastrampoline_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850b90-86db-534c-a0d3-1478176c7d93"
version = "5.15.0+0"

[[deps.nghttp2_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850ede-7688-5339-a07c-302acd2aaf8d"
version = "1.64.0+1"
"""

# ╔═╡ Cell order:
# ╟─c2000002-0000-4000-8000-000000000002
# ╟─c2000003-0000-4000-8000-000000000003
# ╟─c2000004-0000-4000-8000-000000000004
# ╟─c2000005-0000-4000-8000-000000000005
# ╟─c2000006-0000-4000-8000-000000000006
# ╟─c2000008-0000-4000-8000-000000000008
# ╟─c2000009-0000-4000-8000-000000000009
# ╟─c2000010-0000-4000-8000-000000000010
# ╟─c2000011-0000-4000-8000-000000000011
# ╟─c2000013-0000-4000-8000-000000000013
# ╠═c2000001-0000-4000-8000-000000000001
# ╠═c2000007-0000-4000-8000-000000000007
# ╠═c2000012-0000-4000-8000-000000000012
# ╟─00000000-0000-0000-0000-000000000001
# ╟─00000000-0000-0000-0000-000000000002
