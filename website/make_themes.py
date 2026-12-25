"""Build the 4 local theme previews from public/index.html.

Does not change public/index.html or repo/. Writes:
  public/preview-1-obsidian.html  (dark navy + gold)
  public/preview-2-ivory.html     (light ivory + navy/gold, serif)
  public/preview-3-aurora.html    (dark glass + aurora gradients)
  public/preview-4-terminal.html  (black/green terminal)
"""

import os
import re

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "public", "index.html")
OUT_DIR = os.path.join(ROOT, "public")


def esc(cls):
    return cls.replace("/", r"\/").replace(":", r"\:")


BG_MAP = [
    ("bg-white", "--t-surface"),
    ("bg-gray-50", "--t-surface2"),
    ("bg-gray-50/80", "--t-surface2"),
    ("bg-gray-50/50", "--t-surface2"),
    ("bg-gray-100", "--t-surface3"),
    ("bg-gray-200", "--t-surface3"),
    ("bg-gray-300", "--t-surface3"),
    ("bg-gray-800", "--t-surface3"),
    ("bg-blue-50", "--t-accent-soft"),
    ("bg-blue-50/40", "--t-accent-soft"),
    ("bg-blue-50/50", "--t-accent-soft"),
    ("bg-blue-100", "--t-accent-soft"),
    ("bg-blue-200", "--t-accent-soft"),
    ("bg-blue-900/60", "--t-header-chip"),
    ("bg-blue-950", "--t-header-chip"),
    ("bg-blue-800", "--t-header-chip-border"),
    ("bg-govNavy", "--t-brand"),
    ("bg-govNavyHover", "--t-brand-hover"),
    ("bg-govNavy/85", "--t-brand"),
    ("bg-passBg", "--t-pass-bg"),
    ("bg-passGreen", "--t-pass-strong"),
    ("bg-green-50", "--t-pass-bg"),
    ("bg-green-50/10", "--t-pass-bg"),
    ("bg-green-50/20", "--t-pass-bg"),
    ("bg-green-50/50", "--t-pass-bg"),
    ("bg-green-600", "--t-pass-strong"),
    ("bg-green-700", "--t-pass-strong"),
    ("bg-failBg", "--t-fail-bg"),
    ("bg-failRed", "--t-fail-strong"),
    ("bg-red-50/10", "--t-fail-bg"),
    ("bg-red-50/20", "--t-fail-bg"),
    ("bg-red-50/50", "--t-fail-bg"),
    ("bg-red-50/80", "--t-fail-bg"),
    ("bg-red-100", "--t-fail-bg"),
    ("bg-red-400", "--t-fail"),
    ("bg-red-900", "--t-fail-strong"),
    ("bg-amber-50", "--t-warn-bg"),
    ("bg-amber-50/20", "--t-warn-bg"),
    ("bg-amber-100", "--t-warn-bg"),
    ("bg-amber-400", "--t-gold"),
]

BORDER_MAP = [
    ("border-gray-100", "--t-border"),
    ("border-gray-200", "--t-border"),
    ("border-gray-300", "--t-border"),
    ("border-govNavy", "--t-accent-border"),
    ("border-green-200", "--t-pass-border"),
    ("border-green-300", "--t-pass-border"),
    ("border-red-200", "--t-fail-border"),
    ("border-red-300", "--t-fail-border"),
    ("border-red-700", "--t-fail-border"),
    ("border-amber-200", "--t-warn-border"),
    ("border-blue-800", "--t-header-chip-border"),
    ("border-blue-900", "--t-header-chip-border"),
    ("border-blue-200", "--t-border-strong"),
]

TEXT_MAP = [
    ("text-gray-900", "--t-text"),
    ("text-gray-800", "--t-text"),
    ("text-gray-700", "--t-text"),
    ("text-gray-600", "--t-text2"),
    ("text-gray-500", "--t-mute"),
    ("text-gray-400", "--t-dim"),
    ("text-gray-300", "--t-dim"),
    ("text-gray-100", "--t-text"),
    ("text-govNavy", "--t-accent"),
    ("text-govGold", "--t-gold"),
    ("text-passGreen", "--t-pass"),
    ("text-green-700", "--t-pass"),
    ("text-failRed", "--t-fail"),
    ("text-red-950", "--t-fail"),
    ("text-red-800", "--t-fail"),
    ("text-red-700", "--t-fail"),
    ("text-amber-800", "--t-warn"),
    ("text-amber-900", "--t-warn"),
    ("text-amber-600", "--t-warn"),
    ("text-amber-300", "--t-gold"),
    ("text-blue-800", "--t-link"),
    ("text-blue-400", "--t-link"),
    ("text-blue-200", "--t-header-muted"),
]

HOVER_MAP = [
    ("hover:bg-gray-100", "background", "--t-surface3"),
    ("hover:bg-gray-50", "background", "--t-surface2"),
    ("hover:bg-gray-50/80", "background", "--t-surface2"),
    ("hover:bg-gray-300", "background", "--t-surface3"),
    ("hover:bg-blue-50/40", "background", "--t-accent-soft"),
    ("hover:bg-blue-800", "background", "--t-surface3"),
    ("hover:bg-govNavyHover", "background", "--t-brand-hover"),
    ("hover:bg-green-700", "background", "--t-pass-strong"),
    ("hover:text-govNavy", "color", "--t-accent"),
    ("hover:border-govNavy", "border-color", "--t-accent-border"),
]


def build_mapping_css():
    out = []
    for cls, var in BG_MAP:
        out.append(f"html body .{esc(cls)}{{background:var({var}) !important;}}")
    for cls, var in BORDER_MAP:
        out.append(f"html body .{esc(cls)}{{border-color:var({var}) !important;}}")
    for cls, var in TEXT_MAP:
        out.append(f"html body .{esc(cls)}{{color:var({var}) !important;}}")
    for cls, prop, var in HOVER_MAP:
        out.append(f"html body .{esc(cls)}:hover{{{prop}:var({var}) !important;}}")
    out.append(r"html body .divide-gray-100 > *{border-color:var(--t-border) !important;}")
    out.append(r"html body .divide-gray-100{border-color:var(--t-border) !important;}")
    return "\n".join(out)


SHARED_CSS = r"""
/* ============ THEME CORE ============ */
*{ scrollbar-width: thin; scrollbar-color: var(--t-scroll) transparent; }
::-webkit-scrollbar{ width: 10px; height: 10px; }
::-webkit-scrollbar-track{ background: transparent; }
::-webkit-scrollbar-thumb{ background: var(--t-scroll); border-radius: 8px; border: 2px solid transparent; background-clip: padding-box; }
html{ background: var(--t-bg) !important; }
html body{ background: transparent !important; color: var(--t-text) !important; font-family: var(--t-font) !important; }
html body h1, html body h2, html body h3{ font-family: var(--t-head-font); }

/* ============ HEADER ============ */
body > header{ background: var(--t-header-bg) !important; border-bottom-color: var(--t-header-border) !important; box-shadow: var(--t-header-shadow, none) !important; position: relative; z-index: 5; background-size: 180% 100% !important; animation: tHeader 22s ease-in-out infinite; }
body > header .text-white, body > header .text-gray-100{ color: #ffffff !important; }
body > header .text-gray-300{ color: var(--t-header-muted) !important; }
body > header .text-blue-200{ color: var(--t-header-muted) !important; }
body > header .bg-blue-950, body > header .bg-blue-900\/60{ background: var(--t-header-chip) !important; border-color: var(--t-header-chip-border) !important; }
body > header .hover\:bg-blue-800:hover{ background: var(--t-surface3) !important; }

/* ============ SIDEBAR ============ */
html body aside.bg-white{ background: var(--t-sidebar-bg) !important; border-right-color: var(--t-border) !important; backdrop-filter: blur(var(--t-blur)); }
html body .sidebar-active{ background: var(--t-active-bg) !important; color: var(--t-active-text) !important; box-shadow: var(--t-active-glow, none) !important; position: relative; }
html body .sidebar-active::before{ content:""; position:absolute; left:0; top:18%; bottom:18%; width:3px; border-radius:4px; background: var(--t-active-bar, var(--t-accent)); }

/* ============ CARDS / SURFACES ============ */
html body .card-shadow, html body .dossier-card{ border-radius: var(--t-radius, 14px) !important; box-shadow: var(--t-card-shadow) !important; border-color: var(--t-border); transition: transform .22s ease, box-shadow .22s ease, border-color .22s ease; }
html body .dossier-card{ background: var(--t-surface) !important; }
html body .card-shadow{ backdrop-filter: blur(var(--t-blur)); }
html body .card-shadow:hover, html body .dossier-card:hover{ transform: translateY(-3px); box-shadow: var(--t-card-shadow-hover) !important; border-color: var(--t-border-strong) !important; }
html body .check-tile{ background: var(--t-surface2) !important; border-color: var(--t-border) !important; }
html body .check-tile:hover{ border-color: var(--t-accent-border) !important; background: var(--t-surface3) !important; }
html body .check-tile .check-name{ color: var(--t-text) !important; }
html body .check-tile .check-meta{ color: var(--t-mute) !important; }
html body .check-tile .check-observed{ color: var(--t-text2) !important; border-top-color: var(--t-border) !important; }
html body .check-tile .sec-badge{ background: var(--t-brand) !important; }
html body .stat-strip .stat-cell{ background: var(--t-surface2) !important; border-color: var(--t-border) !important; }
html body .stat-strip .stat-lbl{ color: var(--t-dim) !important; }
html body .chip-pass{ background: var(--t-pass-bg) !important; color: var(--t-pass) !important; border-color: var(--t-pass-border) !important; }
html body .chip-fail{ background: var(--t-fail-bg) !important; color: var(--t-fail) !important; border-color: var(--t-fail-border) !important; }
html body .chip-warn{ background: var(--t-warn-bg) !important; color: var(--t-warn) !important; border-color: var(--t-warn-border) !important; }
html body .chip-neutral{ background: var(--t-surface3) !important; color: var(--t-mute) !important; border-color: var(--t-border) !important; }
html body main > section > div.card-shadow, html body main > section > .space-y-6 > div.card-shadow{ border-radius: var(--t-radius, 14px) !important; }

/* ============ KPI ACCENT HAIRLINE ============ */
html body main #pane-overview > .grid > .card-shadow{ position: relative; overflow: hidden; }
html body main #pane-overview > .grid > .card-shadow::before{ content:""; position:absolute; left:0; right:0; top:0; height:3px; background: linear-gradient(90deg, transparent, var(--t-accent), var(--t-accent-2, var(--t-accent)), transparent); opacity:.9; }
html body #dyn-kpi-total, html body #dyn-kpi-pass, html body #dyn-kpi-fail, html body #dyn-kpi-inspectors, html body #dyn-kpi-compounding, html body #dyn-kpi-rate{ font-variant-numeric: tabular-nums; }
html body .t-bump{ animation: tBump .6s cubic-bezier(.2,.9,.3,1.4); }

/* ============ BUTTONS / TABS ============ */
html body button, html body .transition{ transition-property: background-color, color, border-color, box-shadow, transform, opacity; }
html body button:active{ transform: scale(.985); }

/* ============ MODALS / OVERLAYS ============ */
html body #auth-screen{ background: var(--t-overlay) !important; backdrop-filter: blur(10px); }
html body .modal-backdrop{ background: var(--t-modal-overlay, rgba(3,6,12,.72)) !important; backdrop-filter: blur(6px); }
html body #notifications-drawer{ box-shadow: var(--t-card-shadow-hover) !important; }
html body #modal-body{ background: var(--t-bg2) !important; }
html body .leaflet-popup-content-wrapper, html body .leaflet-popup-tip{ background: var(--t-surface) !important; color: var(--t-text) !important; }
html body .leaflet-popup-content div[style*="color:#0F2B5B"]{ color: var(--t-accent) !important; }
html body .leaflet-popup-content div[style*="color:#475569"]{ color: var(--t-text2) !important; }
html body .leaflet-popup-content div[style*="color:#94A3B8"]{ color: var(--t-dim) !important; }
html body .leaflet-container{ background: var(--t-bg2) !important; }

/* ============ ENTRANCE ANIMATIONS ============ */
@keyframes tRise{ from{ opacity:0; transform: translateY(16px) scale(.985); } to{ opacity:1; transform: translateY(0) scale(1); } }
@keyframes tRiseSoft{ from{ opacity:0; transform: translateY(8px); } to{ opacity:1; transform: none; } }
@keyframes tBump{ 0%{ transform: scale(1); } 35%{ transform: scale(1.12); } 100%{ transform: scale(1); } }
@keyframes tHeader{ 0%,100%{ background-position: 0% 50%; } 50%{ background-position: 100% 50%; } }
@keyframes tBlink{ 0%,49%{ opacity:1; } 50%,100%{ opacity:0; } }
@keyframes tFloatA{ 0%,100%{ transform: translate3d(0,0,0) scale(1); } 50%{ transform: translate3d(6vw,4vh,0) scale(1.12); } }
@keyframes tFloatB{ 0%,100%{ transform: translate3d(0,0,0) scale(1.05); } 50%{ transform: translate3d(-5vw,-3vh,0) scale(.92); } }
@keyframes tFloatC{ 0%,100%{ transform: translate3d(0,0,0) scale(.95); } 50%{ transform: translate3d(4vw,-5vh,0) scale(1.15); } }
@keyframes tScan{ 0%{ transform: translateY(-30vh); } 100%{ transform: translateY(120vh); } }
.t-rise{ animation: tRise var(--t-dur, .6s) cubic-bezier(.2,.75,.2,1) both; animation-delay: var(--td, 0ms); }
tbody tr.t-row{ animation: tRiseSoft .45s ease both; animation-delay: var(--td, 0ms); }

#t-bg{ position: fixed; inset: 0; z-index: -1; overflow: hidden; pointer-events: none; background: var(--t-bg); }
#t-bg span{ position: absolute; display: block; border-radius: 50%; }
#t-glow{ position: fixed; inset: 0; z-index: -1; pointer-events: none; background: var(--t-cursor-glow, none); opacity: 0; transition: opacity .5s ease; }
body.t-pointer #t-glow{ opacity: 1; }

@media (prefers-reduced-motion: reduce){
  .t-rise, tbody tr.t-row, body > header, .t-bump{ animation: none !important; }
  #t-bg span, #t-bg .scan, #t-bg .flicker{ animation: none !important; }
}
"""


THEMES = [
    {
        "file": "preview-1-obsidian.html",
        "label": "Theme 1 - Obsidian Gold",
        "vars": {
            "--t-bg": "#070b13",
            "--t-bg2": "#0b1322",
            "--t-surface": "rgba(17, 27, 45, .72)",
            "--t-surface2": "rgba(255, 255, 255, .035)",
            "--t-surface3": "rgba(255, 255, 255, .075)",
            "--t-border": "rgba(255, 255, 255, .09)",
            "--t-border-strong": "rgba(240, 195, 106, .5)",
            "--t-text": "#eef2f9",
            "--t-text2": "#c4cedf",
            "--t-mute": "#93a1b8",
            "--t-dim": "#6d7c96",
            "--t-accent": "#f1c46e",
            "--t-accent-2": "#8ab4ff",
            "--t-accent-soft": "rgba(138, 180, 255, .10)",
            "--t-accent-border": "rgba(240, 195, 106, .55)",
            "--t-gold": "#f5cd7c",
            "--t-gold-soft": "rgba(240, 195, 106, .12)",
            "--t-pass": "#4ade80",
            "--t-pass-strong": "#15803d",
            "--t-pass-bg": "rgba(34, 197, 94, .12)",
            "--t-pass-border": "rgba(74, 222, 128, .35)",
            "--t-fail": "#fb7185",
            "--t-fail-strong": "#be123c",
            "--t-fail-bg": "rgba(244, 63, 94, .12)",
            "--t-fail-border": "rgba(251, 113, 133, .38)",
            "--t-warn": "#fbbf24",
            "--t-warn-bg": "rgba(245, 158, 11, .12)",
            "--t-warn-border": "rgba(251, 191, 36, .34)",
            "--t-brand": "linear-gradient(135deg, #1d3c74, #0f2b5b)",
            "--t-brand-hover": "linear-gradient(135deg, #25509b, #163870)",
            "--t-header-bg": "linear-gradient(110deg, #081733 0%, #0e2a58 45%, #0a1f45 100%)",
            "--t-header-border": "rgba(240, 195, 106, .4)",
            "--t-header-shadow": "0 10px 30px -18px rgba(0, 0, 0, .8)",
            "--t-header-muted": "#b9cdf3",
            "--t-header-chip": "rgba(8, 20, 44, .7)",
            "--t-header-chip-border": "rgba(138, 180, 255, .3)",
            "--t-link": "#9cc2ff",
            "--t-overlay": "rgba(3, 6, 12, .88)",
            "--t-modal-overlay": "rgba(3, 6, 12, .72)",
            "--t-sidebar-bg": "linear-gradient(180deg, rgba(11, 18, 32, .92), rgba(8, 13, 24, .92))",
            "--t-active-bg": "linear-gradient(90deg, rgba(240, 195, 106, .22), rgba(240, 195, 106, .04))",
            "--t-active-text": "#ffe1a3",
            "--t-active-bar": "#f1c46e",
            "--t-active-glow": "inset 0 0 0 1px rgba(240, 195, 106, .32), 0 10px 26px -14px rgba(240, 195, 106, .45)",
            "--t-card-shadow": "0 1px 0 rgba(255, 255, 255, .04) inset, 0 16px 36px -24px rgba(0, 0, 0, .85)",
            "--t-card-shadow-hover": "0 0 0 1px rgba(240, 195, 106, .28), 0 24px 46px -22px rgba(0, 0, 0, .9), 0 0 34px -14px rgba(240, 195, 106, .4)",
            "--t-radius": "14px",
            "--t-blur": "10px",
            "--t-font": "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif",
            "--t-head-font": "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif",
            "--t-scroll": "rgba(240, 195, 106, .45)",
            "--t-cursor-glow": "radial-gradient(520px circle at var(--mx, 50%) var(--my, 20%), rgba(240, 195, 106, .10), rgba(138, 180, 255, .06) 40%, transparent 70%)",
            "--t-dur": ".6s",
        },
        "markup": '<span class="b1"></span><span class="b2"></span><span class="grid"></span>',
        "css": r"""
#t-bg{ background: radial-gradient(1200px 700px at 50% 0%, #0c1630 0%, #070b13 60%); }
#t-bg .b1{ width: 60vw; height: 60vw; left: -18vw; top: -22vw; background: radial-gradient(circle, rgba(30, 64, 130, .5), transparent 65%); filter: blur(30px); animation: tFloatA 26s ease-in-out infinite; }
#t-bg .b2{ width: 52vw; height: 52vw; right: -16vw; bottom: -22vw; background: radial-gradient(circle, rgba(240, 195, 106, .16), transparent 62%); filter: blur(30px); animation: tFloatB 32s ease-in-out infinite; }
#t-bg .grid{ inset: 0; border-radius: 0; position: absolute; background-image: linear-gradient(rgba(255,255,255,.035) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,.035) 1px, transparent 1px); background-size: 64px 64px; mask-image: radial-gradient(900px 520px at 50% 0%, #000 20%, transparent 75%); -webkit-mask-image: radial-gradient(900px 520px at 50% 0%, #000 20%, transparent 75%); }
main h2{ position: relative; display: inline-block; padding-bottom: 6px; }
main h2::after{ content:""; position:absolute; left:0; bottom:0; height:2px; width:100%; transform-origin:left; background: linear-gradient(90deg, #f1c46e, rgba(138,180,255,.6), transparent); animation: tUnderline .9s cubic-bezier(.2,.75,.2,1) both; }
@keyframes tUnderline{ from{ transform: scaleX(0); opacity:0; } to{ transform: scaleX(1); opacity:1; } }
html body #dyn-kpi-total, html body #dyn-kpi-inspectors{ text-shadow: 0 0 26px rgba(240, 195, 106, .35); }
html body .bg-govNavy{ color: #fff !important; }
/* inline-styled dark modal fixes */
html body #full-report-modal div[style*="background:white"], html body #photo-viewer-modal div[style*="background:white"], html body #full-report-modal div[style*="background:white"]{ background: #101a2e !important; border-color: rgba(255,255,255,.1) !important; }
html body #full-report-modal div[style*="background:#FAFAFA"], html body #full-report-modal div[style*="background:rgb(250, 250, 250)"]{ background: transparent !important; }
html body #full-report-modal div[style*="border:1px solid #e2e8f0"], html body #full-report-modal div[style*="border:1px solid #f1f5f9"], html body #full-report-modal div[style*="border:1px solid #F1F5F9"]{ border-color: rgba(255,255,255,.1) !important; }
html body #full-report-modal div[style*="background:#FEF2F2"]{ background: rgba(244,63,94,.12) !important; }
html body #full-report-modal div[style*="background:#F0FDF4"]{ background: rgba(34,197,94,.12) !important; }
html body #full-report-modal div[style*="background:#FFFBEB"]{ background: rgba(245,158,11,.12) !important; }
html body #full-report-modal span[style*="color:#334155"], html body #full-report-modal div[style*="color:#64748B"], html body #full-report-modal div[style*="color:#94A3B8"], html body #full-report-modal span[style*="color:#94A3B8"]{ color: #a9b6cb !important; }
html body #full-report-modal h3[style*="color:#0F2B5B"], html body #photo-viewer-modal span[style*="color:#0F2B5B"]{ color: #f1c46e !important; }
html body #photo-viewer-modal div[style*="background:#f8fafc"]{ background: #0b1322 !important; border-color: rgba(255,255,255,.1) !important; }
html body #full-report-modal span[style*="color:#B91C1C"]{ color: #fb7185 !important; }
html body #full-report-modal span[style*="color:#15803D"]{ color: #4ade80 !important; }
html body #full-report-modal span[style*="color:#B45309"]{ color: #fbbf24 !important; }
""",
    },
    {
        "file": "preview-2-ivory.html",
        "label": "Theme 2 - Ivory Sovereign (light)",
        "vars": {
            "--t-bg": "#f6f1e6",
            "--t-bg2": "#faf5ea",
            "--t-surface": "#fffdf8",
            "--t-surface2": "#faf5ea",
            "--t-surface3": "#f1e8d8",
            "--t-border": "#e4d9c3",
            "--t-border-strong": "#c9a45c",
            "--t-text": "#1c2434",
            "--t-text2": "#3c4658",
            "--t-mute": "#78716c",
            "--t-dim": "#9a9384",
            "--t-accent": "#14305f",
            "--t-accent-2": "#b07a1c",
            "--t-accent-soft": "rgba(20, 48, 95, .07)",
            "--t-accent-border": "#14305f",
            "--t-gold": "#a26a12",
            "--t-gold-soft": "#f7ecd4",
            "--t-pass": "#15803d",
            "--t-pass-strong": "#15803d",
            "--t-pass-bg": "#e8f6ec",
            "--t-pass-border": "#b7dfc2",
            "--t-fail": "#b91c1c",
            "--t-fail-strong": "#b91c1c",
            "--t-fail-bg": "#fbe9e7",
            "--t-fail-border": "#efc0b8",
            "--t-warn": "#a15c07",
            "--t-warn-bg": "#fdf3dc",
            "--t-warn-border": "#ecd39a",
            "--t-brand": "linear-gradient(135deg, #0f2b5b, #1c4079)",
            "--t-brand-hover": "linear-gradient(135deg, #163870, #27508f)",
            "--t-header-bg": "linear-gradient(110deg, #0b234b 0%, #123468 55%, #0f2b5b 100%)",
            "--t-header-border": "#b98a33",
            "--t-header-shadow": "0 8px 24px -18px rgba(15, 43, 91, .55)",
            "--t-header-muted": "#cfdcf5",
            "--t-header-chip": "rgba(6, 20, 46, .55)",
            "--t-header-chip-border": "rgba(255, 255, 255, .22)",
            "--t-link": "#1d4ed8",
            "--t-overlay": "rgba(8, 20, 42, .72)",
            "--t-modal-overlay": "rgba(20, 30, 50, .55)",
            "--t-sidebar-bg": "linear-gradient(180deg, #fffdf8, #faf5ea)",
            "--t-active-bg": "linear-gradient(90deg, #14305f, #1d3f78)",
            "--t-active-text": "#ffffff",
            "--t-active-bar": "#c8963e",
            "--t-active-glow": "0 10px 22px -12px rgba(20, 48, 95, .55)",
            "--t-card-shadow": "0 1px 2px rgba(60, 45, 20, .05), 0 14px 30px -22px rgba(60, 45, 20, .28)",
            "--t-card-shadow-hover": "0 2px 4px rgba(60, 45, 20, .06), 0 24px 42px -22px rgba(60, 45, 20, .36)",
            "--t-radius": "14px",
            "--t-blur": "0px",
            "--t-font": "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif",
            "--t-head-font": "Georgia, 'Times New Roman', serif",
            "--t-scroll": "rgba(20, 48, 95, .35)",
            "--t-cursor-glow": "none",
            "--t-dur": ".7s",
        },
        "markup": '<span class="b1"></span><span class="sheen"></span>',
        "css": r"""
#t-bg{ background: linear-gradient(180deg, #f8f3e9, #f2ebdc); }
#t-bg .b1{ width: 90vw; height: 46vw; left: 5vw; top: -24vw; border-radius: 50%; background: radial-gradient(closest-side, rgba(255,255,255,.95), transparent); animation: tFloatB 38s ease-in-out infinite; }
#t-bg .sheen{ inset: 0; border-radius: 0; position: absolute; background-image: repeating-linear-gradient(0deg, rgba(120, 90, 40, .028) 0 1px, transparent 1px 3px), repeating-linear-gradient(90deg, rgba(120, 90, 40, .018) 0 1px, transparent 1px 5px); pointer-events: none; }
main h2{ position: relative; display: inline-block; padding-bottom: 6px; letter-spacing: -.01em; }
main h2::after{ content:""; position:absolute; left:0; bottom:0; height:2px; width:100%; transform-origin:left; background: linear-gradient(90deg, #c8963e, #e2c98f 45%, transparent); animation: tUnderline .9s cubic-bezier(.2,.75,.2,1) both; }
@keyframes tUnderline{ from{ transform: scaleX(0); opacity:0; } to{ transform: scaleX(1); opacity:1; } }
html body #dyn-kpi-total, html body #dyn-kpi-pass, html body #dyn-kpi-fail, html body #dyn-kpi-inspectors, html body #dyn-kpi-compounding{ font-family: Georgia, 'Times New Roman', serif; letter-spacing: -.02em; }
html body .sidebar-active{ box-shadow: 0 10px 22px -12px rgba(20, 48, 95, .55), inset 0 0 0 1px rgba(200, 150, 62, .45) !important; }
html body .dossier-card:hover, html body .card-shadow:hover{ transform: translateY(-2px); }
html body #pane-overview .grid > .card-shadow{ position: relative; overflow: hidden; }
""",
    },
    {
        "file": "preview-3-aurora.html",
        "label": "Theme 3 - Aurora Glass",
        "vars": {
            "--t-bg": "#07071a",
            "--t-bg2": "#0c0c26",
            "--t-surface": "rgba(255, 255, 255, .06)",
            "--t-surface2": "rgba(255, 255, 255, .04)",
            "--t-surface3": "rgba(255, 255, 255, .09)",
            "--t-border": "rgba(255, 255, 255, .13)",
            "--t-border-strong": "rgba(167, 139, 250, .55)",
            "--t-text": "#f3f6ff",
            "--t-text2": "#c9d2f0",
            "--t-mute": "#97a3c9",
            "--t-dim": "#6f7ba6",
            "--t-accent": "#8be9ff",
            "--t-accent-2": "#c4b5fd",
            "--t-accent-soft": "rgba(139, 233, 255, .10)",
            "--t-accent-border": "rgba(139, 233, 255, .5)",
            "--t-gold": "#fcd34d",
            "--t-gold-soft": "rgba(252, 211, 77, .12)",
            "--t-pass": "#5eead4",
            "--t-pass-strong": "#0d9488",
            "--t-pass-bg": "rgba(45, 212, 191, .12)",
            "--t-pass-border": "rgba(94, 234, 212, .35)",
            "--t-fail": "#fda4af",
            "--t-fail-strong": "#be123c",
            "--t-fail-bg": "rgba(251, 113, 133, .12)",
            "--t-fail-border": "rgba(253, 164, 175, .4)",
            "--t-warn": "#fcd34d",
            "--t-warn-bg": "rgba(252, 211, 77, .1)",
            "--t-warn-border": "rgba(252, 211, 77, .35)",
            "--t-brand": "linear-gradient(135deg, #6366f1, #06b6d4)",
            "--t-brand-hover": "linear-gradient(135deg, #818cf8, #22d3ee)",
            "--t-header-bg": "linear-gradient(110deg, rgba(15, 16, 48, .92) 0%, rgba(30, 20, 72, .85) 50%, rgba(10, 32, 60, .92) 100%)",
            "--t-header-border": "rgba(139, 233, 255, .3)",
            "--t-header-shadow": "0 14px 40px -20px rgba(0, 0, 0, .7)",
            "--t-header-muted": "#c7d2fe",
            "--t-header-chip": "rgba(255, 255, 255, .08)",
            "--t-header-chip-border": "rgba(255, 255, 255, .18)",
            "--t-link": "#93c5fd",
            "--t-overlay": "rgba(5, 4, 22, .8)",
            "--t-modal-overlay": "rgba(5, 4, 22, .62)",
            "--t-sidebar-bg": "rgba(255, 255, 255, .04)",
            "--t-active-bg": "linear-gradient(90deg, rgba(139, 233, 255, .22), rgba(196, 181, 253, .12))",
            "--t-active-text": "#e0f2fe",
            "--t-active-bar": "linear-gradient(180deg, #22d3ee, #a78bfa)",
            "--t-active-glow": "0 0 26px -8px rgba(139, 233, 255, .5), inset 0 0 0 1px rgba(139, 233, 255, .25)",
            "--t-card-shadow": "0 10px 34px -18px rgba(0, 0, 0, .6)",
            "--t-card-shadow-hover": "0 0 0 1px rgba(139, 233, 255, .3), 0 26px 50px -22px rgba(0, 0, 0, .75), 0 0 44px -16px rgba(139, 233, 255, .45)",
            "--t-radius": "16px",
            "--t-blur": "16px",
            "--t-font": "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif",
            "--t-head-font": "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif",
            "--t-scroll": "rgba(139, 233, 255, .4)",
            "--t-cursor-glow": "radial-gradient(560px circle at var(--mx, 50%) var(--my, 20%), rgba(139, 233, 255, .10), rgba(167, 139, 250, .08) 42%, transparent 70%)",
            "--t-dur": ".65s",
        },
        "markup": '<span class="b1"></span><span class="b2"></span><span class="b3"></span>',
        "css": r"""
#t-bg{ background: #07071a; }
#t-bg .b1{ width: 58vw; height: 58vw; left: -14vw; top: -20vw; background: radial-gradient(circle, rgba(34, 211, 238, .5), transparent 62%); filter: blur(90px); animation: tFloatA 24s ease-in-out infinite; }
#t-bg .b2{ width: 54vw; height: 54vw; right: -14vw; top: -8vw; background: radial-gradient(circle, rgba(167, 139, 250, .5), transparent 62%); filter: blur(90px); animation: tFloatB 28s ease-in-out infinite; }
#t-bg .b3{ width: 56vw; height: 56vw; left: 18vw; bottom: -26vw; background: radial-gradient(circle, rgba(244, 114, 182, .32), transparent 62%); filter: blur(90px); animation: tFloatC 32s ease-in-out infinite; }
@keyframes tRiseBlur{ from{ opacity:0; transform: translateY(18px) scale(.97); filter: blur(8px); } to{ opacity:1; transform: none; filter: none; } }
.t-rise{ animation-name: tRiseBlur; }
html body #pane-overview .card-shadow, html body .dossier-card{ background: linear-gradient(180deg, rgba(255,255,255,.09), rgba(255,255,255,.035)) !important; }
html body #pane-overview .grid > .card-shadow::before{ height: 2px; opacity: 1; }
main h2{ background: linear-gradient(90deg, #e0f2fe, #c4b5fd 60%, #f0abfc); -webkit-background-clip: text; background-clip: text; color: transparent !important; -webkit-text-fill-color: transparent; display: inline-block; }
html body #dyn-kpi-total, html body #dyn-kpi-inspectors{ text-shadow: 0 0 28px rgba(139, 233, 255, .45); }
html body #dyn-kpi-pass{ text-shadow: 0 0 28px rgba(94, 234, 212, .4); }
html body #dyn-kpi-fail{ text-shadow: 0 0 28px rgba(253, 164, 175, .4); }
html body #dyn-kpi-compounding{ text-shadow: 0 0 28px rgba(252, 211, 77, .4); }
html body .bg-govNavy{ color: #fff !important; }
html body button:hover{ box-shadow: 0 0 22px -10px rgba(139, 233, 255, .55); }
/* inline-styled dark modal fixes */
html body #full-report-modal div[style*="background:white"], html body #photo-viewer-modal div[style*="background:white"]{ background: rgba(20, 22, 56, .96) !important; border-color: rgba(255,255,255,.12) !important; }
html body #full-report-modal div[style*="background:#FAFAFA"]{ background: transparent !important; }
html body #full-report-modal div[style*="border:1px solid #e2e8f0"], html body #full-report-modal div[style*="border:1px solid #f1f5f9"], html body #full-report-modal div[style*="border:1px solid #F1F5F9"]{ border-color: rgba(255,255,255,.12) !important; }
html body #full-report-modal div[style*="background:#FEF2F2"]{ background: rgba(251,113,133,.12) !important; }
html body #full-report-modal div[style*="background:#F0FDF4"]{ background: rgba(45,212,191,.12) !important; }
html body #full-report-modal div[style*="background:#FFFBEB"]{ background: rgba(252,211,77,.1) !important; }
html body #full-report-modal span[style*="color:#334155"], html body #full-report-modal div[style*="color:#64748B"], html body #full-report-modal div[style*="color:#94A3B8"], html body #full-report-modal span[style*="color:#94A3B8"]{ color: #b9c3e4 !important; }
html body #full-report-modal h3[style*="color:#0F2B5B"], html body #photo-viewer-modal span[style*="color:#0F2B5B"]{ color: #8be9ff !important; }
html body #photo-viewer-modal div[style*="background:#f8fafc"]{ background: #0c0c26 !important; border-color: rgba(255,255,255,.12) !important; }
html body #full-report-modal span[style*="color:#B91C1C"]{ color: #fda4af !important; }
html body #full-report-modal span[style*="color:#15803D"]{ color: #5eead4 !important; }
html body #full-report-modal span[style*="color:#B45309"]{ color: #fcd34d !important; }
""",
    },
    {
        "file": "preview-4-terminal.html",
        "label": "Theme 4 - Terminal 26",
        "vars": {
            "--t-bg": "#040705",
            "--t-bg2": "#07100a",
            "--t-surface": "rgba(10, 22, 14, .8)",
            "--t-surface2": "rgba(18, 38, 24, .55)",
            "--t-surface3": "rgba(30, 60, 40, .5)",
            "--t-border": "rgba(74, 222, 128, .18)",
            "--t-border-strong": "rgba(74, 222, 128, .55)",
            "--t-text": "#d1fae5",
            "--t-text2": "#a7f3d0",
            "--t-mute": "#6ee7b7",
            "--t-dim": "#3f8f66",
            "--t-accent": "#4ade80",
            "--t-accent-2": "#a3e635",
            "--t-accent-soft": "rgba(74, 222, 128, .08)",
            "--t-accent-border": "rgba(74, 222, 128, .55)",
            "--t-gold": "#fbbf24",
            "--t-gold-soft": "rgba(251, 191, 36, .1)",
            "--t-pass": "#4ade80",
            "--t-pass-strong": "#15803d",
            "--t-pass-bg": "rgba(34, 197, 94, .1)",
            "--t-pass-border": "rgba(74, 222, 128, .35)",
            "--t-fail": "#ff6b6b",
            "--t-fail-strong": "#b91c1c",
            "--t-fail-bg": "rgba(255, 107, 107, .1)",
            "--t-fail-border": "rgba(255, 107, 107, .4)",
            "--t-warn": "#fbbf24",
            "--t-warn-bg": "rgba(251, 191, 36, .08)",
            "--t-warn-border": "rgba(251, 191, 36, .3)",
            "--t-brand": "linear-gradient(135deg, #166534, #14532d)",
            "--t-brand-hover": "linear-gradient(135deg, #15803d, #166534)",
            "--t-header-bg": "linear-gradient(110deg, #020503 0%, #05120a 50%, #020503 100%)",
            "--t-header-border": "rgba(74, 222, 128, .35)",
            "--t-header-shadow": "0 10px 30px -16px rgba(74, 222, 128, .18)",
            "--t-header-muted": "#86efac",
            "--t-header-chip": "rgba(74, 222, 128, .08)",
            "--t-header-chip-border": "rgba(74, 222, 128, .25)",
            "--t-link": "#34d399",
            "--t-overlay": "rgba(1, 4, 2, .92)",
            "--t-modal-overlay": "rgba(1, 4, 2, .78)",
            "--t-sidebar-bg": "linear-gradient(180deg, rgba(5, 14, 8, .95), rgba(3, 9, 5, .95))",
            "--t-active-bg": "rgba(74, 222, 128, .14)",
            "--t-active-text": "#bbf7d0",
            "--t-active-bar": "#4ade80",
            "--t-active-glow": "inset 0 0 0 1px rgba(74, 222, 128, .4), 0 0 22px -8px rgba(74, 222, 128, .5)",
            "--t-card-shadow": "0 0 0 1px rgba(74, 222, 128, .04) inset, 0 14px 30px -22px rgba(0, 0, 0, .9)",
            "--t-card-shadow-hover": "0 0 0 1px rgba(74, 222, 128, .35), 0 0 28px -12px rgba(74, 222, 128, .45)",
            "--t-radius": "4px",
            "--t-blur": "4px",
            "--t-font": "ui-monospace, 'Cascadia Mono', 'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace",
            "--t-head-font": "ui-monospace, 'Cascadia Mono', 'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace",
            "--t-scroll": "rgba(74, 222, 128, .4)",
            "--t-cursor-glow": "radial-gradient(500px circle at var(--mx, 50%) var(--my, 20%), rgba(74, 222, 128, .08), transparent 70%)",
            "--t-dur": ".5s",
        },
        "markup": '<span class="grid"></span><span class="scan"></span><span class="flicker"></span>',
        "css": r"""
#t-bg{ background: #040705; }
#t-bg .grid{ position: absolute; inset: 0; border-radius: 0; background-image: linear-gradient(rgba(74,222,128,.05) 1px, transparent 1px), linear-gradient(90deg, rgba(74,222,128,.05) 1px, transparent 1px); background-size: 44px 44px; mask-image: radial-gradient(1000px 600px at 50% 10%, #000 10%, transparent 80%); -webkit-mask-image: radial-gradient(1000px 600px at 50% 10%, #000 10%, transparent 80%); }
#t-bg .scan{ position: absolute; left: 0; right: 0; top: 0; height: 160px; border-radius: 0; background: linear-gradient(180deg, transparent, rgba(74, 222, 128, .07), transparent); animation: tScan 9s linear infinite; pointer-events: none; }
#t-bg .flicker{ position: absolute; inset: 0; border-radius: 0; background: repeating-linear-gradient(0deg, rgba(0,0,0,.22) 0 1px, transparent 1px 3px); opacity: .55; pointer-events: none; }
@keyframes tFlick{ 0%{ opacity:0; } 25%{ opacity:.55; } 40%{ opacity:.25; } 60%{ opacity:.8; } 100%{ opacity:1; transform:none; } }
.t-rise{ animation-name: tFlick; }
main h2{ position: relative; display: inline-block; padding-left: 18px; padding-right: 14px; text-transform: uppercase; letter-spacing: .04em; }
main h2::before{ content: ">"; position: absolute; left: 0; color: var(--t-accent); animation: tBlink 1.6s steps(1) infinite; }
main h2::after{ content: "_"; position: absolute; right: 0; color: var(--t-accent); animation: tBlink 1.1s steps(1) infinite; }
html body main #pane-overview > .grid > .card-shadow::after{ content:""; position:absolute; inset:0; pointer-events:none; opacity:.55;
  background:
    linear-gradient(var(--t-accent), var(--t-accent)) left top / 12px 1px no-repeat,
    linear-gradient(var(--t-accent), var(--t-accent)) left top / 1px 12px no-repeat,
    linear-gradient(var(--t-accent), var(--t-accent)) right bottom / 12px 1px no-repeat,
    linear-gradient(var(--t-accent), var(--t-accent)) right bottom / 1px 12px no-repeat;
}
html body #dyn-kpi-total, html body #dyn-kpi-pass, html body #dyn-kpi-fail, html body #dyn-kpi-inspectors, html body #dyn-kpi-compounding{ text-shadow: 0 0 18px currentColor; }
html body .bg-govNavy{ color: #fff !important; }
html body aside .text-\[9px\], html body aside .text-\[10px\]{ letter-spacing: .14em; }
/* inline-styled dark modal fixes */
html body #full-report-modal div[style*="background:white"], html body #photo-viewer-modal div[style*="background:white"]{ background: #08130c !important; border-color: rgba(74,222,128,.2) !important; }
html body #full-report-modal div[style*="background:#FAFAFA"]{ background: transparent !important; }
html body #full-report-modal div[style*="border:1px solid #e2e8f0"], html body #full-report-modal div[style*="border:1px solid #f1f5f9"], html body #full-report-modal div[style*="border:1px solid #F1F5F9"]{ border-color: rgba(74,222,128,.2) !important; }
html body #full-report-modal div[style*="background:#FEF2F2"]{ background: rgba(255,107,107,.1) !important; }
html body #full-report-modal div[style*="background:#F0FDF4"]{ background: rgba(34,197,94,.1) !important; }
html body #full-report-modal div[style*="background:#FFFBEB"]{ background: rgba(251,191,36,.08) !important; }
html body #full-report-modal span[style*="color:#334155"], html body #full-report-modal div[style*="color:#64748B"], html body #full-report-modal div[style*="color:#94A3B8"], html body #full-report-modal span[style*="color:#94A3B8"]{ color: #9ad9b7 !important; }
html body #full-report-modal h3[style*="color:#0F2B5B"], html body #photo-viewer-modal span[style*="color:#0F2B5B"]{ color: #4ade80 !important; }
html body #photo-viewer-modal div[style*="background:#f8fafc"]{ background: #07100a !important; border-color: rgba(74,222,128,.2) !important; }
html body #full-report-modal span[style*="color:#B91C1C"]{ color: #ff6b6b !important; }
html body #full-report-modal span[style*="color:#15803D"]{ color: #4ade80 !important; }
html body #full-report-modal span[style*="color:#B45309"]{ color: #fbbf24 !important; }
""",
    },
]


THEME_JS = r"""
(function () {
  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var main = document.querySelector('main');
  var seen = new WeakSet();

  function cardSel() { return '[class*="card-shadow"], .dossier-card, .check-tile'; }

  function decorate(root, replayAll) {
    if (!root || reduce) return;
    root.querySelectorAll(cardSel()).forEach(function (el, i) {
      if (seen.has(el) && !replayAll) return;
      seen.add(el);
      if (replayAll) el.classList.remove('t-rise');
      el.style.setProperty('--td', (Math.min(i, 12) * 45) + 'ms');
      void el.offsetWidth;
      el.classList.add('t-rise');
    });
    root.querySelectorAll('tbody tr').forEach(function (tr, i) {
      if (seen.has(tr)) return;
      seen.add(tr);
      tr.classList.add('t-row');
      tr.style.setProperty('--td', (Math.min(i, 10) * 35) + 'ms');
    });
  }

  function replaySection(sec) {
    if (!sec || sec.classList.contains('hidden') || reduce) return;
    decorate(sec, true);
  }

  if (main) {
    decorate(main, false);
    new MutationObserver(function () { decorate(main, false); }).observe(main, { childList: true, subtree: true });
    document.querySelectorAll('main section[id^="pane-"]').forEach(function (sec) {
      new MutationObserver(function () { replaySection(sec); }).observe(sec, { attributes: true, attributeFilter: ['class'] });
    });
  }

  // ---------- KPI count-up ----------
  function parseParts(txt) {
    var m = String(txt).match(/^(\D*?)([0-9][0-9,]*)(.*)$/);
    if (!m) return null;
    return { pre: m[1], num: parseInt(m[2].replace(/,/g, ''), 10), suf: m[3], commas: m[2].indexOf(',') >= 0 };
  }
  function animateKpi(el) {
    if (reduce) return;
    var parts = parseParts(el.textContent);
    if (!parts || !(parts.num > 0) || el.dataset.tBusy) return;
    el.dataset.tBusy = '1';
    el.classList.remove('t-bump');
    void el.offsetWidth;
    el.classList.add('t-bump');
    var start = performance.now(), dur = 900;
    function frame(now) {
      var p = Math.min(1, (now - start) / dur);
      var e = 1 - Math.pow(1 - p, 3);
      var val = Math.round(parts.num * e);
      var formatted = parts.commas ? val.toLocaleString('en-IN') : String(val);
      el.textContent = parts.pre + formatted + parts.suf;
      if (p < 1) requestAnimationFrame(frame);
      else {
        el.textContent = parts.pre + (parts.commas ? parts.num.toLocaleString('en-IN') : String(parts.num)) + parts.suf;
        delete el.dataset.tBusy;
        setTimeout(function () { el.classList.remove('t-bump'); }, 650);
      }
    }
    requestAnimationFrame(frame);
  }
  ['dyn-kpi-total', 'dyn-kpi-pass', 'dyn-kpi-fail', 'dyn-kpi-rate', 'dyn-kpi-inspectors', 'dyn-kpi-compounding'].forEach(function (id) {
    var el = document.getElementById(id);
    if (!el) return;
    var last = el.textContent;
    new MutationObserver(function () {
      if (el.textContent !== last) {
        last = el.textContent;
        animateKpi(el);
      }
    }).observe(el, { childList: true, characterData: true, subtree: true });
  });

  // ---------- pointer glow ----------
  var glow = document.getElementById('t-glow');
  if (glow && !reduce) {
    document.addEventListener('mousemove', function (e) {
      glow.style.setProperty('--mx', e.clientX + 'px');
      glow.style.setProperty('--my', e.clientY + 'px');
      document.body.classList.add('t-pointer');
    }, { passive: true });
    document.addEventListener('mouseleave', function () { document.body.classList.remove('t-pointer'); });
  }
})();
"""


def build_theme(html, theme, mapping_css):
    var_css = ":root{\n" + "\n".join(f"  {k}: {v};" for k, v in theme["vars"].items()) + "\n}\n"
    let_theme_tokens = ";".join(f"{k}:{v}" for k, v in theme["vars"].items())
    tokens_line = "html body{" + let_theme_tokens + ";}"
    css = var_css + SHARED_CSS + "\n" + mapping_css + "\n" + theme["css"]
    injection = (
        "\n<!-- ===== LOCAL THEME PREVIEW: " + theme["label"] + " ===== -->\n"
        '<div id="t-bg" aria-hidden="true">' + theme["markup"] + "</div>\n"
        '<div id="t-glow" aria-hidden="true"></div>\n'
        '<style id="t-theme-css">\n' + css + "\n</style>\n"
        '<script id="t-theme-js">' + THEME_JS + "</script>\n"
    )
    idx = html.rfind("</body>")
    if idx < 0:
        raise SystemExit("no </body> in source")
    out = html[:idx] + injection + html[idx:]
    out = out.replace(
        "<title>Legal Metrology Packaging Auditor — Government Operations Control Room</title>",
        "<title>" + theme["label"] + " — Legal Metrology Control Room (local preview)</title>",
    )
    path = os.path.join(OUT_DIR, theme["file"])
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(out)
    print("wrote", theme["file"], len(out), "bytes")


def main():
    html = open(SRC, encoding="utf-8").read()
    mapping_css = build_mapping_css()
    for theme in THEMES:
        build_theme(html, theme, mapping_css)


if __name__ == "__main__":
    main()
