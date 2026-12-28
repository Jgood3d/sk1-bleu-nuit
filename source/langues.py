#!/usr/bin/env python3
"""Cree une version anglaise ou portugaise a partir de la version francaise (licence GPL-3.0).

    python3 langues.py en|pt

Python 3.12 ou plus et Pillow necessaires. Resultat dans ../langues/<langue>/ : programme, images, layout.json.
Le .tft doit ensuite etre compile dans USART HMI avec ces images. Traductions : traductions.txt."""
import ast, os, re, shutil, subprocess, sys, tempfile

ICI = os.path.dirname(os.path.abspath(__file__))
langue = sys.argv[1]
col = {"en": 1, "pt": 2}[langue]
T = {}
for l in open(os.path.join(ICI, "traductions.txt"), encoding="utf-8"):
    l = l.rstrip("\n")
    if l and not l.startswith("#"):
        c = l.split("|")
        assert len(c) == 3, l
        T[c[0]] = c[col]
vus, oublis = set(), []
ACCENT = re.compile(r"[éèêàçùûîôÉÀ]")


def nombre(t):
    return re.sub(r"(\d),(\d)", r"\1.\2", t) if langue == "en" else t


def traduit(chemin):
    src = open(chemin, encoding="utf-8").read()
    lignes = [l.encode() for l in src.splitlines(keepends=True)]
    debut = [0]
    for l in lignes:
        debut.append(debut[-1] + len(l))
    b, arbre, ed = src.encode(), ast.parse(src), []
    docs = {id(n.body[0].value) for n in ast.walk(arbre) if hasattr(n, "body") and isinstance(n.body, list)
            and n.body and isinstance(n.body[0], ast.Expr)}
    dans_f = {id(v) for n in ast.walk(arbre) if isinstance(n, ast.JoinedStr) for v in n.values}
    for n in ast.walk(arbre):
        if not isinstance(n, ast.Constant) or not isinstance(n.value, str) or id(n) in docs:
            continue
        v = n.value
        neuf = T.get(v, v)
        if chemin.endswith("assets.py"):         # surtout pas dans le programme : "1,0" y est une commande
            neuf = nombre(neuf)
        if v in T:
            vus.add(v)
        elif ACCENT.search(v) and len(v) < 120:
            oublis.append((os.path.basename(chemin), n.lineno, v))
        if neuf == v:
            continue
        i, j = debut[n.lineno - 1] + n.col_offset, debut[n.end_lineno - 1] + n.end_col_offset
        if id(n) in dans_f:
            assert "'" not in neuf and "\\" not in neuf, neuf
            ed.append((i, j, neuf.encode()))
        else:
            ed.append((i, j, repr(neuf).encode()))
    for i, j, t in sorted(ed, reverse=True):
        b = b[:i] + t + b[j:]
    s = b.decode()
    s = s.replace('"azertyuiop", "qsdfghjklm", "wxcvbn"', '"qwertyuiop", "asdfghjkl", "zxcvbnm"')
    s = s.replace('"@#$%&*-+=/", "!?_.,:"', '"@#$%&*-+=", "!?_.,:/"')
    if langue == "en":
        s = s.replace('.replace(".", ",")', "")
    return s


dest = os.path.join(ICI, "..", "langues", langue)
os.makedirs(os.path.join(dest, "images"), exist_ok=True)
with tempfile.TemporaryDirectory() as tmp:
    open(os.path.join(tmp, "assets.py"), "w", encoding="utf-8").write(traduit(os.path.join(ICI, "assets.py")))
    shutil.copy(os.path.join(ICI, "esboco.py"), tmp)
    r = subprocess.run([sys.executable, "assets.py", os.path.join(ICI, "fontes"), "out"], cwd=tmp,
                       capture_output=True, text=True)
    print(r.stdout, r.stderr)
    if r.returncode:
        sys.exit(1)
    for f in os.listdir(os.path.join(tmp, "out")):
        if re.match(r"\d\d-.*\.png$", f):
            shutil.copy(os.path.join(tmp, "out", f), os.path.join(dest, "images", f))
    shutil.copy(os.path.join(tmp, "out", "layout.json"), dest)
    if len(sys.argv) > 2:
        shutil.copytree(os.path.join(tmp, "out"), sys.argv[2], dirs_exist_ok=True)
for f in ("sk1tela.py", "envoi.py"):
    open(os.path.join(dest, f), "w", encoding="utf-8").write(traduit(os.path.join(ICI, "..", "programme", f)))
print("non traduits :", oublis)
print("inutilises :", sorted(set(T) - vus))
