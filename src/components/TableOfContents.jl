# TableOfContents.jl: Sticky right-hand Therapy page Table of Contents ("On This Page").
# Anchored at top: 6rem (header 4rem + main pt-8 2rem) so it loads in the exact sticky
# spot and stays pinned without shifting, with accurate scroll-spy across async notebooks.

const _DB_TOC_SCROLLSPY_JS = raw"""<script data-therapy-rerun>(function() {
  'use strict';

  function createController() {
    var activeId = null;
    var rafId = null;
    var clickLockId = null;
    var clickIdleTimer = null;
    var clickMaxTimer = null;
    var resizeObs = null;
    var items = [];
    var navEl = null;
    var bound = false;

    function getOffset() {
      var header = document.querySelector('.db-header');
      if (header && header.offsetParent !== null) {
        // Header bottom (~64px) + scroll-mt-24 margin (32px) + comfortable 32px hysteresis
        return Math.round(header.getBoundingClientRect().bottom + 64);
      }
      return 128;
    }

    function setActive(id) {
      if (!id || id === activeId) return;
      activeId = id;
      for (var i = 0; i < items.length; i++) {
        var it = items[i];
        var on = it.id === id;
        it.link.classList.toggle('db-toc-active', on);
        if (on) {
          it.link.setAttribute('aria-current', 'location');
        } else {
          it.link.removeAttribute('aria-current');
        }
      }
    }

    function releaseClickLock() {
      clickLockId = null;
      if (clickIdleTimer !== null) { clearTimeout(clickIdleTimer); clickIdleTimer = null; }
      if (clickMaxTimer !== null) { clearTimeout(clickMaxTimer); clickMaxTimer = null; }
    }

    function armIdleRelease() {
      if (clickIdleTimer !== null) clearTimeout(clickIdleTimer);
      clickIdleTimer = setTimeout(function() {
        releaseClickLock();
        schedule();
      }, 240);
    }

    function computeActive() {
      rafId = null;
      if (!items.length) return;
      if (clickLockId) {
        setActive(clickLockId);
        return;
      }

      var visible = [];
      for (var i = 0; i < items.length; i++) {
        var el = items[i].target;
        if (el && el.isConnected && el.offsetParent !== null) {
          visible.push(items[i]);
        }
      }
      if (!visible.length) return;

      var docHeight = document.documentElement.scrollHeight;
      var atBottom = window.scrollY > 0 && (window.innerHeight + window.scrollY >= docHeight - 12);
      if (atBottom) {
        setActive(visible[visible.length - 1].id);
        return;
      }

      var offset = getOffset();
      var chosen = visible[0].id;
      for (var k = 0; k < visible.length; k++) {
        var top = visible[k].target.getBoundingClientRect().top;
        if (top <= offset) {
          chosen = visible[k].id;
        } else {
          break;
        }
      }
      setActive(chosen);
    }

    function schedule() {
      if (clickLockId) { armIdleRelease(); return; }
      if (rafId !== null) return;
      rafId = window.requestAnimationFrame(computeActive);
    }

    function onScrollEnd() {
      if (clickLockId) { releaseClickLock(); schedule(); }
    }

    function onUserInterrupt() {
      if (clickLockId) { releaseClickLock(); schedule(); }
    }

    function onClick(e) {
      var link = e.target.closest('[data-db-toc-link]');
      if (!link || !navEl || !navEl.contains(link)) return;
      var id = link.getAttribute('data-db-toc-link');
      if (!id) return;
      releaseClickLock();
      clickLockId = id;
      setActive(id);
      armIdleRelease();
      clickMaxTimer = setTimeout(function() {
        releaseClickLock();
        schedule();
      }, 1800);
    }

    function onHashChange() {
      var h = window.location.hash ? decodeURIComponent(window.location.hash.slice(1)) : '';
      if (h) {
        for (var i = 0; i < items.length; i++) {
          if (items[i].id === h) { setActive(h); return; }
        }
      }
      schedule();
    }

    function destroy() {
      if (!bound) return;
      bound = false;
      window.removeEventListener('scroll', schedule);
      window.removeEventListener('scrollend', onScrollEnd);
      window.removeEventListener('resize', schedule);
      window.removeEventListener('hashchange', onHashChange);
      window.removeEventListener('wheel', onUserInterrupt);
      window.removeEventListener('touchstart', onUserInterrupt);
      if (navEl) navEl.removeEventListener('click', onClick);
      if (resizeObs) { resizeObs.disconnect(); resizeObs = null; }
      if (rafId !== null) { window.cancelAnimationFrame(rafId); rafId = null; }
      releaseClickLock();
      items = [];
      navEl = null;
      activeId = null;
    }

    function init() {
      destroy();
      navEl = document.querySelector('[data-db-toc]');
      if (!navEl) return;
      var links = navEl.querySelectorAll('[data-db-toc-link]');
      items = [];
      for (var i = 0; i < links.length; i++) {
        var id = links[i].getAttribute('data-db-toc-link');
        var target = id ? document.getElementById(id) : null;
        if (id && target) items.push({ id: id, link: links[i], target: target });
      }
      if (!items.length) return;
      bound = true;
      window.addEventListener('scroll', schedule, { passive: true });
      window.addEventListener('scrollend', onScrollEnd, { passive: true });
      window.addEventListener('resize', schedule, { passive: true });
      window.addEventListener('hashchange', onHashChange);
      window.addEventListener('wheel', onUserInterrupt, { passive: true });
      window.addEventListener('touchstart', onUserInterrupt, { passive: true });
      navEl.addEventListener('click', onClick);
      var mainEl = document.getElementById('page-content');
      if (mainEl && window.ResizeObserver) {
        resizeObs = new ResizeObserver(function() { schedule(); });
        resizeObs.observe(mainEl);
      }
      // Match initial hash if present, otherwise compute from scroll position
      var initialHash = window.location.hash ? decodeURIComponent(window.location.hash.slice(1)) : '';
      var matchedHash = false;
      if (initialHash) {
        for (var j = 0; j < items.length; j++) {
          if (items[j].id === initialHash) {
            setActive(initialHash);
            matchedHash = true;
            break;
          }
        }
      }
      if (!matchedHash) computeActive();
    }

    return { init: init, destroy: destroy };
  }

  if (!window.__dbToc) {
    window.__dbToc = createController();
    window.addEventListener('therapy:router:before-swap', function() {
      window.__dbToc.destroy();
    });
    window.addEventListener('therapy:router:loaded', function() {
      window.__dbToc.init();
    });
  }
  window.__dbToc.init();
})();</script>"""

function TableOfContents(sections::Vector{Tuple{String, String}})
    return Nav(
        Symbol("aria-label") => "On this page",
        Symbol("data-db-toc") => "",
        :class => "hidden lg:block db-toc-rail",
        P(
            :class =>
                "text-[11px] font-mono uppercase tracking-[0.12em] db-muted mb-2.5 pl-3.5",
            "On This Page",
        ),
        Div(
            :class => "db-toc-list space-y-0.5",
            [
                A(
                    :href => "#$(id)",
                    Symbol("data-db-toc-link") => id,
                    :class => "db-toc-link",
                    label,
                )
                for (id, label) in sections
            ]...,
        ),
        RawHtml(_DB_TOC_SCROLLSPY_JS),
    )
end

function PageWithTOC(sections::Vector{Tuple{String, String}}, content)
    return Div(
        :class => "lg:grid lg:grid-cols-[minmax(0,1fr)_12.5rem] lg:gap-10 items-start",
        Div(:class => "min-w-0", content),
        TableOfContents(sections),
    )
end
