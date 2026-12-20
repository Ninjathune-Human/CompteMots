#!/usr/bin/env python3
"""Banc d'essai : passe des phrases pièges dans LanguageTool (avec Grammalecte intégré) et dans Grammalecte seul."""
import json, sys, urllib.parse, urllib.request

def post(url, data):
    req = urllib.request.Request(url, data=urllib.parse.urlencode(data).encode())
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.load(r)

phrases = json.load(open(sys.argv[1], encoding="utf-8"))
for texte, attendu in phrases:
    lt = post("http://127.0.0.1:8088/v2/check", {"text": texte, "language": "fr"})
    a = " ; ".join(
        f"{texte[m['offset']:m['offset'] + m['length']]}>{'|'.join(x['value'] for x in m['replacements'][:3])} [{m['rule']['id']}]"
        for m in lt["matches"])
    try:
        g = post("http://127.0.0.1:8085/gc_text/fr", {"text": texte})
        erreurs = []
        for para in g.get("data", []):
            for e in para.get("lGrammarErrors", []) + para.get("lSpellingErrors", []):
                erreurs.append(f"{texte[e['nStart']:e['nEnd']]}>{'|'.join(e.get('aSuggestions', [])[:3])}")
        gtxt = " ; ".join(erreurs)
    except Exception as ex:
        gtxt = f"erreur : {ex}"
    print(f"• {texte}\n    attendu      : {', '.join(attendu) or 'aucune faute'}\n    LT+Gramm.    : {a or '-'}\n    Grammalecte  : {gtxt or '-'}")
