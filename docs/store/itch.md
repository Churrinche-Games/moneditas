# Moneditas: itch.io page

`churrinche-games.itch.io/moneditas`. The description field is rich text, not Markdown: open
`build/itch-description.html` (made from the description below), select all, copy and paste it in,
so the bold, lists and links come along. The Play links work once the app is approved.

## Edit game

| Field | Enter |
|---|---|
| Title | Moneditas |
| Project URL | `moneditas` |
| Short description or tagline | `De moneditas a billetes. / From small change to big bills.` |
| Classification | Games |
| Kind of project | HTML |
| Release status | Released |
| Pricing | **$0 or donate** (pay what you want), suggested donation empty |
| Uploads | `build/moneditas-web.zip` through butler (below), "This file will be played in the browser" |
| Embed options | Viewport 540 × 960; Mobile friendly (orientation: portrait); Fullscreen button; no scrollbars |
| Genre | Puzzle |
| Tags | 2048, merge, puzzle, casual, argentina, singleplayer, offline |
| AI generation disclosure | Yes: code, graphics, sounds, text |
| Custom noun | (empty) |
| Community | Comments |
| Visibility | Public, once the upload is in |
| Cover image | `build/store/cover-630x500.png` |
| Screenshots | `build/store/screenshots/en-US/1080x1920-{board,new-piece,album,win}.png` |

## Description

---

**Moneditas** es un juego de juntar piezas en un tablero de 4×4, con la plata argentina: deslizá y,
cuando dos monedas iguales se tocan, se juntan en la siguiente. De 5 centavos a 10, de 10 a 25…
hasta los billetes.

Son 17 piezas, de la moneda de 5 centavos al billete de $20.000. Llegar al billete de $100 es ganar;
después, el desafío es completar el álbum.

- Un álbum con las 17 piezas: cada una cuenta qué se compraba con ella cuando salió.
- Monedas y billetes dibujados en grabado, con soles, cabildos, árboles y animales autóctonos.
- Partida infinita y récord de puntos, contados en pesos.
- Música y sonidos propios. Español e inglés. Sin anuncios, sin cuentas, sin recopilar datos.

Jugalo acá en el navegador, o en Android desde
[Google Play](https://play.google.com/store/apps/details?id=com.churrinche.moneditas).

**Moneditas** is a merge game on a 4×4 board, played with Argentine money: swipe, and when two equal
coins meet they merge into the next one. From 5 centavos to 10, from 10 to 25… all the way up to the
bills.

There are 17 pieces, from the 5-centavo coin to the 20,000-peso bill. Making the 100-peso bill wins
the game; after that, the challenge is completing the album.

- An album of all 17 pieces: each tells what it bought when it came out.
- Coins and bills drawn as engravings, with suns, old town halls, trees and native animals.
- Endless play and a best score, counted in pesos.
- Original music and sounds. Spanish and English. No ads, no accounts, no data collection.

Play it here in your browser, or on Android from
[Google Play](https://play.google.com/store/apps/details?id=com.churrinche.moneditas).

The drawings are deliberately simplified: they don't reproduce real coins or bills.

🐛 **Moneditas es gratis y lo va a seguir siendo. / Moneditas is free and will stay free.**
Si te gusta / If you enjoy it: [Cafecito](https://cafecito.app/churrinche-games) ·
[GitHub Sponsors](https://github.com/sponsors/Churrinche-Games) · [Ko-fi](https://ko-fi.com/churrinchegames)

Código / Source: [github.com/Churrinche-Games/moneditas](https://github.com/Churrinche-Games/moneditas)

---

## Upload

After the page exists (it can stay as a draft):

```sh
tools/export.sh web
~/.local/bin/butler push build/web churrinche-games/moneditas:web
```
