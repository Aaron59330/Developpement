#!/usr/bin/env python3
"""Régénère resources/[script]/pickax_theme/pickax.css (feuille commune de toutes les interfaces) à partir des sources
edrp-ui.css + edrp-builder.css + pro.css + menu-style.css + rivals.css, dans cet ordre.   python3 tools/build_css.py"""
import os
T = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'resources', '[script]', 'pickax_theme')
out = ('/* Feuille de style commune de toutes les interfaces : assemblage (dans cet ordre) de edrp-ui.css + edrp-builder.css + pro.css + menu-style.css + rivals.css.\n'
       '   Modifie les fichiers sources puis relance :  python3 tools/build_css.py   (ou modifie directement ce fichier). */\n')
for n in ('fonts.css', 'edrp-ui.css', 'edrp-builder.css', 'pro.css', 'menu-style.css', 'rivals.css'):
    out += f'\n/* ═════ {n} ═════ */\n' + open(os.path.join(T, n), encoding='utf-8').read() + '\n'
open(os.path.join(T, 'pickax.css'), 'w', encoding='utf-8').write(out)
print('pickax.css régénéré')
