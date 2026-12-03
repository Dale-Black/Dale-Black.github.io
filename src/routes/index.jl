# Home route ("/"): Researcher-first homepage for Dale Black.

let
    PUBLICATIONS = [
        (
            year = "2026",
            venue = "arXiv:2610.30440",
            status = "Preprint (In Submission)",
            title = "Unified Projection-Domain Material Decomposition for Energy-Integrating and Photon-Counting CT",
            authors_pre = "",
            me = "D. Black",
            authors_post = ", S. Naidu, H. Khodajou-Chokami, S. Molloi",
            summary = "A single way to separate materials directly from raw X-ray data across both standard and photon-counting CT scanners.",
            url = "https://arxiv.org/abs/2610.30440",
            code_url = "https://github.com/MolloiLab/BasisSimulator.jl",
            code_label = "BasisSimulator.jl",
        ),
        (
            year = "2026",
            venue = "SoftwareX 35, 102910",
            status = "",
            title = "BasisSimulator.jl: Open-source polychromatic CT simulation with a GPU-portable reconstruction stack",
            authors_pre = "",
            me = "D. Black",
            authors_post = ", H. Khodajou-Chokami, S. Molloi",
            summary = "Open-source CT simulator and image reconstruction toolkit that runs across CPUs and all major GPUs.",
            url = "https://doi.org/10.1016/j.softx.2026.102910",
            code_url = "https://molloilab.github.io/BasisSimulator.jl/",
            code_label = "Docs",
        ),
        (
            year = "2025",
            venue = "IEEE Access 13, 44636-44649",
            status = "",
            title = "Accelerating Euclidean distance transforms: A fast and flexible approach with multi-vendor GPU, multi-threading, and multi-language support",
            authors_pre = "",
            me = "D. Black",
            authors_post = ", W. Li, Q. Zhang, S. Molloi",
            summary = "Fast distance calculations across CPUs and GPUs for medical image analysis and neural network training in Julia and Python.",
            url = "https://doi.org/10.1109/ACCESS.2025.3548563",
            code_url = "https://molloilab.github.io/DistanceTransforms.jl/",
            code_label = "DistanceTransforms.jl",
        ),
        (
            year = "2025",
            venue = "Academic Radiology 32(9), 5028-5038",
            status = "",
            title = "Quantification of breast arterial calcification in mammograms using a UNet-based deep learning for detecting cardiovascular disease",
            authors_pre = "W. Li, Q. Zhang, ",
            me = "D. Black",
            authors_post = ", H. Ding, C. Iribarren, A. Shojazadeh, S. Molloi",
            summary = "Automatically measuring calcium in breast arteries on routine mammograms to help flag heart disease risk.",
            url = "https://doi.org/10.1016/j.acra.2025.05.036",
            code_url = "",
            code_label = "",
        ),
        (
            year = "2024",
            venue = "Int. J. Cardiovasc. Imaging 40(7), 1465-1474",
            status = "",
            title = "Coronary artery calcium quantification technique using dual-energy material decomposition: a simulation study",
            authors_pre = "",
            me = "D. Black",
            authors_post = ", T. Singh, S. Molloi",
            summary = "Measuring coronary calcium mass from dual-energy CT without relying on fixed brightness cutoffs.",
            url = "https://doi.org/10.1007/s10554-024-03124-9",
            code_url = "",
            code_label = "",
        ),
        (
            year = "2024",
            venue = "Radiology Advances 1(4), umae029",
            status = "",
            title = "Quantifying lower extremity blood flow using low-dose CT perfusion: validation in a swine model",
            authors_pre = "A. Shojazadeh, N. Hadjiabdolhamid, ",
            me = "D. J. Black",
            authors_post = ", I. Antunes, C. Lee, W. Li, S. Molloi",
            summary = "Measuring blood flow in the legs using low-dose CT scans, validated in a preclinical swine study.",
            url = "https://doi.org/10.1093/radadv/umae029",
            code_url = "",
            code_label = "",
        ),
        (
            year = "2023",
            venue = "Medical Physics 50(8), 4930-4942",
            status = "",
            title = "Integrated intensity-based technique for coronary artery calcium mass measurement: A phantom study",
            authors_pre = "",
            me = "D. Black",
            authors_post = ", X. Xiao, S. Molloi",
            summary = "A physical lab phantom study showing how adding up CT signal reduces error when measuring small coronary calcium deposits.",
            url = "https://doi.org/10.1002/mp.16326",
            code_url = "https://github.com/MolloiLab/CalciumScoring.jl",
            code_label = "CalciumScoring.jl",
        ),
        (
            year = "2023",
            venue = "Journal of Medical Imaging 10(4), 043502",
            status = "",
            title = "Coronary artery calcium mass measurement based on integrated intensity and volume fraction techniques",
            authors_pre = "",
            me = "D. Black",
            authors_post = ", X. Xiao, S. Molloi",
            summary = "Comparing two ways to measure coronary calcium mass across different plaque sizes and radiation doses.",
            url = "https://doi.org/10.1117/1.JMI.10.4.043502",
            code_url = "",
            code_label = "",
        ),
    ]

    RESEARCH_PILLARS = [
        (
            index = "01",
            title = "CT Simulation & Digital Phantoms",
            summary = "Simulating how X-rays pass through the body and form CT images (BasisSimulator.jl), alongside 3D blood vessel and anatomy models (Vasculature.jl) checked against real hospital scanners.",
        ),
        (
            index = "02",
            title = "Material Decomposition",
            summary = "Pairing neural networks with X-ray physics and Bayesian probability to estimate how much calcium, fat, water, and tissue sit in each CT pixel, along with how certain each estimate is.",
        ),
        (
            index = "03",
            title = "Clinical Tissue Biomarkers",
            summary = "Testing these tissue measurements in physical lab phantoms and extending them toward large clinical CT studies, with ongoing work in heart disease risk and lung screening.",
        ),
    ]

    SOFTWARE_CARDS = [
        (
            slot = "db-sw-a",
            name = "BasisSimulator.jl",
            org = "MolloiLab",
            tagline = "Simulates how X-rays form CT images and reconstructs scans across CPUs and GPUs.",
            docs = "https://molloilab.github.io/BasisSimulator.jl/",
            repo = "https://github.com/MolloiLab/BasisSimulator.jl",
        ),
        (
            slot = "db-sw-b",
            name = "Vasculature.jl",
            org = "MolloiLab",
            tagline = "Builds 3D branching blood vessel networks, models blood flow, and creates digital organ phantoms.",
            docs = "https://molloilab.github.io/Vasculature.jl/",
            repo = "https://github.com/MolloiLab/Vasculature.jl",
        ),
        (
            slot = "db-sw-c",
            name = "Therapy.jl + Snapshot.jl",
            org = "GroupTherapyOrg",
            tagline = "Builds interactive Julia websites and turns live Pluto notebooks into standalone web pages.",
            docs = "https://grouptherapyorg.github.io/Therapy.jl/",
            repo = "https://github.com/GroupTherapyOrg/Therapy.jl",
        ),
        (
            slot = "db-sw-d",
            name = "SpaceStation.jl",
            org = "GroupTherapyOrg",
            tagline = "A desktop and remote workspace built around Pluto notebooks, terminals, and coding agents.",
            docs = "",
            repo = "https://github.com/GroupTherapyOrg/SpaceStation.jl",
        ),
        (
            slot = "db-sw-e",
            name = "WasmTarget.jl + WasmMakie.jl",
            org = "GroupTherapyOrg",
            tagline = "Compiles Julia code and interactive 2D/3D plots so they run directly in any web browser.",
            docs = "https://grouptherapyorg.github.io/WasmMakie.jl/",
            repo = "https://github.com/GroupTherapyOrg/WasmTarget.jl",
        ),
    ]

    SOFTWARE_FIELD_ASSETS = """<style>
.db-sw-field {
  position: relative;
  display: grid;
  grid-template-columns: repeat(12, minmax(0, 1fr));
  gap: 1.15rem;
  padding: 1.75rem 0.5rem 2rem;
  isolation: isolate;
}
.db-sw-orbit {
  position: absolute;
  z-index: -1;
  border-radius: 50%;
  border: 1px dashed color-mix(in srgb, var(--text) 11%, transparent);
  pointer-events: none;
}
.db-sw-orbit-a { width: 15rem; height: 15rem; top: 18%; left: 38%; }
.db-sw-orbit-b { width: 9.5rem; height: 9.5rem; bottom: 10%; right: 14%; }
.db-sw-slot {
  position: relative;
  transform: translate3d(var(--bump-x, 0px), var(--bump-y, 0px), 0);
  transition: transform 0.55s cubic-bezier(0.22, 1.35, 0.36, 1);
  will-change: transform;
}
.db-sw-slot:hover, .db-sw-slot:focus-within { z-index: 6; }
.db-sw-card {
  position: relative;
  transform: rotate(var(--sw-tilt, 0deg));
  animation: db-sw-drift var(--sw-speed, 14s) ease-in-out var(--sw-delay, 0s) infinite;
  transition: box-shadow 0.25s ease, border-color 0.25s ease;
  will-change: transform;
}
.db-sw-slot:hover .db-sw-card,
.db-sw-slot:focus-within .db-sw-card {
  animation-play-state: paused;
  border-color: var(--text-3);
  box-shadow: 0 12px 30px -14px rgba(15, 23, 42, 0.16);
}
.dark .db-sw-slot:hover .db-sw-card,
.dark .db-sw-slot:focus-within .db-sw-card {
  box-shadow: 0 14px 34px -14px rgba(0, 0, 0, 0.55);
}
.db-sw-a { grid-column: 1 / span 5; --sw-tilt: -1.1deg; --sw-speed: 13.5s; --sw-delay: 0s; --sw-x1: 11px; --sw-y1: -8px; --sw-x2: -6px; --sw-y2: 6px; --sw-x3: -5px; --sw-y3: -4px; }
.db-sw-b { grid-column: 7 / span 6; margin-top: 2.1rem; --sw-tilt: 1.0deg; --sw-speed: 15.2s; --sw-delay: -4.1s; --sw-x1: -12px; --sw-y1: 7px; --sw-x2: 7px; --sw-y2: -10px; --sw-x3: 6px; --sw-y3: 5px; }
.db-sw-c { grid-column: 3 / span 7; margin-top: -0.3rem; --sw-tilt: 0.45deg; --sw-speed: 14.6s; --sw-delay: -7.4s; --sw-x1: 9px; --sw-y1: 8px; --sw-x2: -11px; --sw-y2: -6px; --sw-x3: -4px; --sw-y3: 4px; }
.db-sw-d { grid-column: 1 / span 5; margin-top: 1.35rem; --sw-tilt: 0.9deg; --sw-speed: 16.4s; --sw-delay: -6.0s; --sw-x1: -8px; --sw-y1: -10px; --sw-x2: 12px; --sw-y2: 5px; --sw-x3: 4px; --sw-y3: 6px; }
.db-sw-e { grid-column: 7 / span 5; margin-top: 0.15rem; --sw-tilt: -0.95deg; --sw-speed: 14.0s; --sw-delay: -2.4s; --sw-x1: 12px; --sw-y1: 5px; --sw-x2: -7px; --sw-y2: -9px; --sw-x3: -6px; --sw-y3: 5px; }
@keyframes db-sw-drift {
  0%, 100% { transform: translate3d(0, 0, 0) rotate(var(--sw-tilt)); }
  25% { transform: translate3d(var(--sw-x1), var(--sw-y1), 0) rotate(0deg); }
  54% { transform: translate3d(var(--sw-x2), var(--sw-y2), 0) rotate(var(--sw-tilt)); }
  78% { transform: translate3d(var(--sw-x3), var(--sw-y3), 0) rotate(0deg); }
}
@media (max-width: 767px) {
  .db-sw-field { grid-template-columns: 1fr; gap: 1rem; padding: 0.5rem 0; }
  .db-sw-slot { grid-column: 1 !important; margin-top: 0 !important; transform: none !important; }
  .db-sw-card { animation: none !important; transform: none !important; }
  .db-sw-orbit { display: none; }
}
@media (prefers-reduced-motion: reduce) {
  .db-sw-card { animation: none !important; transform: none !important; }
  .db-sw-slot { transition: none !important; transform: none !important; }
}
</style>
<script>(function(){
if(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
var init=function(){
  var field=document.querySelector('[data-sw-constellation]');
  if(!field || field.dataset.bound) return;
  field.dataset.bound='1';
  var slots=Array.from(field.querySelectorAll('.db-sw-slot'));
  var reset=function(){
    slots.forEach(function(s){
      s.style.setProperty('--bump-x','0px');
      s.style.setProperty('--bump-y','0px');
    });
  };
  slots.forEach(function(active){
    active.addEventListener('mouseenter',function(){
      if(window.innerWidth<768) return;
      var a=active.getBoundingClientRect();
      var ax=a.left+a.width/2, ay=a.top+a.height/2;
      slots.forEach(function(other){
        if(other===active){
          other.style.setProperty('--bump-x','0px');
          other.style.setProperty('--bump-y','-4px');
          return;
        }
        var b=other.getBoundingClientRect();
        var dx=(b.left+b.width/2)-ax, dy=(b.top+b.height/2)-ay;
        var dist=Math.hypot(dx,dy)||1;
        var push=Math.max(4, Math.min(18, 4200/dist));
        other.style.setProperty('--bump-x', ((dx/dist)*push).toFixed(1)+'px');
        other.style.setProperty('--bump-y', ((dy/dist)*push).toFixed(1)+'px');
      });
    });
  });
  field.addEventListener('mouseleave', reset);
};
if(document.readyState==='loading') document.addEventListener('DOMContentLoaded',init); else init();
document.addEventListener('therapy:navigate',init);
})();</script>"""

    software_card(sw) = Div(
        :class => "db-sw-slot $(sw.slot)",
        Div(
            :class => "db-card db-sw-card p-5 flex flex-col justify-between gap-3.5",
            Div(
                :class => "space-y-1.5",
                Div(
                    :class => "flex items-baseline justify-between gap-2",
                    H3(:class => "db-title text-base", sw.name),
                    Span(:class => "font-mono text-xs db-muted shrink-0", sw.org),
                ),
                P(:class => "db-body text-sm", sw.tagline),
            ),
            Div(
                :class => "flex items-center gap-4 pt-2 border-t border-[var(--hairline)] text-xs font-mono",
                isempty(sw.docs) ? nothing : A(
                    :href => sw.docs,
                    :target => "_blank",
                    :rel => "noopener noreferrer",
                    :class => "db-link",
                    "Docs ↗",
                ),
                A(
                    :href => sw.repo,
                    :target => "_blank",
                    :rel => "noopener noreferrer",
                    :class => "db-link",
                    "GitHub ↗",
                ),
            ),
        ),
    )

    () -> begin
        Div(
            :class => "space-y-20 sm:space-y-24",

            # 1. Hero: Researcher identity (left) + softly integrated WasmMakie visuals (right)
            Section(
                :class => "grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-8 items-center pt-2 sm:pt-4",

                # Left column
                Div(
                    :class => "lg:col-span-5 space-y-5",
                    P(
                        :class => "text-xs font-mono db-muted",
                        "Physics Ph.D. Candidate · UC Irvine · NIH F31 Fellow",
                    ),
                    Div(
                        :class => "space-y-2.5",
                        Div(
                            :class => "flex items-center gap-3.5",
                            CTLogoMark("w-11 h-11 sm:w-12 sm:h-12"),
                            H1(
                                :class => "db-display text-5xl sm:text-[3.4rem]",
                                "Dale Black",
                            ),
                        ),
                        P(
                            :class => "text-base sm:text-[1.06rem] text-[var(--text-2)] leading-snug",
                            "CT Simulation, ",
                            Span(:class => "db-serif-italic text-[1.15rem] text-[var(--text)]", "Material Decomposition"),
                            ", and Quantitative Imaging",
                        ),
                    ),
                    P(
                        :class => "db-lede text-[0.97rem]",
                        "I am a Physics Ph.D. candidate (2023 - exp. 2027) and ",
                        Strong(:class => "font-semibold text-[var(--text)]", "NIH F31 Fellow"),
                        " in the ",
                        A(
                            :href => "https://github.com/MolloiLab",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-link",
                            "Molloi Imaging Physics Laboratory",
                        ),
                        " at UC Irvine, advised by Prof. Sabee Molloi. I build open-source CT scanner simulations and 3D anatomy models, pair X-ray physics with machine learning to measure tissue composition from CT scans, and work on applying these measurements to large clinical imaging studies.",
                    ),
                    Div(
                        :class => "flex flex-wrap items-center gap-x-4 gap-y-1.5 text-xs font-mono db-muted",
                        Span("NIH F31 (1F31HL189241)"),
                        Span("·"),
                        A(
                            :href => "mailto:djblack@uci.edu",
                            :class => "no-underline hover:text-[var(--text)] transition-colors",
                            "djblack@uci.edu",
                        ),
                    ),
                    Div(
                        :class => "flex flex-wrap items-center gap-2.5 pt-2",
                        A(
                            :href => "#publications",
                            :class => "db-pill db-pill-accent",
                            "Publications",
                        ),
                        A(
                            :href => site_href("/software/"),
                            :class => "db-pill",
                            "Software →",
                        ),
                        A(
                            :href => "https://scholar.google.com/citations?user=rRdgNgQAAAAJ&hl=en",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "db-pill",
                            "Google Scholar ↗",
                        ),
                    ),
                ),

                # Right column: Softly integrated live WasmMakie visuals (stacked in shared grid cell so height never shifts)
                Div(
                    Symbol("data-viz-tabs") => "1",
                    :class => "lg:col-span-7 min-w-0 db-viz-bleed",
                    Div(
                        :class => "flex flex-wrap items-center justify-between gap-2 mb-2",
                        Div(
                            :role => "tablist",
                            Symbol("aria-label") => "Interactive research visualizations",
                            :class => "flex flex-wrap items-center gap-1",
                            Button(
                                :type => "button",
                                :role => "tab",
                                Symbol("aria-selected") => "true",
                                Symbol("data-viz-tab") => "tree",
                                Symbol("data-active") => "true",
                                :class => "db-viz-tab",
                                "3D Vascular Tree",
                            ),
                            Button(
                                :type => "button",
                                :role => "tab",
                                Symbol("aria-selected") => "false",
                                Symbol("data-viz-tab") => "ct",
                                Symbol("data-active") => "false",
                                :class => "db-viz-tab",
                                "Basis CT",
                            ),
                            Button(
                                :type => "button",
                                :role => "tab",
                                Symbol("aria-selected") => "false",
                                Symbol("data-viz-tab") => "mmd",
                                Symbol("data-active") => "false",
                                :class => "db-viz-tab",
                                "Material Decomposition",
                            ),
                        ),
                        A(
                            :href => site_href("/software/"),
                            :class => "text-[11px] font-mono db-muted hover:text-[var(--text)] no-underline transition-colors hidden sm:inline",
                            "Live in Julia ↗",
                        ),
                    ),
                    Div(
                        Symbol("data-viz-stack") => "1",
                        :style => "display:grid;align-items:center;",
                        Div(
                            Symbol("data-viz-panel") => "tree",
                            Symbol("aria-hidden") => "false",
                            :style => "grid-area:1/1;min-width:0;visibility:visible;opacity:1;pointer-events:auto;",
                            VesselTree3D(),
                        ),
                        Div(
                            Symbol("data-viz-panel") => "ct",
                            Symbol("aria-hidden") => "true",
                            :style => "grid-area:1/1;min-width:0;visibility:hidden;opacity:0;pointer-events:none;",
                            BasisCTSim(),
                        ),
                        Div(
                            Symbol("data-viz-panel") => "mmd",
                            Symbol("aria-hidden") => "true",
                            :style => "grid-area:1/1;min-width:0;visibility:hidden;opacity:0;pointer-events:none;",
                            MMDHeatmap(),
                        ),
                    ),
                ),
            ),

            # 2. Research Focus Pillars (strictly aligned via CSS subgrid)
            Section(
                :class => "db-divider pt-12 sm:pt-14 space-y-8",
                Div(
                    :class => "flex flex-wrap justify-between gap-x-6 gap-y-2",
                    :style => "align-items:flex-end;",
                    Div(
                        :class => "space-y-1.5",
                        P(:class => "db-eyebrow", "Research"),
                        H2(
                            :class => "db-title text-2xl sm:text-3xl",
                            "From X-Ray Physics to Clinical CT",
                        ),
                    ),
                    Span(
                        :class => "text-xs font-mono db-muted",
                        :title => "Chemical, Applied, and Materials Physics (ChAMP)",
                        "Physics (ChAMP) · Radiological Sciences · UC Irvine",
                    ),
                ),
                Div(
                    :class => "db-pillar-grid",
                    [
                        Div(
                            :class => "db-pillar",
                            Span(:class => "text-xs font-mono db-muted", p.index),
                            H3(:class => "db-title text-lg", p.title),
                            P(:class => "db-body text-[14.5px]", p.summary),
                        )
                        for p in RESEARCH_PILLARS
                    ]...,
                ),
            ),

            # 3. Highlighted Publications
            Section(
                :id => "publications",
                :class => "db-divider pt-12 sm:pt-14 space-y-7 scroll-mt-24",
                Div(
                    :class => "flex flex-wrap justify-between gap-x-6 gap-y-2",
                    :style => "align-items:flex-end;",
                    Div(
                        :class => "space-y-1.5",
                        P(:class => "db-eyebrow", "Publications"),
                        H2(:class => "db-title text-2xl sm:text-3xl", "Highlighted Publications"),
                    ),
                    A(
                        :href => "https://scholar.google.com/citations?user=rRdgNgQAAAAJ&hl=en",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        :class => "text-sm font-mono db-link",
                        "Full list on Google Scholar ↗",
                    ),
                ),
                Div(
                    [
                        Article(
                            :class => "db-pub-row grid grid-cols-1 sm:grid-cols-[4.25rem_minmax(0,1fr)] gap-y-1.5 sm:gap-x-6 items-baseline",
                            Span(
                                :class => "font-mono text-sm db-muted tabular-nums",
                                pub.year,
                            ),
                            Div(
                                :class => "space-y-1.5 min-w-0",
                                H3(
                                    :class => "text-[1.02rem] font-semibold leading-snug text-[var(--text)]",
                                    A(
                                        :href => pub.url,
                                        :target => "_blank",
                                        :rel => "noopener noreferrer",
                                        :class => "no-underline hover:text-[var(--accent)] transition-colors",
                                        pub.title,
                                    ),
                                ),
                                P(
                                    :class => "text-sm db-muted leading-relaxed",
                                    pub.authors_pre,
                                    Strong(:class => "font-semibold text-[var(--text)]", pub.me),
                                    pub.authors_post,
                                    Span(:class => "mx-1.5", "·"),
                                    Span(:class => "text-[var(--text-2)] font-medium", pub.venue),
                                    isempty(pub.status) ? nothing : Fragment(
                                        Span(:class => "mx-1.5", "·"),
                                        Span(:class => "font-mono text-xs text-[var(--text-2)]", pub.status),
                                    ),
                                ),
                                P(:class => "text-[13.5px] db-body", pub.summary),
                                Div(
                                    :class => "flex flex-wrap items-center gap-4 pt-0.5 text-xs font-mono",
                                    A(
                                        :href => pub.url,
                                        :target => "_blank",
                                        :rel => "noopener noreferrer",
                                        :class => "db-link",
                                        "Paper ↗",
                                    ),
                                    isempty(pub.code_url) ? nothing : A(
                                        :href => pub.code_url,
                                        :target => "_blank",
                                        :rel => "noopener noreferrer",
                                        :class => "db-link",
                                        "$(pub.code_label) ↗",
                                    ),
                                ),
                            ),
                        )
                        for pub in PUBLICATIONS
                    ]...,
                ),
            ),

            # 4. Highlighted Software (Playful floating 5-card constellation inspired by snapshot.show)
            Section(
                :id => "software",
                :class => "db-divider pt-12 sm:pt-14 space-y-6 scroll-mt-24",
                Div(
                    :class => "flex flex-wrap justify-between gap-x-6 gap-y-2",
                    :style => "align-items:flex-end;",
                    Div(
                        :class => "space-y-1.5",
                        P(:class => "db-eyebrow", "Open Source"),
                        H2(:class => "db-title text-2xl sm:text-3xl", "Highlighted Software"),
                    ),
                    A(
                        :href => site_href("/software/"),
                        :class => "text-sm font-mono db-link",
                        "Interactive Software Showcase →",
                    ),
                ),
                Div(
                    Symbol("data-sw-constellation") => "1",
                    :class => "db-sw-field",
                    RawHtml("""<div class="db-sw-orbit db-sw-orbit-a" aria-hidden="true"></div><div class="db-sw-orbit db-sw-orbit-b" aria-hidden="true"></div>"""),
                    [software_card(sw) for sw in SOFTWARE_CARDS]...,
                ),
                RawHtml(SOFTWARE_FIELD_ASSETS),
            ),
        )
    end
end
