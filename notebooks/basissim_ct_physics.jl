### A Pluto.jl notebook ###
# v1.1.0

#> [frontmatter]
#> title = "Polychromatic CT Physics & Basis VMI"
#> description = "Interactive exploration of tungsten X-ray spectra, Beer-Lambert beam hardening, and virtual monoenergetic CT contrast, inspired by BasisSimulator.jl and compiled to WebAssembly via Snapshot.jl."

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

# ╔═╡ b1000001-0000-4000-8000-000000000001
using PlutoUI, WasmMakie

# ╔═╡ b1000002-0000-4000-8000-000000000002
PlutoUI.TableOfContents()

# ╔═╡ b1000003-0000-4000-8000-000000000003
md"""
# Polychromatic CT Physics & Virtual Monoenergetic Imaging

Clinical CT scanners emit a **polychromatic** X-ray spectrum rather than a single monoenergetic beam. In [`BasisSimulator.jl`](https://molloilab.github.io/BasisSimulator.jl/), we propagate full energy-resolved spectra through Beer-Lambert attenuation and reconstruct both raw energy-integrating scans and **Virtual Monoenergetic Images (VMI)**.

Every slider below drives pure-Julia `WasmMakie` physics directly in your browser via `Snapshot.jl` + `WasmTarget.jl` with **no Julia server**.
"""

# ╔═╡ b1000004-0000-4000-8000-000000000004
md"""
## 1. Tungsten Source Spectrum & Beam Hardening

As X-rays traverse aluminum filtration and patient tissue, lower-energy photons are preferentially absorbed via the photoelectric effect ($\mu_{\text{pe}} \propto Z^3 / E^3$). The transmitted beam shifts toward higher effective energy, an effect known as **beam hardening**.
"""

# ╔═╡ b1000005-0000-4000-8000-000000000005
md"""
**Tube peak voltage** (kVp) = $(@bind tube_kvp Slider(80:10:140, default = 120, show_value = true))
"""

# ╔═╡ b1000006-0000-4000-8000-000000000006
md"""
**Aluminum filtration** (mm Al) = $(@bind al_mm Slider(1.0:0.5:8.0, default = 3.5, show_value = true))
"""

# ╔═╡ b1000007-0000-4000-8000-000000000007
md"""
**Water phantom thickness** (cm) = $(@bind water_cm Slider(0.0:2.0:30.0, default = 16.0, show_value = true))
"""

# ╔═╡ b1000010-0000-4000-8000-000000000010
md"""
## 2. Virtual Monoenergetic (VMI) Iodine vs. Calcium Contrast

By decomposing polychromatic measurements into physical basis materials (e.g., water and calcium or iodine), we synthesize monochromatic attenuation at any target energy $E_0$:

$$\text{HU}(E_0) = 1000 \cdot \frac{\mu(E_0) - \mu_{\text{water}}(E_0)}{\mu_{\text{water}}(E_0)}$$

Sweep the target VMI energy $E_0$ and iodine lumen concentration below to observe how low-keV reconstructions dramatically amplify iodine contrast near its **33.2 keV K-edge** while high-keV reconstructions suppress dense calcification blooming.
"""

# ╔═╡ b1000011-0000-4000-8000-000000000011
md"""
**Target VMI energy** $E_0$ (keV) = $(@bind vmi_kev Slider(40:5:120, default = 65, show_value = true))
"""

# ╔═╡ b1000012-0000-4000-8000-000000000012
md"""
**Iodine concentration** (mg I/mL) = $(@bind iodine_conc Slider(2.0:1.0:16.0, default = 9.0, show_value = true))
"""

# ╔═╡ b1000015-0000-4000-8000-000000000015
md"""
## 3. Reproducible CT Virtual Trials

The same forward-physics principles power full 3D fan-beam and helical cone-beam simulations in [`BasisSimulator.jl`](https://github.com/MolloiLab/BasisSimulator.jl) across NVIDIA CUDA, Apple Metal, AMD ROCm, and CPU backends (*SoftwareX*, 2026).
"""

# ╔═╡ b1000008-0000-4000-8000-000000000008
function build_spectrum_plot(kvp_i::Int64, al_t::Float64, water_t::Float64)
    kvp = Float64(kvp_i)
    fig = WasmMakie.Figure(size = (720.0, 340.0))
    ax = WasmMakie.Axis(
        fig[1, 1];
        title = "Polychromatic X-Ray Spectrum & Beam Hardening",
        xlabel = "Photon Energy (keV)",
        ylabel = "Normalized Flux",
    )

    n = Int64(130)
    es = Vector{Float64}(undef, n)
    s_raw = Vector{Float64}(undef, n)
    s_filt = Vector{Float64}(undef, n)
    s_trans = Vector{Float64}(undef, n)

    max_raw = 1.0e-9
    max_filt = 1.0e-9
    max_trans = 1.0e-9
    i = Int64(1)
    while i <= n
        e = 12.0 + 132.0 * Float64(i - Int64(1)) / Float64(n - Int64(1))
        es[i] = e
        if e < kvp
            # Kramers Bremsstrahlung + tungsten K-alpha/K-beta characteristic lines
            brem = (kvp - e) / kvp * (e / 30.0)^0.35
            char_ka = kvp > 69.5 ? 0.42 * exp(-((e - 59.3) / 1.4)^2) : 0.0
            char_kb = kvp > 69.5 ? 0.16 * exp(-((e - 67.2) / 1.4)^2) : 0.0
            raw = brem + char_ka + char_kb
        else
            raw = 0.0
        end

        # Approximate linear attenuation for Al (mm^-1) and H2O (cm^-1)
        mu_al = 0.035 + 14500.0 / (e * e * e)
        mu_h2o = 0.165 + 1900.0 / (e * e * e)
        filt = raw * exp(-mu_al * al_t)
        trans = filt * exp(-mu_h2o * water_t)

        s_raw[i] = raw
        s_filt[i] = filt
        s_trans[i] = trans
        if raw > max_raw; max_raw = raw; end
        if filt > max_filt; max_filt = filt; end
        if trans > max_trans; max_trans = trans; end
        i = i + Int64(1)
    end

    # Compute mean energies and normalize spectra for clear shape comparison
    sum_f = 0.0; num_f = 0.0
    sum_t = 0.0; num_t = 0.0
    j = Int64(1)
    while j <= n
        num_f = num_f + es[j] * s_filt[j]
        sum_f = sum_f + s_filt[j]
        num_t = num_t + es[j] * s_trans[j]
        sum_t = sum_t + s_trans[j]
        s_raw[j] = s_raw[j] / max_raw
        s_filt[j] = s_filt[j] / max_filt
        s_trans[j] = s_trans[j] / max_trans
        j = j + Int64(1)
    end
    mean_f = sum_f > 0.0 ? num_f / sum_f : 60.0
    mean_t = sum_t > 0.0 ? num_t / sum_t : 70.0

    WasmMakie.lines!(ax, es, s_raw; color = (:gray, 0.55), linestyle = :dash, linewidth = 1.6, label = "Unfiltered W")
    WasmMakie.lines!(ax, es, s_filt; color = WasmMakie.Cycled(1), linewidth = 2.3, label = "After Al filter")
    WasmMakie.lines!(ax, es, s_trans; color = WasmMakie.Cycled(2), linewidth = 2.4, label = "Post-phantom")
    WasmMakie.vlines!(ax, [mean_f]; color = WasmMakie.Cycled(1), linestyle = :dot)
    WasmMakie.vlines!(ax, [mean_t]; color = WasmMakie.Cycled(2), linestyle = :dot)
    WasmMakie.axislegend(ax; position = :rt)
    return fig
end

# ╔═╡ b1000009-0000-4000-8000-000000000009
build_spectrum_plot(Int64(tube_kvp), Float64(al_mm), Float64(water_cm))

# ╔═╡ b1000013-0000-4000-8000-000000000013
function build_vmi_contrast_plot(vmi_i::Int64, iod_mg::Float64)
    vmi_e = Float64(vmi_i)
    fig = WasmMakie.Figure(size = (720.0, 340.0))
    ax = WasmMakie.Axis(
        fig[1, 1];
        title = "Virtual Monoenergetic Attenuation Curves (HU)",
        xlabel = "VMI Energy E₀ (keV)",
        ylabel = "CT Number (HU)",
    )

    n = Int64(90)
    es = Vector{Float64}(undef, n)
    hu_iod = Vector{Float64}(undef, n)
    hu_ca = Vector{Float64}(undef, n)
    hu_myo = Vector{Float64}(undef, n)
    hu_lip = Vector{Float64}(undef, n)

    i = Int64(1)
    while i <= n
        e = 38.0 + 92.0 * Float64(i - Int64(1)) / Float64(n - Int64(1))
        es[i] = e
        mu_w = 0.165 + 1900.0 / (e * e * e)
        # Iodine mass attenuation above K-edge (33.2 keV) scaled by mg/mL
        mu_i = mu_w + (iod_mg / 1000.0) * (0.25 + 480000.0 / (e * e * e))
        # Calcified plaque (~200 mg/cm^3 hydroxyapatite)
        mu_c = mu_w + 0.20 * (0.14 + 92000.0 / (e * e * e))
        # Myocardium soft tissue & lipid plaque
        mu_m = mu_w * 1.052
        mu_l = 0.153 + 980.0 / (e * e * e)

        hu_iod[i] = 1000.0 * (mu_i - mu_w) / mu_w
        hu_ca[i] = 1000.0 * (mu_c - mu_w) / mu_w
        hu_myo[i] = 1000.0 * (mu_m - mu_w) / mu_w
        hu_lip[i] = 1000.0 * (mu_l - mu_w) / mu_w
        i = i + Int64(1)
    end

    WasmMakie.lines!(ax, es, hu_iod; color = WasmMakie.Cycled(1), linewidth = 2.4, label = "Iodine Lumen")
    WasmMakie.lines!(ax, es, hu_ca; color = WasmMakie.Cycled(2), linewidth = 2.4, label = "Calcified Plaque")
    WasmMakie.lines!(ax, es, hu_myo; color = WasmMakie.Cycled(3), linewidth = 1.9, label = "Myocardium")
    WasmMakie.lines!(ax, es, hu_lip; color = WasmMakie.Cycled(4), linewidth = 1.9, label = "Lipid Core")
    WasmMakie.vlines!(ax, [vmi_e]; color = (:black, 0.7), linestyle = :dash)
    WasmMakie.hlines!(ax, [0.0]; color = (:gray, 0.45), linestyle = :dot)
    WasmMakie.axislegend(ax; position = :rt)
    return fig
end

# ╔═╡ b1000014-0000-4000-8000-000000000014
build_vmi_contrast_plot(Int64(vmi_kev), Float64(iodine_conc))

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
# ╟─b1000002-0000-4000-8000-000000000002
# ╟─b1000003-0000-4000-8000-000000000003
# ╟─b1000004-0000-4000-8000-000000000004
# ╟─b1000005-0000-4000-8000-000000000005
# ╟─b1000006-0000-4000-8000-000000000006
# ╟─b1000007-0000-4000-8000-000000000007
# ╟─b1000009-0000-4000-8000-000000000009
# ╟─b1000010-0000-4000-8000-000000000010
# ╟─b1000011-0000-4000-8000-000000000011
# ╟─b1000012-0000-4000-8000-000000000012
# ╟─b1000014-0000-4000-8000-000000000014
# ╟─b1000015-0000-4000-8000-000000000015
# ╠═b1000001-0000-4000-8000-000000000001
# ╠═b1000008-0000-4000-8000-000000000008
# ╠═b1000013-0000-4000-8000-000000000013
# ╟─00000000-0000-0000-0000-000000000001
# ╟─00000000-0000-0000-0000-000000000002
