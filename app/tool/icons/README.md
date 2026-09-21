# Íconos de la app MANGO

Genera **todos** los bitmaps de identidad (launcher Android, app icon iOS, ícono de
notificación y splash nativo) a partir de cuatro SVG.

```bash
npm install
node build-icons.mjs
```

## De dónde sale la geometría

`app/icon/*.svg` — cuatro rendiciones del isotipo, con el encuadre y el trazo ya resueltos:

| Archivo | Qué alimenta |
|---|---|
| `app-icon.svg` | app icon de iOS y launcher legacy de Android (fondo ink, opaco) |
| `app-icon-foreground.svg` | capa `foreground` del adaptive icon y `launch_image` del splash |
| `app-icon-monochrome.svg` | capa `monochrome` (themed icons, Android 13+) |
| `notification-icon.svg` | small icon — blanco sobre transparente |

Las paths son las mismas que `app/assets/brand/` y que
`workflow-assistant/resources/js/components/Mango/mangoIsotype.json`. **Si cambia la marca,
se cambia ahí y se corre este script** — no se editan los PNG a mano.

Dos cosas que los SVG tienen resueltas y conviene no romper:

- **El trazo va ×1.6** respecto del logo. Es un ajuste óptico para tamaños chicos: con el
  trazo original el contorno desaparece a 20 px (el `Icon-App-20x20@1x` de iOS).
- **La capa `foreground` está al 58 % del canvas de 108 dp**, que deja el dibujo dentro del
  círculo de zona segura de 66 dp (radio máximo dibujado: 31,67 dp de 33).

## Lo que el script escribe

Todo bajo `app/`. Sobreescribe en su lugar, así que el `Contents.json` del appiconset de iOS
no se toca: sus `filename` ya son los que el script produce.

- `android/.../res/mipmap-*/` — `ic_launcher`, `ic_launcher_foreground`, `ic_launcher_monochrome`, `launch_image`
- `android/.../res/drawable-*/ic_stat_mango.png`
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` — los 15 PNG
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/` — los 3 PNG

El ícono de marketing de iOS sale **sin canal alpha** (el App Store lo rechaza con alpha); el
script lo verifica al final y falla si se cuela.

## Lo que el script *no* toca

`mipmap-anydpi-v26/ic_launcher.xml`, `values/colors.xml`, `drawable*/launch_background.xml`,
`values*/styles.xml` y `LaunchScreen.storyboard` están escritos a mano y versionados.
