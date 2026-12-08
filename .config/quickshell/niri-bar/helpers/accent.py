import colorsys, re, subprocess, sys

out = subprocess.run(["magick", sys.argv[1], "-resize", "96x96", "+dither", "-colors", "12", "-format", "%c", "histogram:info:-"], capture_output=True, text=True).stdout

best = None
total = 0
for count, color in re.findall(r"^\s*(\d+):.*?#([0-9A-F]{6})", out, re.M):
    r, g, b = (int(color[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    total += int(count)
    chroma = max(r, g, b) - min(r, g, b)
    score = int(count) * chroma ** 2
    if chroma > 0.18 and (not best or score > best[0]):
        best = (score, int(count), h, s)

if best and best[1] > total * 0.01:
    r, g, b = colorsys.hls_to_rgb(best[2], 0.68, max(0.4, min(0.75, best[3])))
    print("#%02x%02x%02x" % (round(r * 255), round(g * 255), round(b * 255)))
