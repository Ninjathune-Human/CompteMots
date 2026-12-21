# Banc d'essai du correcteur · Checker test bench

600 phrases de Wikipédia corrigées par ses contributeurs (WiCoPaCo, LIMSI/CNRS) : un mot fautif, sa correction.
600 Wikipedia sentences fixed by its editors (WiCoPaCo, LIMSI/CNRS): one wrong word and its correction.

1. `python3 collecter.py http://IP-DE-LA-VM:8088` : réponses de LanguageTool et Grammalecte (Grammalecte en Python, paquet `python3-grammalecte`).
2. `node rejouer.js` : rejoue le code de vérification de `comptemots.html` ; fautes trouvées, fiables, première suggestion juste, alertes sur les phrases corrigées.
3. `node croiser.test.js` : tests de non-régression de la fusion des deux correcteurs.
