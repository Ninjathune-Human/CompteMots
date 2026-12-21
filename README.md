<p align="center">
  <img src="banner.svg" alt="CompteMots" width="100%">
</p>

# CompteMots

**[Ouvrir l'application · Open the app](https://ninjathune-human.github.io/CompteMots/)**

## Français

Compter les mots d'un document sans rien installer : un fichier Word, un PDF, ou des pages photographiées au téléphone. Signes, lignes, paragraphes, pages et feuillets en plus, et vérification de l'orthographe et de la grammaire, sur PC, iPad et iPhone.

**Principes**

- Local : le comptage se fait dans le navigateur, aucun fichier ne quitte l'appareil. Pas de compte.
- Orthographe et grammaire : vérification croisée par [LanguageTool](https://languagetool.org) et [Grammalecte](https://grammalecte.net), installés sur votre propre serveur ; chaque alerte est classée « fiable » ou « à vérifier » selon la fiabilité de sa famille, mesurée sur un banc d'essai de 600 phrases ; les mots acceptés ne sont plus signalés. Le texte ne part chez aucun tiers. Installation sur une VM Debian : `curl -fsSL https://ninjathune-human.github.io/CompteMots/serveur/installer.sh | sudo bash`, puis ouvrir `http://IP-DE-LA-VM:8088/`.
- Un mot est une suite sans espace contenant une lettre ou un chiffre, comme dans Word.
- Word : texte, notes et zones de texte lus dans le fichier. PDF : texte de la page, ou reconnaissance si la page est scannée. Photo : reconnaissance de caractères en français.
- Un seul fichier, `comptemots.html`, sans build : les bibliothèques arrivent du CDN à version figée, à leur premier usage.

## English

Count the words of a document without installing anything: a Word file, a PDF, or pages photographed with a phone. Characters, lines, paragraphs, pages and standard French "feuillets" too, plus spelling and grammar checking, on PC, iPad and iPhone.

**How it works**

- Local: counting runs in the browser, no file leaves the device. No account.
- Spelling and grammar: cross-checked by [LanguageTool](https://languagetool.org) and [Grammalecte](https://grammalecte.net) on your own server; each alert is marked reliable or to be checked according to how reliable its kind proved on a 600-sentence test bench; accepted words are no longer flagged. The text never goes to a third party. Install on a Debian VM: `curl -fsSL https://ninjathune-human.github.io/CompteMots/serveur/installer.sh | sudo bash`, then open `http://VM-IP:8088/`.
- A word is a run of non-space characters holding a letter or digit, as in Word.
- Word: text, notes and text boxes read from the file. PDF: the page's text, or recognition on scanned pages. Photo: French character recognition.
- One file, `comptemots.html`, no build step: libraries load from a CDN at pinned versions, on first use.

## Licences · Licenses

CompteMots : [MIT](LICENSE). Les composants gardent leur propre licence · Components keep their own license.

| Composant · Component | Licence · License |
|---|---|
| [JSZip](https://stuk.github.io/jszip/) 3.10.1 | MIT ou · or GPL v3 |
| [docx-preview](https://github.com/VolodymyrBaydalka/docxjs) 0.4.1 | Apache 2.0 |
| [pdf.js](https://mozilla.github.io/pdf.js/) 3.11.174 | Apache 2.0 |
| [tesseract.js](https://tesseract.projectnaptha.com/) 5.1.1 | Apache 2.0 |
| Icônes · Icons : [Phosphor Icons](https://phosphoricons.com/) 2.1.1 | MIT |
| Geist ([Fontsource](https://fontsource.org/)) | OFL 1.1 |
| [LanguageTool](https://languagetool.org) 6.6 (serveur auto-hébergé · self-hosted server) | LGPL 2.1 |
| [Grammalecte](https://grammalecte.net) (paquet Debian · Debian package) | GPL 3 |
| Banc d'essai · Test bench : [WiCoPaCo](https://wicopaco.limsi.fr/) (LIMSI/CNRS, phrases de Wikipédia · Wikipedia sentences) | CC BY-SA |
