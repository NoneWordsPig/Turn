"""Render sibling Ogg Theora and MP4 cuts directly from the offline storyboard."""
import argparse
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

from foley import mix


ROOT = Path(__file__).resolve().parent
BOARD = json.loads((ROOT / "storyboard.json").read_text(encoding="utf-8"))
FPS = BOARD["fps"]
WIDTH, HEIGHT = BOARD["canvas"]
ACTIVE = round(WIDTH / BOARD["picture_ratio"] / 2) * 2
BAR = (HEIGHT - ACTIVE) // 2
WORDS = BOARD["diegetic"]
cv2.setNumThreads(2)


def clamp(value):
    return max(0., min(1., value))


def ease(value):
    u = clamp(value)
    return u * u * (3 - 2 * u)


def plate(name):
    with Image.open(ROOT / name) as image:
        return cv2.cvtColor(np.asarray(image.convert("RGB")), cv2.COLOR_RGB2BGR)


def blend(a, b, weight):
    if weight <= 0:
        return a
    if weight >= 1:
        return b
    return cv2.addWeighted(a, 1 - weight, b, weight, 0)


def camera(src, motion, progress):
    h, w = src.shape[:2]
    u = ease(progress)
    zoom = 1 + .028 * u
    if motion == "out":
        zoom = 1.07 - .07 * u
    if motion in ("ledger", "clock", "terminal", "alarm", "title", "undock"):
        zoom = 1.
    ch = round(w / (WIDTH / ACTIVE) / zoom)
    cw = round(w / zoom)
    y = (h - ch) * .5
    if motion in ("up", "down"):
        y += (h - ch) * .28 * (2 * u - 1) * (1 if motion == "down" else -1)
    x = (w - cw) // 2
    y = int(np.clip(round(y), 0, h-ch))
    return cv2.resize(src[y:y+ch, x:x+cw], (WIDTH, ACTIVE), interpolation=cv2.INTER_LINEAR)


class Type:
    def __init__(self, font):
        self.font = font
        self.cache = {}

    def put(self, pixels, text, xy, size, color, boxed=False):
        if not text:
            return
        key = (text, size, color, boxed)
        if key not in self.cache:
            face = ImageFont.truetype(self.font, size)
            rect = face.getbbox(text)
            w, h = rect[2] - rect[0] + 24, rect[3] - rect[1] + 14
            tile = Image.new("RGBA", (w, h), (13, 20, 24, 240) if boxed else (0, 0, 0, 0))
            ImageDraw.Draw(tile).text((12-rect[0], 7-rect[1]), text, font=face, fill=color)
            rgba = np.asarray(tile)
            self.cache[key] = (rgba[:, :, 2::-1], rgba[:, :, 3:4].astype("float32") / 255)
        rgb, alpha = self.cache[key]
        h, w = rgb.shape[:2]
        x = max(0, min(WIDTH-w, round(xy[0]*WIDTH - w/2)))
        y = max(0, min(HEIGHT-h, round(xy[1]*HEIGHT - h/2)))
        dest = pixels[y:y+h,x:x+w]
        dest[:] = rgb * alpha + dest * (1-alpha)


def alarm_light(src, t):
    h, w = src.shape[:2]
    x1, x2, y1, y2 = .43, .57, .05, .30
    y, yy, x, xx = int(h*y1), int(h*y2), int(w*x1), int(w*x2)
    roi = src[y:yy,x:xx]
    strength = .25 * (1+math.cos(t*math.pi*2/1.25)) / 2
    mask = cv2.inRange(roi, (0, 0, 135), (190, 175, 255))
    result = src.copy()
    bright = cv2.convertScaleAbs(roi, alpha=1+strength, beta=6*strength)
    cv2.copyTo(bright, mask, result[y:yy,x:xx])
    return result


def calibration_light(src, t, cues):
    h, w = src.shape[:2]
    # Light falls across the plane of the console. Each return blooms on the screen.
    grid_w = 320
    grid_h = round(grid_w*h/w)
    y, x = np.ogrid[:grid_h, :grid_w]
    light = np.zeros((grid_h, grid_w), np.float32)
    for start_ms, sound in cues:
        age = t - start_ms/1000
        if sound == "button":
            cx, cy, depth, spread, peak, lifetime = .57, .77, .60, .13, 1., 1.15
        elif sound == "ping":
            cx, cy, depth, spread, peak, lifetime = .835, .455, .77, .067, .46, .85
        else:
            continue
        if not 0 < age < lifetime:
            continue
        u = age/lifetime
        radius = grid_w * (.012 + spread*(1-(1-u)**2))
        power = peak * ease(age/.13) * (1-ease(u))
        distance = ((x-cx*grid_w)/radius)**2 + ((y-cy*grid_h)/(radius*depth))**2
        light += (power*np.exp(-.5*distance)).astype(np.float32)
    if not light.any():
        return src
    opacity = cv2.resize(.84*np.minimum(light, 1.), (w,h), interpolation=cv2.INTER_LINEAR)
    tint = np.full_like(src, (255, 220, 150))  # BGR, cool light at the contact point
    return cv2.blendLinear(src, tint, 1-opacity, opacity)


def displaced_edges(src, strength):
    # The real frame remains stable; only thin spectral outlines move on the bulkhead.
    h, w = src.shape[:2]
    region = src[round(h*.14):round(h*.79), round(w*.12):round(w*.88)]
    edge = cv2.Canny(region, 90, 175)
    offset = round(3+4*strength)
    result = src.copy()
    area = result[round(h*.14):round(h*.79), round(w*.12):round(w*.88)]
    for shift, color in ((offset,(134,65,138)), (-offset,(97,149,70))):
        mask = np.roll(edge, shift, axis=1)
        layer = np.maximum(area, np.array(color, dtype=np.uint8))
        cv2.copyTo(layer, mask, area)
    return result


def detail_layer(src, motion):
    # A clean paper/wall plate permits the ink to bloom and the chromatic echoes to recede.
    if motion not in ("ledger", "settle"):
        return None
    h, w = src.shape[:2]
    if motion == "ledger":
        x, y = int(w*.74), int(h*.75)
        roi = src[y:int(h*.94), x:int(w*.97)]
        mask = cv2.inRange(roi, (0,0,0), (115,135,145))
    else:
        x, y = 0, 0
        roi = src[:, :w//2]
        hsv = cv2.cvtColor(roi, cv2.COLOR_BGR2HSV)
        mask = cv2.bitwise_or(cv2.inRange(hsv, (118,85,65), (170,255,255)),
                              cv2.inRange(hsv, (36,85,65), (88,255,255)))
    mask = cv2.dilate(mask, np.ones((5,5), np.uint8))
    clean = cv2.inpaint(roi, mask, 5, cv2.INPAINT_TELEA)
    layer = src.copy()
    layer[y:y+roi.shape[0],x:x+roi.shape[1]] = clean
    return layer


def drifting_ship(src, t):
    # Translate the shuttle within the star field, keeping the camera and stars fixed.
    h, w = src.shape[:2]
    x, y = round(w*.279), round(h*.424)
    patch = src[y:round(h*.556),x:round(w*.379)]
    mask = cv2.inRange(cv2.cvtColor(patch, cv2.COLOR_BGR2GRAY), 27, 255)
    mask = cv2.dilate(mask, np.ones((3,3), np.uint8))
    out = src.copy()
    dest = out[y:y+patch.shape[0],x:x+patch.shape[1]]
    cv2.copyTo(src[y-patch.shape[0]:y,x:x+patch.shape[1]], mask, dest)
    dx, dy = round(w*.042*t), -round(h*.015*t)
    dest = out[y+dy:y+dy+patch.shape[0],x+dx:x+dx+patch.shape[1]]
    cv2.copyTo(patch, mask, dest)
    return out


def render_frame(shot, original, second, t, duration, ty, details=None, matte=1.):
    motion = shot["motion"]
    u = t / duration
    if motion == "ledger" and details is not None:
        original = blend(details, original, ease((t-.4)/1.8))
    if motion == "settle" and details is not None:
        original = blend(original, details, ease((t-.25)/1.5))
    if motion == "title" and t < 1.8:
        original = drifting_ship(original, t)
    if motion == "up":
        original = displaced_edges(original, ease(u))
    if second is not None:
        switch = {"open": 1.25, "reach": 1.7, "alarm": 1.05, "hands": 1.45,
                  "door": 2.45, "merge": 2.00, "undock": 1.1}[motion]
        # Most a-cels precede the main pose. The union and departure a-cels follow it.
        first, last = (original, second) if motion in ("merge", "undock") else (second, original)
        if motion in ("hands", "door"):
            # Switch on the action beat: overlapping silhouettes would double the limbs.
            original = first if t < switch else last
        else:
            original = blend(first, last, ease((t-switch)/(.8 if motion in ("open","merge") else .28)))
    if motion == "clock":
        original = calibration_light(original, t, shot["cues"])
    elif motion == "alarm":
        original = alarm_light(original, t)
    active = camera(original, motion, u)
    frame = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
    if matte < 1:
        full = cv2.resize(original, (WIDTH,HEIGHT), interpolation=cv2.INTER_LINEAR)
        edge = round(BAR*ease(matte))
        frame[edge:BAR] = full[edge:BAR]
        frame[HEIGHT-BAR:HEIGHT-edge] = full[HEIGHT-BAR:HEIGHT-edge]
    frame[BAR:BAR+ACTIVE] = active
    if motion == "ledger":
        for name, x in zip(WORDS["ledger"], (.235,.515,.805)):
            ty.put(frame, name, (x, .411), 36, (47,38,35,255))
    if motion == "clock":
        ty.put(frame, WORDS["clock"][int(t >= 1.1)], (.83,.296), 45, (238,111,81,255), True)
    if motion == "terminal":
        if t < 2.0:
            ty.put(frame, WORDS["sign"][0], (.50,.44), 44, (157,233,212,255))
            typed = "" if t < 1.15 else ("许" if t < 1.6 else "许衡")
            ty.put(frame, WORDS["sign"][1] + typed, (.50,.52), 38, (157,233,212,255))
        else:
            ty.put(frame, WORDS["sign"][2], (.50,.48), 40, (179,246,220,255))
    if motion == "title":
        frame = cv2.convertScaleAbs(frame, alpha=1-ease((t-1.1)/.65))
        if t >= 1.75:
            intensity = round(239 * ease((t-1.75)/.32))
            ty.put(frame, WORDS["end"][0], (.5,.46), 58, (intensity,)*3+(255,))
            ty.put(frame, WORDS["end"][1], (.5,.57), 40, (intensity,)*3+(255,))
    return frame


def publish_movie(source, destination):
    # A rename would retain the private render directory's ACL on Windows.
    with tempfile.NamedTemporaryFile(dir=destination.parent, delete=False) as temp:
        pending = Path(temp.name)
    try:
        shutil.copyfile(source, pending)
        pending.replace(destination)
    finally:
        pending.unlink(missing_ok=True)


def render(reel, args):
    output = ROOT / reel["video"]
    output.parent.mkdir(exist_ok=True)
    total = reel["duration_ms"] * FPS // 1000
    black = bytes(HEIGHT * WIDTH * 3)
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        audio = Path(temp) / "sound.wav"
        staged = Path(temp) / output.name
        mix(reel, audio)
        common = [args.ffmpeg, "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
                  "-f", "rawvideo", "-pixel_format", "bgr24", "-video_size", f"{WIDTH}x{HEIGHT}",
                  "-framerate", str(FPS), "-i", "pipe:0", "-i", str(audio)]
        cmd = common + ["-c:v","libtheora","-q:v","8","-pix_fmt","yuv420p","-c:a","libvorbis",
                        "-q:a","4", str(staged), "-c:v","libx264","-threads","3","-preset","veryfast",
                        "-crf","17","-pix_fmt","yuv420p","-c:a","aac","-b:a","128k",
                        "-movflags","+faststart", str(staged.with_suffix(".mp4"))]
        ty = Type(args.font)
        with subprocess.Popen(cmd, stdin=subprocess.PIPE) as proc:
            count = 0
            try:
                for shot in reel["shots"]:
                    start = round(shot["start_ms"] * FPS / 1000)
                    while count < start:
                        proc.stdin.write(black)
                        count += 1
                    src = plate(shot["art"])
                    details = detail_layer(src, shot["motion"])
                    pose = plate(shot["pose"]) if "pose" in shot else None
                    if pose is not None and pose.shape != src.shape:
                        pose = cv2.resize(pose, (src.shape[1],src.shape[0]))
                    n = round(shot["duration_ms"] * FPS / 1000)
                    for i in range(n):
                        matte = min(i/10 if shot is reel["shots"][0] else 1,
                                    (n-i-1)/10 if shot is reel["shots"][-1] and shot["motion"] != "title" else 1)
                        frame = render_frame(shot, src, pose, i/FPS, n/FPS, ty, details, matte)
                        ty.put(frame, shot["caption"], (.5, 1-BAR/(2*HEIGHT)), 52, (246,246,242,255),
                               boxed=matte < 1.)
                        fade = min(ease((count-start+1)/7) if shot is reel["shots"][0] else 1,
                                   ease((n-i)/8) if shot is reel["shots"][-1] else 1)
                        if fade < 1:
                            frame = cv2.convertScaleAbs(frame, alpha=fade)
                        proc.stdin.write(memoryview(frame).cast("B"))
                        count += 1
                while count < total:
                    proc.stdin.write(black)
                    count += 1
                proc.stdin.close()
                if proc.wait() or count != total:
                    raise RuntimeError(f"Failed to render {reel['id']}")
            except BaseException:
                proc.kill()
                raise
        publish_movie(staged, output)
        publish_movie(staged.with_suffix(".mp4"), output.with_suffix(".mp4"))
    print(f"{reel['id']}: {total} frames", flush=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("ids", nargs="*", help="reel IDs, default all")
    ap.add_argument("--ffmpeg", default="ffmpeg")
    ap.add_argument("--font", default=str(Path(os.environ.get("WINDIR","C:/Windows")) / "Fonts/msyh.ttc"))
    args = ap.parse_args()
    valid = {r["id"] for r in BOARD["reels"]}
    if set(args.ids) - valid:
        ap.error("unknown reel ID")
    for reel in BOARD["reels"]:
        if not args.ids or reel["id"] in args.ids:
            render(reel, args)
