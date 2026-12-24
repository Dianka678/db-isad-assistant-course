"""Перерисовать рабочую схему из DBML. Координаты задают раскладку для защиты."""
from pathlib import Path
import re
from xml.sax.saxutils import escape

docs = Path(__file__).resolve().parents[1] / "docs"
model = (docs / "схема.dbml").read_text()
positions = {
    "documents": (38, 130), "chunks": (383, 130), "chunk_embeddings": (728, 130),
    "search_runs": (1073, 130), "answer_sources": (383, 485), "messages": (728, 485),
    "conversations": (1073, 485), "answer_citations": (728, 795),
    "source_snapshots": (383, 795),
}
width = 280
parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1390 1160">',
         '<rect width="1390" height="1160" fill="#f7fafb"/>',
         '<g font-family="DejaVu Sans, sans-serif">']
def label(x, y, value, size=16, color="#172f3c", bold=False):
    weight = "bold" if bold else "normal"
    parts.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" font-weight="{weight}">{escape(value)}</text>')

label(38, 52, "База знаний учебного ассистента ИСАД", 32, bold=True)
label(38, 85, "Рабочая схема PostgreSQL   •   1 — родительская строка   ·   N — дочерние строки", 17)
refs = re.findall(r'^Ref: (\w+)\.(\w+) > (\w+)\.(\w+)', model, re.M)
foreign = {(child, field) for child, field, _, _ in refs}
heights = {}
for name, body in re.findall(r'^Table (\w+) \{\n(.*?)^\}', model, re.S | re.M):
    x, y = positions[name]
    fields = re.findall(r'^ (\w+) ("real\[\]"|\w+)(.*)$', body, re.M)
    fields = [f for f in fields if f[0] != 'indexes']
    composite = re.search(r'indexes \{ \(([^)]+)\) \[pk\]', body)
    keys = composite.group(1).split(',') if composite else []
    height = 52 + len(fields)*25
    heights[name] = height
    parts.append(f'<rect x="{x}" y="{y}" width="{width}" height="{height}" fill="white" stroke="#6f929c"/>')
    parts.append(f'<rect x="{x}" y="{y}" width="{width}" height="37" fill="#175568"/>')
    label(x+12, y+25, name, 19, "white", True)
    for i, (field, kind, attrs) in enumerate(fields):
        baseline = y+60+25*i
        tags = []
        if '[pk' in attrs or field in keys: tags.append("PK")
        if (name, field) in foreign: tags.append("FK")
        label(x+12, baseline, field, 16)
        label(x+150, baseline, kind.strip('"'), 13, "#486575")
        label(x+225, baseline, '/'.join(tags), 12, "#8b4a18", True)

for child, _, parent, _ in refs:
    x, y = positions[child]
    u, v = positions[parent]
    if y == v:
        direction = 1 if u > x else -1
        a = x+width if direction == 1 else x
        b = u if direction == 1 else u+width
        # Две короткие горизонтали соединены вертикальным отрезком.
        mid = (a+b)//2
        path = f'M {a} {y+62} H {mid} V {v+78} H {b}'
        label(a+(4 if direction == 1 else -16), y+56, 'N', 12)
        label(b+(-13 if direction == 1 else 4), v+72, '1', 12)
    else:
        assert x == u and v < y
        bottom = v+heights[parent]
        mid = (bottom+y)//2
        path = f'M {x+116} {y} V {mid} H {x+146} V {bottom}'
        label(x+121, y-8, 'N', 12)
        label(x+150, bottom+15, '1', 12)
    parts.append(f'<path d="{path}" fill="none" stroke="#407785" stroke-width="2"/>')
label(38, 1120, "PK — первичный ключ   ·   FK — внешний ключ   ·   Внешние идентификаторы портала хранятся без межбазовых связей.", 16)
parts.append('</g></svg>')
(docs / "схема.svg").write_text('\n'.join(parts))
