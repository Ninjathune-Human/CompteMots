"""Usage : python3 collecter.py [adresse de LanguageTool, par défaut http://127.0.0.1:8081]
Réponses JSON brutes de LanguageTool (serveur local, même version que la VM) et de Grammalecte (même format
que son serveur) pour les 600 phrases du banc, fautives et corrigées. Sert à rejouer le code de l'appli dans node."""
import json, os, sys, urllib.request, urllib.parse
from concurrent.futures import ThreadPoolExecutor
import grammalecte
gc = grammalecte.GrammarChecker('fr')
op = urllib.request.build_opener(urllib.request.ProxyHandler({}))
def lt(t):
    d = urllib.parse.urlencode({'text': t, 'language': 'fr'}).encode()
    with op.open(urllib.request.Request((sys.argv[1] if len(sys.argv) > 1 else 'http://127.0.0.1:8081') + '/v2/check', d), timeout=300) as r: return json.load(r)
def gcj(t):
    out = []
    for i, ligne in enumerate(t.split('\n'), 1):
        g, s = gc.getParagraphErrors(ligne, bSpellSugg=True)
        out.append({'iParagraph': i, 'lGrammarErrors': g, 'lSpellingErrors': s})
    return {'data': out}
ICI = os.path.dirname(os.path.abspath(__file__))
B = json.load(open(os.path.join(ICI, 'phrases-wicopaco.json')))
textes = [t for t, d, a, b in B] + [t[:d] + b + t[d + len(a):] for t, d, a, b in B]
if os.path.exists('lt-cache.json'): L = json.load(open('lt-cache.json'))
else:
    with ThreadPoolExecutor(4) as ex: L = list(ex.map(lt, textes))
    json.dump(L, open('lt-cache.json', 'w'), ensure_ascii=False)
G = [gcj(t) for t in textes]
n = len(B)
json.dump([{'texte': t, 'debut': d, 'faute': a, 'correction': b, 'lt': L[i], 'gc': G[i], 'lt_c': L[n+i], 'gc_c': G[n+i]} for i, (t, d, a, b) in enumerate(B)],
          open('reponses.json', 'w'), ensure_ascii=False, default=list)
print(n)
