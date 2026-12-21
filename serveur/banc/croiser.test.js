// Tests de non-régression de croiser() sur des cas construits à la main
const fs = require('fs');
const html = fs.readFileSync(process.argv[2] || __dirname + '/../../comptemots.html', 'utf8');
const a = html.indexOf('/* ---------- orthographe et grammaire'), b = html.indexOf('async function verifier()');
const appli = new Function('location', html.slice(html.indexOf('*/', a) + 2, b) + '\nreturn { croiser };')({ hostname: 'x', protocol: 'http:', href: 'http://x/' });
const A = (debut, fin, sugg, cat = 'gram') => ({ debut, fin, cat, msg: 'm', sugg });
let ok = 0, ko = 0;
const t = (nom, c) => { if (c) ok++; else { ko++; console.log('ÉCHEC :', nom); } };
// 1. deux fautes Grammalecte sous une même alerte LanguageTool : aucune n'est perdue
let txt = 'Les enfant sont parti.';
let r = appli.croiser(txt, [A(0, 22, ['Les enfants sont partis.'], 'style')], [A(4, 10, ['enfants']), A(16, 21, ['partis'])]);
t('deux fautes sous une alerte large', r.length === 2);
// 2. même faute, même correction : confirmée et d'accord
txt = 'Il sont parti.';
r = appli.croiser(txt, [A(3, 7, ['est', 'sont'])], [A(3, 7, ['est'])]);
t('accord', r.length === 1 && r[0].src === 'deux' && r[0].accord && r[0].sugg[0] === 'est');
// 3. étendues différentes : la correction commune est retrouvée
txt = 'les troupes française au';
r = appli.croiser(txt, [A(4, 21, ['troupes françaises'])], [A(12, 21, ['françaises'])]);
t('étendues différentes', r.length === 1 && r[0].accord && r[0].sugg[0] === 'troupes françaises' && r[0].debut === 4);
// 4. sans Grammalecte
r = appli.croiser(txt, [A(12, 21, ['françaises'])], null);
t('Grammalecte en panne', r.length === 1 && r[0].src === 'LanguageTool seul');
// 5. alertes sans chevauchement : trois fautes distinctes
r = appli.croiser('a b c d e', [A(0, 1, ['x'])], [A(4, 5, ['y']), A(8, 9, ['z'])]);
t('sans chevauchement', r.length === 3 && r.map(f => f.src).join() === 'LanguageTool,Grammalecte,Grammalecte');
console.log(`${ok} réussis, ${ko} échoués`);
