# Moneditas: first Google Play release, filled in

The kit's `docs/play-first-release.md` with Moneditas' values, in the Console's order. Texts are copied
from `listing.es-419.md` and `listing.en-US.md`; if those change, change this too. Images are in
`build/store/` (run `tools/store.sh` first).

## 1. App details

| Field | Enter |
|---|---|
| App name | `Moneditas: monedas y billetes` |
| Package name | `com.churrinche.moneditas` (Check availability) |
| Default language | Español (Latinoamérica), es-419 |
| App or game | Game |
| Free or paid | Free |
| Declarations | Tick both |

## 2. Set up your app

| Field | Enter |
|---|---|
| Privacy policy URL | `https://churrinche-games.github.io/moneditas/privacy/` |
| Sign-in details (App access) | All functionality is available without special access |
| Ads | No, the app does not contain ads |
| Content rating | Email `churrinchegames@gmail.com`; category All Other App Types (or Game). **No** to every question. The coins and bills are pictures: nothing is bet, won or bought, so it isn't gambling or simulated gambling. No digital purchases. |
| Target audience | 13+ (13–15, 16–17, 18+). Appeal to children: No. |
| Data safety | Collects or shares user data: **No** |
| Government apps | No |
| Financial features | None. The money in the game is pictures; the app has no financial features. |
| Health | None |
| Others, if asked | News app: No. Advertising ID: No. |

## 3. Manage how your app is organized and presented

### Category and contact details

| Field | Enter |
|---|---|
| App or game | Game |
| Category | Puzzle |
| Tags | Puzzle, Casual, plus any other fitting one from the Console's list (Offline and Single player aren't offered) |
| Email | `churrinchegames@gmail.com` |
| Phone | (empty) |
| Website | `https://churrinche-games.github.io` |

### Store listing, es-419 (default)

App name

```
Moneditas: monedas y billetes
```

Short description

```
Juntá monedas iguales hasta llegar a los billetes. Gratis y sin anuncios.
```

Full description

```
Moneditas es un juego de juntar piezas en un tablero de 4×4, con la plata argentina: deslizá y, cuando dos monedas iguales se tocan, se juntan en la siguiente. De 5 centavos a 10, de 10 a 25… hasta los billetes.

Son 17 piezas, de la moneda de 5 centavos al billete de $20.000. Llegar al billete de $100 es ganar; después, el desafío es completar el álbum.

• Un álbum con las 17 piezas: cada una cuenta qué se compraba con ella cuando salió (un chicle de globo, un huevito de chocolate, sobres de figuritas del Mundial…).
• Monedas y billetes dibujados en grabado, con soles, cabildos, árboles y animales autóctonos.
• Partida infinita y récord de puntos, contados en pesos.
• Música y sonidos propios. Español e inglés. Funciona sin conexión.

Los dibujos son simplificados a propósito: no reproducen billetes ni monedas reales.

Sin anuncios, sin cuentas y sin recopilar datos: la partida se guarda solo en tu teléfono.

Moneditas es software libre. El código está en GitHub.
```

### Store listing, en-US (Manage translations › Add your own translations)

App name

```
Moneditas: Coins to Bills
```

Short description

```
Merge equal Argentine coins until you reach the bills. Free, with no ads.
```

Full description

```
Moneditas is a merge game on a 4×4 board, played with Argentine money: swipe, and when two equal coins meet they merge into the next one. From 5 centavos to 10, from 10 to 25… all the way up to the bills.

There are 17 pieces, from the 5-centavo coin to the 20,000-peso bill. Making the 100-peso bill wins the game; after that, the challenge is completing the album.

• An album of all 17 pieces: each tells what it bought when it came out (a bubble-gum chew, a chocolate surprise egg, packs of World Cup stickers…).
• Coins and bills drawn as engravings, with suns, old town halls, trees and native animals.
• Endless play and a best score, counted in pesos.
• Original music and sounds. Spanish and English. Works offline.

The drawings are deliberately simplified: they don't reproduce real coins or bills.

No ads, no accounts and no data collection: your game is saved only on your phone.

Moneditas is free software. The source code is on GitHub.
```

### Images (both languages; `build/store/`)

Screenshots in this order: board, new-piece, album, win.

| Slot | es-419 | en-US |
|---|---|---|
| App icon 512×512 | `icon-512.png` | same file |
| Feature graphic 1024×500 | `feature-es-419.png` | `feature-en-US.png` |
| Phone | `screenshots/es-419/1080x1920-{board,new-piece,album,win}.png`, then `1080x2160-…` | `screenshots/en-US/…` |
| 7-inch tablet | `screenshots/es-419/1080x1920-…` | `screenshots/en-US/1080x1920-…` |
| 10-inch tablet | `screenshots/es-419/1536x2048-…` | `screenshots/en-US/1536x2048-…` |
| Desktop (Chromebook) | `screenshots/es-419/1920x1080-…` | `screenshots/en-US/1920x1080-…` |
| Video | (empty) | |

Tick that the store assets were **made with AI**.

## 4. The first bundle and release

1. Claude builds `build/android/moneditas.aab`, signed with the upload key (secret prompt, password
   file deleted right after).
2. Closed testing, or Production if the Dashboard allows it. Upload the `.aab`; Play App Signing is
   enrolled with it.
3. Release name `0.1.0` (version code 1). Release notes:

   es-419
   ```
   Primera versión: de 5 centavos a $20.000, y un álbum con las 17 piezas.
   ```
   en-US
   ```
   First release: from 5 centavos to 20,000 pesos, and an album of all 17 pieces.
   ```
4. Countries: all. Send for review.
5. Record the date and the store URL in `docs/release-checklist.md`.
