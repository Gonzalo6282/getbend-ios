"""GetBend App Store screenshots for iPad 13" (2064 x 2752), framed with headless Chrome.
Usage: python3 frame_ipad.py <raw dir> <out dir>
  <raw dir>/ipad/{home,exercise,progress,complete,description}.png and <raw dir>/watch/timer.png
  Writes <out dir>/ipad/NN-name.png."""
import base64, os, subprocess, sys

RAW, OUT = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
CHROME = os.environ.get("CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
FONT = os.path.join(HERE, "..", "..", "InYoga", "Supporting Files", "Font", "Urbanist-VariableFont_wght.ttf")
W, H = 2064, 2752

# (name, headline with <em>, line, raw screen)
SHOTS = [
    ("home", "Stretch every day<br><em>in a few minutes</em>", "Guided stretches and workouts for every level", "home"),
    ("exercise", "Follow along<br><em>with video</em>", "A clear video and timer for every stretch", "exercise"),
    ("lockscreen", "Timer on your<br><em>Lock Screen</em>", "Pause or stop without unlocking your iPad", "exercise"),
    ("progress", "See your<br><em>progress</em>", "Streaks, calendar, minutes and badges", "progress"),
    ("complete", "Celebrate<br><em>every session</em>", "Keep your streak going and share it with friends", "complete"),
    ("watch", "Now on<br><em>Apple Watch</em>", "Swipe through stretches with a timer on your wrist", "home"),
    ("description", "Learn<br><em>every move</em>", "Step-by-step instructions for each stretch", "description"),
]

def data(path, mime="image/png"):
    if not os.path.exists(path):
        sys.exit(f"Missing: {path}")
    return f"data:{mime};base64," + base64.b64encode(open(path, "rb").read()).decode()

def raw(kind, name):
    return data(os.path.join(RAW, kind, f"{name}.png"))

CSS = """
@font-face{font-family:Urbanist;src:url('%s') format('truetype');font-weight:100 900}
*{margin:0;padding:0;box-sizing:border-box}
html,body{width:%dpx;height:%dpx;overflow:hidden}
body{font-family:Urbanist,-apple-system,sans-serif;color:#1D1D1D;position:relative;
 background:radial-gradient(110%% 55%% at 50%% 0%%,#DCE9FF 0%%,#F4F8FF 55%%,#FFFFFF 100%%)}
.top{position:absolute;left:0;right:0;top:120px;padding:0 140px;text-align:center}
h1{font-weight:800;font-size:124px;line-height:1.04;letter-spacing:-.02em}
h1 em{font-style:normal;color:#3E8CF7}
p.sub{margin-top:30px;font-weight:600;font-size:54px;line-height:1.25;color:#5B6475}
.pad{position:absolute;left:%dpx;top:720px;width:1560px;border-radius:64px;overflow:hidden;
 box-shadow:0 0 0 14px #1D1D1D,0 0 0 18px #3a3a3a,0 50px 140px rgba(30,60,120,.30)}
.pad img{display:block;width:100%%}
.live{position:absolute;left:%dpx;width:1400px;top:1900px;border-radius:64px;padding:52px 56px;background:rgba(20,20,22,.94);
 color:#fff;box-shadow:0 40px 120px rgba(0,0,0,.45)}
.live .row{display:flex;align-items:center;gap:30px}
.live .ic{width:110px;height:110px;border-radius:55px;background:rgba(255,255,255,.12);display:flex;align-items:center;justify-content:center}
.live .meta{flex:1}
.live .k{font-weight:700;font-size:38px;color:rgba(255,255,255,.65)}
.live .n{font-weight:800;font-size:52px;margin-top:4px}
.live .t{font-weight:800;font-size:120px;font-variant-numeric:tabular-nums}
.live .bar{height:16px;border-radius:8px;background:rgba(255,255,255,.18);margin:40px 0 36px}
.live .bar i{display:block;height:100%%;width:38%%;border-radius:8px;background:#3E8CF7}
.live .btns{display:flex;gap:28px}
.live .b{flex:1;height:110px;border-radius:55px;display:flex;align-items:center;justify-content:center;gap:18px;font-weight:800;font-size:46px}
.lock{height:2080px;background:#0b1530}
.lock .wall{position:absolute;inset:0;background:radial-gradient(80%% 60%% at 30%% 20%%,#5B8DEF 0%%,transparent 70%%),
 radial-gradient(70%% 60%% at 80%% 80%%,#7A4DFF 0%%,transparent 70%%),linear-gradient(160deg,#1c2f6b,#0b1530)}
.lock .date{position:absolute;top:150px;left:0;right:0;text-align:center;color:rgba(255,255,255,.9);font:600 54px -apple-system,sans-serif}
.lock .clock{position:absolute;top:210px;left:0;right:0;text-align:center;color:rgba(255,255,255,.95);font:700 300px/1 -apple-system,sans-serif;letter-spacing:-.02em}
.watch{position:absolute;padding:56px 48px;border-radius:190px;background:linear-gradient(160deg,#3d3f44,#16171a);
 box-shadow:0 0 0 7px #55585e,0 50px 140px rgba(0,0,0,.45)}
.watch img{display:block;width:100%%;border-radius:110px}
.watch:after{content:"";position:absolute;right:-34px;top:210px;width:34px;height:130px;border-radius:0 18px 18px 0;
 background:linear-gradient(90deg,#55585e,#2a2c30)}
"""

FIGURE = ("<svg width='64' height='64' viewBox='0 0 64 64'><circle cx='38' cy='12' r='7' fill='#3E8CF7'/>"
          "<path d='M14 50l14-10 8 4 12-16' stroke='#3E8CF7' stroke-width='7' fill='none' stroke-linecap='round' stroke-linejoin='round'/></svg>")
PAUSE = "<svg width='40' height='40'><rect x='8' y='6' width='9' height='28' rx='3' fill='#fff'/><rect x='23' y='6' width='9' height='28' rx='3' fill='#fff'/></svg>"
STOP = "<svg width='40' height='40'><rect x='8' y='8' width='24' height='24' rx='5' fill='#fff'/></svg>"

def device(name, screen):
    pad = f"<div class='pad'><img src='{raw('ipad', screen)}'></div>"
    if name == "lockscreen":   # an iPad Lock Screen with the workout's Live Activity
        lock = ("<div class='pad lock'><div class='wall'></div><div class='date'>Thursday 26 November</div>"
                "<div class='clock'>9:41</div></div>")
        return lock + (f"<div class='live'><div class='row'><div class='ic'>{FIGURE}</div>"
                      f"<div class='meta'><div class='k'>GetBend · Time left</div><div class='n'>Cat cow</div></div>"
                      f"<div class='t'>0:38</div></div><div class='bar'><i></i></div>"
                      f"<div class='btns'><div class='b' style='background:#3E8CF7'>{PAUSE} Pause</div>"
                      f"<div class='b' style='background:#5f6168'>{STOP} Stop</div></div></div>")
    if name == "watch":
        return pad + f"<div class='watch' style='left:{W-760}px;top:1560px;width:620px'><img src='{raw('watch', 'timer')}'></div>"
    return pad

def build():
    out = os.path.abspath(os.path.join(OUT, "ipad"))
    os.makedirs(out, exist_ok=True)
    css = CSS % (data(FONT, "font/ttf"), W, H, (W - 1560) // 2, (W - 1400) // 2)
    for n, (name, head, sub, screen) in enumerate(SHOTS, 1):
        html = (f"<!doctype html><html><head><meta charset='utf-8'><style>{css}</style></head><body>"
                f"{device(name, screen)}<div class='top'><h1>{head}</h1><p class='sub'>{sub}</p></div></body></html>")
        page = os.path.join(out, f"{n:02d}-{name}.html")
        open(page, "w").write(html)
        png = os.path.join(out, f"{n:02d}-{name}.png")
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
                        "--no-sandbox", f"--window-size={W},{H}", f"--screenshot={png}", f"file://{page}"], capture_output=True)
        os.remove(page)
        print(png)

if __name__ == "__main__":
    build()
