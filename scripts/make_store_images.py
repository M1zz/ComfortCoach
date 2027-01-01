#!/usr/bin/env python3
"""스토어 그림 만들기: 스크린샷(아이폰 · 아이패드), 제품 페이지 헤더, 검색 결과.

python3 scripts/make_store_images.py     원본은 docs/screenshots/raw (take_screenshots.sh 가 찍는다)
글이 정한 자리를 넘으면 그림을 만들지 않고 멈춘다.
"""
import pathlib, subprocess, tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHOTS = ROOT / "docs" / "screenshots"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
STORE = {"ko": "ko", "en": "en-US"}

# 기기: (가로, 세로, 화면 폭, 글 크기, 글 위쪽 여백, 모서리)
DEVICES = {"iphone": (1242, 2688, 1010, 104, 190, 110), "ipad": (2064, 2752, 1640, 128, 170, 48)}

SLIDES = [
    ("feedback", {"ko": "내 말이 정말<br>위로가 됐을까?", "en": "Would your words<br>have helped?"}),
    ("practice", {"ko": "그 사람 앞이라고 생각하고<br>소리 내어 말해요", "en": "Imagine they're here.<br>Say it out loud."}),
    ("words", {"ko": "힘이 된 말과<br>걸리는 말을 짚어 줘요", "en": "See which words help<br>and which ones hurt"}),
    ("cases", {"ko": "있을 법한 사례<br>18개로 연습해요", "en": "18 cases that feel<br>like real life"}),
    ("history", {"ko": "되풀이되는 말버릇을<br>알아채요", "en": "Notice the habits<br>you repeat"}),
]
HEADER = {"ko": ("공감 대화 연습", "힘든 친구에게<br>무슨 말을 할까"), "en": ("Empathy practice", "Practice what to say<br>to a friend in pain")}
SEARCH = {"ko": ("공감 대화 연습", "내 말이 정말<br>위로가 됐을까?", "소리 내어 말하면 바로 짚어 드려요"),
          "en": ("Empathy practice", "Would your words<br>have helped?", "Say it out loud and find out")}
# Apple 템플릿의 안전 영역 (left, top, right, bottom)
SAFE = {"header": (3840, 1646, (1097, 493, 2743, 1154)), "search": (3840, 2560, (836, 765, 3004, 1795))}

CSS = """*{margin:0;padding:0;box-sizing:border-box}
html,body{width:%dpx;height:%dpx;overflow:hidden}
body{background:#dfe6ec;color:#22303b;position:relative;font-family:-apple-system,"Apple SD Gothic Neo",sans-serif}
:lang(ko) *{word-break:keep-all}
h1{font-weight:800;letter-spacing:-.025em;line-height:1.2}
.eyebrow{font-weight:700;color:#4f6173}.sub{font-weight:500;color:#4f6173;line-height:1.35}
.screen{position:absolute;overflow:hidden;border:10px solid #22303b;background:#22303b}
.screen img{width:100%%;display:block}
.text{position:absolute;display:flex;flex-direction:column;justify-content:center}"""
FIT = """<script>document.fonts.ready.then(()=>{const b=document.querySelector('.text'),h=document.querySelector('h1');
const bad=()=>b.scrollHeight>b.clientHeight+1||b.scrollWidth>b.clientWidth+1||Math.round(h.offsetHeight/parseFloat(getComputedStyle(h).lineHeight))>h.querySelectorAll('br').length+1;
let s=parseFloat(getComputedStyle(h).fontSize);const min=s*.7;while(s>min&&bad()){s-=2;h.style.fontSize=s+'px'}
document.body.dataset.fit=bad()?'no':'yes'})</script>"""


def screen(path, left, top, width, radius):
    return f'<div class="screen" style="left:{left}px;top:{top}px;width:{width}px;border-radius:{radius}px"><img src="{path.as_uri()}"></div>'


def text(left, top, width, height, inner, align):
    return f'<div class="text" style="left:{left}px;top:{top}px;width:{width}px;height:{height}px;text-align:{align}">{inner}</div>'


def render(lang, w, h, body, out):
    page = pathlib.Path(tempfile.gettempdir()) / f"comfort-{lang}-{out.stem}.html"
    page.write_text(f'<!doctype html><html lang="{lang}"><meta charset="utf-8"><style>{CSS % (w, h)}</style><body>{body}{FIT}</body></html>', encoding="utf-8")
    base = [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
            f"--user-data-dir={tempfile.gettempdir()}/comfort-chrome", f"--window-size={w},{h}", "--virtual-time-budget=3000"]
    dom = subprocess.run(base + ["--dump-dom", page.as_uri()], capture_output=True, text=True, timeout=90).stdout
    if 'data-fit="yes"' not in dom:
        raise SystemExit(f"글이 자리를 넘는다: {out}")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.unlink(missing_ok=True)
    subprocess.run(base + [f"--screenshot={out}", page.as_uri()], capture_output=True, timeout=90)
    if not out.exists():
        raise SystemExit(f"그리지 못했다: {out}")
    print(out.relative_to(ROOT))


for lang, store in STORE.items():
    raw = lambda device, name: SHOTS / "raw" / device / lang / f"{name}.png"
    for device, (w, h, sw, size, top, radius) in DEVICES.items():
        for n, (name, title) in enumerate(SLIDES, 1):
            th = int(size * 2.5)
            body = text(60, top, w - 120, th, f'<h1 style="font-size:{size}px">{title[lang]}</h1>', "center")
            body += screen(raw(device, name), (w - sw) // 2, top + th + 100, sw, radius)
            render(lang, w, h, body, SHOTS / "marketing" / store / f"{device}-{n:02d}-{name}.png")

    w, h, (l, t, r, b) = SAFE["header"]
    eyebrow, title = HEADER[lang]
    body = screen(raw("iphone", "practice"), 260, 300, 680, 90) + screen(raw("iphone", "feedback"), 2900, 300, 680, 90)
    body += text(l, t, r - l, b - t, f'<div class="eyebrow" style="font-size:84px;margin-bottom:28px">{eyebrow}</div><h1 style="font-size:200px">{title}</h1>', "center")
    render(lang, w, h, body, SHOTS / "creative" / store / "header.png")

    w, h, (l, t, r, b) = SAFE["search"]
    eyebrow, title, sub = SEARCH[lang]
    col = int((r - l) * .57)
    body = screen(raw("iphone", "feedback"), l + col + 70, 260, 1080, 130)
    body += text(l, t, col, b - t, f'<div class="eyebrow" style="font-size:100px;margin-bottom:36px">{eyebrow}</div><h1 style="font-size:200px">{title}</h1><div class="sub" style="font-size:84px;margin-top:48px">{sub}</div>', "left")
    render(lang, w, h, body, SHOTS / "creative" / store / "search.png")
