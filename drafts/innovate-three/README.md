# Drafts: five directions in three.js

Second round. These stay closer to the current site: the wireframe ring, stars, giant MU, scattering letters, four themes, cursor and header are all here. Throwaway prototypes, not production code.

```bash
pnpm install
bash drafts/innovate-three/assets.sh                                  # media, three.js bundle, fonts
node drafts/innovate-three/build.mjs drafts/innovate-three/out.html   # one self-contained page
```

`head.html` holds the shared kit (renderer, themes, scroll, cards). Each numbered file is one direction. `notes.json` holds the text behind "About this one".
