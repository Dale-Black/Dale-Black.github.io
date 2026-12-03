# Layout.jl: Shared page shell for Dale Black's personal research and software site.
#
# Top bar:
#   - Wordmark ("Dale Black")
#   - Internal tabs: Research, Software, Blog
#   - Divider + clean external links (BasisSimulator, GroupTherapy, Vasculature)
#   - Google Scholar, GitHub, and DarkModeToggle() @island

const _SITE_NAV_ITEMS = [
    ("/", "Research"),
    ("/software/", "Software"),
    ("/blog/", "Blog"),
]

const _EXTERNAL_PILLS = [
    ("BasisSimulator", "https://molloilab.github.io/BasisSimulator.jl/"),
    ("GroupTherapy", "https://github.com/GroupTherapyOrg"),
    ("Vasculature", "https://molloilab.github.io/Vasculature.jl/"),
]

const _DB_GITHUB_SVG = """<svg class="w-[17px] h-[17px]" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 0c-6.626 0-12 5.373-12 12 0 5.302 3.438 9.8 8.207 11.387.599.111.793-.261.793-.577v-2.234c-3.338.726-4.033-1.416-4.033-1.416-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.839 1.237 1.839 1.237 1.07 1.834 2.807 1.304 3.492.997.107-.775.418-1.305.762-1.604-2.665-.305-5.467-1.334-5.467-5.931 0-1.311.469-2.381 1.236-3.221-.124-.303-.535-1.524.117-3.176 0 0 1.008-.322 3.301 1.23.957-.266 1.983-.399 3.003-.404 1.02.005 2.047.138 3.006.404 2.291-1.552 3.297-1.23 3.297-1.23.653 1.653.242 2.874.118 3.176.77.84 1.235 1.911 1.235 3.221 0 4.609-2.807 5.624-5.479 5.921.43.372.823 1.102.823 2.222v3.293c0 .319.192.694.801.576 4.765-1.589 8.199-6.086 8.199-11.386 0-6.627-5.373-12-12-12z"/></svg>"""

const _DB_SCHOLAR_SVG = """<svg class="w-[17px] h-[17px]" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 24a7 7 0 1 1 0-14 7 7 0 0 1 0 14zm0-24L0 9.5l4.838 3.94A8 8 0 0 1 12 9a8 8 0 0 1 7.162 4.44L24 9.5z"/></svg>"""

const _DB_MENU_SVG = """<svg class="w-[18px] h-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>"""

"""Resolve a site route path against the active `THERAPY_BASE` prefix."""
function site_href(path::AbstractString = "/")
    base = rstrip(get(ENV, "THERAPY_BASE", ""), '/')
    clean = startswith(path, "/") ? path : "/$(path)"
    return isempty(base) ? clean : "$(base)$(clean)"
end

function CTLogoMark(cls::AbstractString = "w-7 h-7")
    return RawHtml(
        """<svg class="$(cls) shrink-0 text-[var(--text)]" viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
  <rect x="24" y="74" width="52" height="14" rx="5" fill="var(--surface-2)" stroke="currentColor" stroke-width="5.5" stroke-linejoin="round"/>
  <rect x="13" y="10" width="74" height="68" rx="19" fill="var(--surface)" stroke="currentColor" stroke-width="5.5" stroke-linejoin="round"/>
  <circle cx="50" cy="44" r="22" fill="var(--accent)" stroke="currentColor" stroke-width="5"/>
  <circle cx="50" cy="44" r="11.5" fill="var(--bg)" stroke="currentColor" stroke-width="4.5"/>
  <rect x="37" y="54" width="26" height="8" rx="4" fill="var(--surface)" stroke="currentColor" stroke-width="4.5" stroke-linejoin="round"/>
</svg>""",
    )
end

function DaleWordmark()
    return NavLink(
        site_href("/"),
        Fragment(
            CTLogoMark("w-7 h-7"),
            Span(
                :class => "text-[1.03rem] font-semibold tracking-[-0.025em] text-[var(--text)]",
                "Dale Black",
            ),
        );
        class = "inline-flex items-center gap-2.5 no-underline hover:opacity-85 transition-opacity shrink-0",
        active_class = "",
    )
end

function Layout(content)
    return Div(
        :class => "min-h-screen flex flex-col relative transition-colors",
        # Quiet stationary atmospheric gradient backdrop behind all page content
        Div(
            :class => "db-ambient-bg",
            Symbol("aria-hidden") => "true",
        ),
        Header(
            Symbol("data-transition-persist") => "site-header",
            :class => "sticky top-0 z-40 h-16 px-4 sm:px-8 db-header",
            Div(
                :class =>
                    "max-w-7xl mx-auto h-full flex items-center justify-between gap-3",
                DaleWordmark(),
                Div(
                    :class => "flex items-center gap-1 sm:gap-1.5",
                    Nav(
                        Symbol("aria-label") => "Primary navigation",
                        :class => "hidden md:flex items-center gap-1",
                        [
                            NavLink(
                                site_href(path),
                                label;
                                class = "db-nav-link",
                                active_class = "db-nav-link-on",
                                inactive_class = "",
                                exact = (path == "/"),
                            )
                            for (path, label) in _SITE_NAV_ITEMS
                        ]...,
                    ),
                    Span(
                        Symbol("aria-hidden") => "true",
                        :class => "hidden lg:inline-block db-nav-divider",
                    ),
                    Div(
                        :class => "hidden lg:flex items-center gap-1.5 mr-1",
                        [
                            A(
                                :href => url,
                                :target => "_blank",
                                :rel => "noopener noreferrer",
                                :class => "db-nav-ext-pill",
                                Span(label),
                                Span(
                                    :class => "db-nav-ext-arrow",
                                    Symbol("aria-hidden") => "true",
                                    "↗",
                                ),
                            )
                            for (label, url) in _EXTERNAL_PILLS
                        ]...,
                    ),
                    A(
                        :href => "https://scholar.google.com/citations?user=rRdgNgQAAAAJ&hl=en",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        Symbol("aria-label") => "Dale Black on Google Scholar",
                        :title => "Google Scholar",
                        :class => "db-icon-btn",
                        RawHtml(_DB_SCHOLAR_SVG),
                    ),
                    A(
                        :href => "https://github.com/Dale-Black",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        Symbol("aria-label") => "Dale Black on GitHub",
                        :title => "GitHub",
                        :class => "db-icon-btn",
                        RawHtml(_DB_GITHUB_SVG),
                    ),
                    Div(
                        Symbol("data-transition-persist") => "dark-mode-toggle",
                        :class => "contents",
                        DarkModeToggle(),
                    ),
                    # Mobile navigation menu
                    Details(
                        Symbol("data-mobile-nav") => "",
                        :class => "relative lg:hidden",
                        Summary(
                            Symbol("aria-label") => "Open navigation menu",
                            :class => "db-icon-btn cursor-pointer",
                            RawHtml(_DB_MENU_SVG),
                        ),
                        Div(
                            :class =>
                                "db-glass absolute right-0 top-full mt-2.5 w-56 p-2 flex flex-col gap-1 z-50",
                            [
                                NavLink(
                                    site_href(path),
                                    label;
                                    class = "db-nav-link w-full justify-start",
                                    active_class = "db-nav-link-on",
                                    inactive_class = "",
                                    exact = (path == "/"),
                                )
                                for (path, label) in _SITE_NAV_ITEMS
                            ]...,
                            Div(:class => "my-1.5 border-t border-[var(--hairline)]"),
                            [
                                A(
                                    :href => url,
                                    :target => "_blank",
                                    :rel => "noopener noreferrer",
                                    :class => "db-nav-ext-pill w-full justify-between",
                                    Span(label),
                                    Span(
                                        :class => "db-nav-ext-arrow",
                                        Symbol("aria-hidden") => "true",
                                        "↗",
                                    ),
                                )
                                for (label, url) in _EXTERNAL_PILLS
                            ]...,
                        ),
                    ),
                ),
            ),
        ),
        MainEl(
            :id => "page-content",
            :class => "relative z-10 flex-1 w-full max-w-7xl mx-auto px-4 sm:px-8 pt-8 pb-24",
            content,
        ),
        Footer(
            :class => "relative z-10 border-t border-[var(--hairline)] px-4 sm:px-8 py-8",
            Div(
                :class =>
                    "max-w-7xl mx-auto flex flex-col sm:flex-row flex-wrap gap-x-6 gap-y-2.5 items-start sm:items-center justify-between text-sm db-muted",
                Div(
                    :class => "flex flex-wrap items-center gap-x-3 gap-y-1",
                    Span(:class => "font-medium text-[var(--text)]", "Dale Black"),
                    Span("·"),
                    Span("UC Irvine"),
                    Span("·"),
                    A(
                        :href => "mailto:djblack@uci.edu",
                        :class => "no-underline hover:text-[var(--text)] transition-colors font-mono text-xs",
                        "djblack@uci.edu",
                    ),
                ),
                Div(
                    :class => "flex flex-wrap items-center gap-4 text-xs sm:text-sm",
                    A(
                        :href => "https://scholar.google.com/citations?user=rRdgNgQAAAAJ&hl=en",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        :class => "no-underline hover:text-[var(--text)] transition-colors",
                        "Scholar",
                    ),
                    A(
                        :href => "https://github.com/Dale-Black",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        :class => "no-underline hover:text-[var(--text)] transition-colors",
                        "GitHub",
                    ),
                    A(
                        :href => "https://github.com/MolloiLab",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        :class => "no-underline hover:text-[var(--text)] transition-colors",
                        "MolloiLab",
                    ),
                    A(
                        :href => "https://github.com/GroupTherapyOrg",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        :class => "no-underline hover:text-[var(--text)] transition-colors",
                        "GroupTherapyOrg",
                    ),
                ),
            ),
        ),
        RawHtml(
            """<script>(function(){
document.addEventListener('click',function(e){
  var menu=document.querySelector('[data-mobile-nav]');
  if(menu&&menu.open&&(!menu.contains(e.target)||e.target.closest('[data-mobile-nav] a')))menu.removeAttribute('open');
  var tabBtn=e.target.closest('[data-viz-tab]');
  if(tabBtn){
    var group=tabBtn.closest('[data-viz-tabs]');
    if(group){
      var target=tabBtn.getAttribute('data-viz-tab');
      group.querySelectorAll('[data-viz-tab]').forEach(function(b){
        var on=b===tabBtn;
        b.setAttribute('data-active',on?'true':'false');
        b.setAttribute('aria-selected',on?'true':'false');
      });
      var stacked=!!group.querySelector('[data-viz-stack]');
      group.querySelectorAll('[data-viz-panel]').forEach(function(p){
        var show=p.getAttribute('data-viz-panel')===target;
        if(stacked){
          p.style.visibility=show?'visible':'hidden';
          p.style.opacity=show?'1':'0';
          p.style.pointerEvents=show?'auto':'none';
          p.setAttribute('aria-hidden',show?'false':'true');
        }else{
          p.style.display=show?'':'none';
        }
        if(show&&p.dataset.vizPainted!=='1'){
          p.dataset.vizPainted='1';
          var r=p.querySelector('input[type="range"]');
          if(r)r.dispatchEvent(new Event('input',{bubbles:true}));
        }
      });
    }
  }
});
document.addEventListener('keydown',function(e){
  var menu=document.querySelector('[data-mobile-nav]');
  if(e.key==='Escape'&&menu&&menu.open){menu.removeAttribute('open');var s=menu.querySelector('summary');if(s)s.focus();}
});
function bindOrbit3D(){
  document.querySelectorAll('[data-orbit3d]').forEach(function(root){
    if(root.dataset.orbitBound==='1')return;
    var canvas=root.querySelector('canvas');
    var azEl=root.querySelector('[data-orbit-az]');
    var elEl=root.querySelector('[data-orbit-el]');
    var zmEl=root.querySelector('[data-orbit-zoom]');
    if(!canvas||!azEl||!elEl)return;
    root.dataset.orbitBound='1';
    var drag=null;
    canvas.addEventListener('pointerdown',function(e){
      if(e.button!==0&&e.pointerType==='mouse')return;
      if(canvas.setPointerCapture)try{canvas.setPointerCapture(e.pointerId);}catch(_){}
      drag={id:e.pointerId,x:e.clientX,y:e.clientY,az:Number(azEl.value)||0,el:Number(elEl.value)||20};
    });
    canvas.addEventListener('pointermove',function(e){
      if(!drag||e.pointerId!==drag.id)return;
      var dx=e.clientX-drag.x,dy=e.clientY-drag.y;
      var naz=Math.round((drag.az-dx*0.65)%360);
      if(naz<0)naz+=360;
      var nel=Math.max(-80,Math.min(80,Math.round(drag.el+dy*0.55)));
      if(String(naz)!==azEl.value){azEl.value=String(naz);azEl.dispatchEvent(new Event('input',{bubbles:true}));}
      if(String(nel)!==elEl.value){elEl.value=String(nel);elEl.dispatchEvent(new Event('input',{bubbles:true}));}
    });
    function endDrag(e){if(drag&&e.pointerId===drag.id)drag=null;}
    canvas.addEventListener('pointerup',endDrag);
    canvas.addEventListener('pointercancel',endDrag);
    if(zmEl){
      canvas.addEventListener('wheel',function(e){
        e.preventDefault();
        var cur=Number(zmEl.value)||100;
        var next=Math.max(60,Math.min(160,Math.round(cur+(e.deltaY>0?-8:8))));
        if(String(next)!==zmEl.value){zmEl.value=String(next);zmEl.dispatchEvent(new Event('input',{bubbles:true}));}
      },{passive:false});
    }
    var resetBtn=root.querySelector('[data-orbit-reset]');
    if(resetBtn){
      resetBtn.addEventListener('click',function(){
        [azEl,elEl,zmEl].forEach(function(inp){
          if(!inp)return;
          var def=inp.getAttribute('data-default');
          if(def!==null){inp.value=def;inp.dispatchEvent(new Event('input',{bubbles:true}));}
        });
      });
    }
  });
}
if(document.readyState==='loading'){document.addEventListener('DOMContentLoaded',bindOrbit3D);}else{bindOrbit3D();}
new MutationObserver(bindOrbit3D).observe(document.documentElement,{childList:true,subtree:true});
})();</script>""",
        ),
    )
end
