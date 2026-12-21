// Rejoue le code de vérification de CompteMots (extrait tel quel de comptemots.html) sur le banc d'essai.
// Usage : node rejouer.js [chemin de comptemots.html]  → métriques par type de faute
const fs = require('fs');
const html = fs.readFileSync(process.argv[2] || __dirname + '/../../comptemots.html', 'utf8');
const a = html.indexOf('/* ---------- orthographe et grammaire'), b = html.indexOf('async function verifier()');
const code = html.slice(html.indexOf('*/', a) + 2, b);
const location = { hostname: 'localhost', protocol: 'http:', href: 'http://localhost/' };
const appli = new Function('location', code + '\nreturn { depuisLT, depuisGC, croiser, ...(typeof confiance === "function" ? { confiance } : {}) };')(location);
const R = JSON.parse(fs.readFileSync(__dirname + '/reponses.json', 'utf8'));
const classe = JSON.parse(fs.readFileSync(__dirname + '/classes.json', 'utf8'));
const S = {};
const niveau = f => (f.sure ?? f.src === 'deux') ? 'confirmée' : 'à vérifier';
for (const [i, r] of R.entries()) {
  const k = classe[i], s = S[k] ??= { n: 0, trouve: 0, conf: 0, sugg: 0, fa_conf: 0, fa_verif: 0, ex: [] };
  const fin = r.debut + r.faute.length, corr = r.texte.slice(0, r.debut) + r.correction + r.texte.slice(fin);
  const F = appli.croiser(r.texte, appli.depuisLT(r.lt), appli.depuisGC(r.gc, r.texte));
  const C = appli.croiser(corr, appli.depuisLT(r.lt_c), appli.depuisGC(r.gc_c, corr));
  s.n++;
  const h = F.filter(f => f.debut < fin && r.debut < f.fin);
  if (h.length) {
    s.trouve++; if (h.some(f => niveau(f) === 'confirmée')) s.conf++;
    const f = h[0]; if (f.sugg[0] != null && r.texte.slice(0, f.debut) + f.sugg[0] + r.texte.slice(f.fin) === corr) s.sugg++;
  }
  for (const f of C) if (f.cat === 'gram' || f.cat === 'orth') { if (niveau(f) === 'confirmée') s.fa_conf++; else s.fa_verif++; }
  s.total_alertes = (s.total_alertes || 0) + F.length;
}
const p = (x, n) => (100 * x / n).toFixed(1).padStart(5) + ' %';
for (const [k, s] of Object.entries(S))
  console.log(`[${k}] ${s.n} phrases | trouvées ${p(s.trouve, s.n)} dont fiables ${p(s.conf, s.n)} | 1re suggestion juste ${p(s.sugg, s.n)} | alertes d'orthographe ou de grammaire sur les phrases corrigées : fiables ${s.fa_conf}, à vérifier ${s.fa_verif}`);
