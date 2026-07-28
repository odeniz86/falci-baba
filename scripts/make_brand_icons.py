from PIL import Image

src = r"C:\xampp\htdocs\FALCI BABA\assets\img\falcibabahosgeldiniz.jpeg"
im = Image.open(src).convert("RGBA")
w, h = im.size
print("size", w, h)

side = int(min(w, h) * 0.62)
left = int((w - side) / 2)
top = int(h * 0.08)
crop = im.crop((left, top, left + side, top + side))

out_size = 1024
canvas = Image.new("RGBA", (out_size, out_size), (44, 34, 62, 255))
inner = int(out_size * 0.86)
face = crop.resize((inner, inner), Image.Resampling.LANCZOS)
ox = (out_size - inner) // 2
oy = (out_size - inner) // 2 - int(out_size * 0.02)
canvas.paste(face, (ox, oy))

out = r"C:\xampp\htdocs\FALCI BABA\assets\branding\app_icon.png"
canvas.convert("RGB").save(out, "PNG")

welcome_out = r"C:\xampp\htdocs\FALCI BABA\assets\branding\play_welcome_shot.png"
phone = Image.new("RGB", (1080, 1920), (44, 34, 62))
base = Image.open(src).convert("RGB")
bw, bh = base.size
scale = max(1080 / bw, 1920 / bh)
nw, nh = int(bw * scale), int(bh * scale)
base2 = base.resize((nw, nh), Image.Resampling.LANCZOS)
x = (nw - 1080) // 2
y = max(0, (nh - 1920) // 2)
phone.paste(base2.crop((x, y, x + 1080, y + 1920)), (0, 0))
phone.save(welcome_out, "PNG")
print("wrote", out, welcome_out)
