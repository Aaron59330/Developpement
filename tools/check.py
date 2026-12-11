#!/usr/bin/env python3
"""Vérifications statiques de la base (sans serveur FiveM) :  python3 tools/check.py
- syntaxe Lua (luac5.4 -p, après neutralisation des chaînes à backticks FiveM) et JavaScript (node --check)
- JSON valides
- fichiers cités dans les fxmanifest présents (hors jokers)
- feuilles de style pickax_theme référencées par les pages NUI présentes
- tests unitaires Lua de tools/tests/*.lua
Code de sortie 0 = tout est bon."""
import glob, json, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'resources')
SKIP = ('[system]', '[essential]', '[inventaire]', 'pma-voice', 'node_modules', '/stream/', 'dist/', '/build/assets/index.', 'menuemote/animation.lua')   # code tiers (ox_lib, ox_inventory, es_extended…) non contrôlé
errors = []
def skip(p): return any(s in p for s in SKIP)
def run(cmd, inp=None):
    return subprocess.run(cmd, input=inp, capture_output=True, text=True)

def check_lua():
    n = 0
    for p in glob.glob(RES + '/**/*.lua', recursive=True):
        if skip(p): continue
        src = open(p, encoding='utf-8', errors='ignore').read()
        src = re.sub(r"(?<!['\"])`[\w\-]+`(?!['\"])", '0', src)                       # hash FiveM `modele`
        src = re.sub(r'([\w\.\[\]\']+)\s*([+\-*/])=', r'\1 = \1 \2 ', src)     # a += 1 (extension FiveM)
        r = run(['luac5.4', '-p', '-'], src); n += 1
        if r.returncode: errors.append(f'Lua {os.path.relpath(p, ROOT)} : {r.stderr.strip()[:140]}')
    return n

def check_js():
    n = 0
    for p in glob.glob(RES + '/**/*.js', recursive=True):
        if skip(p) or p.endswith('.min.js'): continue
        r = run(['node', '--check', p]); n += 1
        if r.returncode: errors.append(f'JS {os.path.relpath(p, ROOT)} : {r.stderr.strip().splitlines()[0][:140]}')
    return n

def check_json():
    n = 0
    for p in glob.glob(RES + '/**/*.json', recursive=True):
        if skip(p): continue
        try: json.load(open(p, encoding='utf-8')); n += 1
        except Exception as e: errors.append(f'JSON {os.path.relpath(p, ROOT)} : {str(e)[:100]}')
    return n

def check_manifests():
    n = 0
    for fx in glob.glob(RES + '/**/fxmanifest.lua', recursive=True):
        if skip(fx): continue
        d = os.path.dirname(fx); s = open(fx, encoding='utf-8', errors='ignore').read()
        for m in re.finditer(r"['\"]([^'\"\n]+\.(?:css|js|html|lua|json|png|jpg|woff2?|svg|ogg|mp3|sql))['\"]", s):
            p = m.group(1)
            if '*' in p or p.startswith('@') or '://' in p: continue
            n += 1
            if not os.path.exists(os.path.join(d, p)): errors.append(f'manifest {os.path.relpath(fx, ROOT)} : fichier absent {p}')
    return n

def check_theme_links():
    n = 0
    theme = os.path.join(RES, '[script]', 'pickax_theme')
    for p in glob.glob(RES + '/**/*.html', recursive=True):
        if skip(p): continue
        s = open(p, encoding='utf-8', errors='ignore').read()
        for m in re.finditer(r'cfx-nui-pickax_theme/([\w./-]+)', s):
            f = m.group(1); n += 1
            if f != 'theme.js' and not os.path.exists(os.path.join(theme, f)): errors.append(f'{os.path.relpath(p, ROOT)} : pickax_theme/{f} introuvable')
    return n

def run_tests():
    n = 0
    for t in sorted(glob.glob(ROOT + '/tools/tests/*.lua')):
        r = run(['lua5.4', t], None) if False else subprocess.run(['lua5.4', t], cwd=ROOT, capture_output=True, text=True); n += 1
        if r.returncode: errors.append(f'test {os.path.basename(t)} : {(r.stdout + r.stderr).strip()[-200:]}')
    return n

for name, fn in [('Lua', check_lua), ('JavaScript', check_js), ('JSON', check_json), ('manifests', check_manifests), ('liens pickax_theme', check_theme_links), ('tests Lua', run_tests)]:
    print(f'{name:<20} {fn()} contrôlés')
print('\n'.join(errors) if errors else 'Tout est bon.')
sys.exit(1 if errors else 0)
