/**
 * Genera todos los bitmaps de identidad de la app MANGO desde los SVG de `app/icon/`.
 *
 * Fuente unica de la geometria: `app/icon/*.svg`, que a su vez usan las mismas paths que
 * `app/assets/brand/` y que `workflow-assistant/resources/js/components/Mango/mangoIsotype.json`.
 * No hay medidas hardcodeadas de la marca aca — solo tamanos de destino.
 *
 * Uso:  npm install && node build-icons.mjs
 */
import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const AQUI = dirname(fileURLToPath(import.meta.url));
const APP = resolve(AQUI, '../..');
const ICON = join(APP, 'icon');
const RES = join(APP, 'android/app/src/main/res');
const IOS = join(APP, 'ios/Runner');

const INK = { r: 0x0a, g: 0x09, b: 0x08 };

/** Buckets de densidad de Android. El multiplicador es sobre el tamano en dp. */
const DENSIDADES = [
  ['mdpi', 1],
  ['hdpi', 1.5],
  ['xhdpi', 2],
  ['xxhdpi', 3],
  ['xxxhdpi', 4],
];

/**
 * Rasteriza cada SVG una sola vez a 2048 y de ahi baja a cada tamano: downsamplear con
 * Lanczos da mejor antialias en los tamanos chicos (24 px) que rasterizar el vector directo.
 */
const cache = new Map();
async function master(nombre) {
  if (!cache.has(nombre)) {
    const svg = await readFile(join(ICON, nombre));
    cache.set(nombre, await sharp(svg, { density: 144 }).resize(2048, 2048).png().toBuffer());
  }
  return cache.get(nombre);
}

let escritos = 0;

async function emitir(origen, destino, tamano, { opaco = false } = {}) {
  let pipe = sharp(await master(origen)).resize(tamano, tamano, {
    fit: 'contain',
    background: { r: 0, g: 0, b: 0, alpha: 0 },
  });
  // El App Store rechaza el icono de marketing con canal alpha.
  if (opaco) pipe = pipe.flatten({ background: INK }).removeAlpha();

  const ruta = join(APP, destino);
  await mkdir(dirname(ruta), { recursive: true });
  await writeFile(ruta, await pipe.png({ compressionLevel: 9 }).toBuffer());
  escritos++;
}

/** Emite un bitmap por bucket de densidad, a `dp` * multiplicador. */
async function porDensidad(origen, plantilla, dp, opciones) {
  for (const [bucket, mult] of DENSIDADES) {
    await emitir(origen, plantilla.replace('{d}', bucket), Math.round(dp * mult), opciones);
  }
}

// ── Android ────────────────────────────────────────────────────────────────────
// Launcher legacy (pre API 26): el icono completo, con fondo.
await porDensidad('app-icon.svg', 'android/app/src/main/res/mipmap-{d}/ic_launcher.png', 48, { opaco: true });
// Adaptive icon (API 26+): el fondo es @color/ink, aca van las capas dibujadas.
await porDensidad('app-icon-foreground.svg', 'android/app/src/main/res/mipmap-{d}/ic_launcher_foreground.png', 108);
await porDensidad('app-icon-monochrome.svg', 'android/app/src/main/res/mipmap-{d}/ic_launcher_monochrome.png', 108);
// Small icon de notificacion: blanco sobre transparente, Android lo tinta por notificacion.
await porDensidad('notification-icon.svg', 'android/app/src/main/res/drawable-{d}/ic_stat_mango.png', 24);
// Splash nativo: el isotipo centrado sobre el @color/ink del layer-list.
await porDensidad('app-icon-foreground.svg', 'android/app/src/main/res/mipmap-{d}/launch_image.png', 160);

// ── iOS ────────────────────────────────────────────────────────────────────────
// Los nombres salen tal cual del Contents.json del appiconset, que no se toca.
const APPICON = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
const ICONOS_IOS = [
  ['Icon-App-20x20@1x.png', 20],
  ['Icon-App-20x20@2x.png', 40],
  ['Icon-App-20x20@3x.png', 60],
  ['Icon-App-29x29@1x.png', 29],
  ['Icon-App-29x29@2x.png', 58],
  ['Icon-App-29x29@3x.png', 87],
  ['Icon-App-40x40@1x.png', 40],
  ['Icon-App-40x40@2x.png', 80],
  ['Icon-App-40x40@3x.png', 120],
  ['Icon-App-60x60@2x.png', 120],
  ['Icon-App-60x60@3x.png', 180],
  ['Icon-App-76x76@1x.png', 76],
  ['Icon-App-76x76@2x.png', 152],
  ['Icon-App-83.5x83.5@2x.png', 167],
  ['Icon-App-1024x1024@1x.png', 1024],
];
for (const [nombre, tamano] of ICONOS_IOS) {
  await emitir('app-icon.svg', join(APPICON, nombre), tamano, { opaco: true });
}

// Launch screen de iOS: el storyboard declara la imagen en 180x180 @1x.
const LAUNCH = 'ios/Runner/Assets.xcassets/LaunchImage.imageset';
for (const [nombre, tamano] of [['LaunchImage.png', 180], ['LaunchImage@2x.png', 360], ['LaunchImage@3x.png', 540]]) {
  await emitir('app-icon-foreground.svg', join(LAUNCH, nombre), tamano);
}

// ── Ficha de Google Play ───────────────────────────────────────────────────────
// No van en `assets/` a proposito: son material de la ficha de la tienda, y todo lo
// que vive en `assets/` se empaqueta dentro del APK.
const PLAY = 'store/play';
const BRAND = join(APP, 'assets/brand');

/** Multiplica el alpha de un PNG. `dest-in` conserva el destino donde el origen tiene alpha. */
async function atenuar(png, alpha) {
  return sharp(png)
    .ensureAlpha()
    .composite([
      {
        input: Buffer.from([255, 255, 255, Math.round(255 * alpha)]),
        raw: { width: 1, height: 1, channels: 4 },
        tile: true,
        blend: 'dest-in',
      },
    ])
    .png()
    .toBuffer();
}

async function escribirPlay(nombre, buffer) {
  const ruta = join(APP, PLAY, nombre);
  await mkdir(dirname(ruta), { recursive: true });
  await writeFile(ruta, buffer);
  escritos++;
  return ruta;
}

// Icono de la ficha: 512x512. Play lo pide de 32 bits, asi que — al reves que el
// icono de marketing de iOS, que se rechaza si trae alpha — este conserva el canal,
// opaco pero presente. El `flatten` quema la transparencia contra el ink y el
// `ensureAlpha` vuelve a agregar el cuarto canal.
const iconoPlay = await sharp(await master('app-icon.svg'))
  .resize(512, 512, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
  .flatten({ background: INK })
  .ensureAlpha()
  .png({ compressionLevel: 9 })
  .toBuffer();
await escribirPlay('icono-512.png', iconoPlay);

// Grafico destacado: 1024x500, sin alpha (Play lo quiere de 24 bits). Ink, el
// logo centrado y el isotipo saliendose por el borde derecho como marca de agua,
// el mismo gesto que la fruta flotando de la landing.
const ANCHO = 1024;
const ALTO = 500;
const LOGO_ANCHO = 430;
const LOGO_ALTO = Math.round((LOGO_ANCHO * 110) / 329); // el viewBox del logo es 329x110
const FRUTA = 460;
const FRUTA_X = 720; // se sale por el borde derecho: solo entran 1024 - 720 px
const FRUTA_Y = 20;

const logo = await sharp(await readFile(join(BRAND, 'mango-logo-dark.svg')), { density: 288 })
  .resize(LOGO_ANCHO, LOGO_ALTO, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
  .png()
  .toBuffer();

// sharp no compone nada que se pase del lienzo, asi que la parte que "sale" por el
// borde se recorta aca en vez de dejarla colgando con un left fuera de rango.
const frutaEntera = await atenuar(
  await sharp(await readFile(join(BRAND, 'mango-mark-dark.svg')), { density: 288 })
    .resize(FRUTA, FRUTA, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
    .png()
    .toBuffer(),
  0.08,
);
const fruta = await sharp(frutaEntera)
  .extract({ left: 0, top: 0, width: Math.min(FRUTA, ANCHO - FRUTA_X), height: FRUTA })
  .png()
  .toBuffer();

const destacado = await sharp({
  create: { width: ANCHO, height: ALTO, channels: 4, background: { ...INK, alpha: 1 } },
})
  .composite([
    // La fruta primero: queda debajo del logo.
    { input: fruta, left: FRUTA_X, top: FRUTA_Y },
    {
      input: logo,
      left: Math.round((ANCHO - LOGO_ANCHO) / 2),
      top: Math.round((ALTO - LOGO_ALTO) / 2),
    },
  ])
  .flatten({ background: INK })
  .removeAlpha()
  .png({ compressionLevel: 9 })
  .toBuffer();
await escribirPlay('grafico-destacado-1024x500.png', destacado);

console.log(`${escritos} bitmaps escritos.`);

// Chequeo de humo: el icono de marketing no puede tener alpha.
const marketing = await sharp(join(APP, APPICON, 'Icon-App-1024x1024@1x.png')).metadata();
console.log(`Icon-App-1024x1024@1x.png -> ${marketing.width}x${marketing.height}, canales ${marketing.channels}, alpha ${marketing.hasAlpha}`);
if (marketing.hasAlpha) {
  console.error('ERROR: el icono de marketing de iOS quedo con canal alpha.');
  process.exitCode = 1;
}

// Play, al reves: el icono de la ficha TIENE que ser de 32 bits y el grafico
// destacado de 24. Las dos reglas son faciles de romper sin darse cuenta.
const iconoMeta = await sharp(join(APP, PLAY, 'icono-512.png')).metadata();
console.log(`icono-512.png -> ${iconoMeta.width}x${iconoMeta.height}, canales ${iconoMeta.channels}, alpha ${iconoMeta.hasAlpha}`);
if (!iconoMeta.hasAlpha || iconoMeta.width !== 512 || iconoMeta.height !== 512) {
  console.error('ERROR: el icono de Play tiene que ser 512x512 de 32 bits (con canal alpha).');
  process.exitCode = 1;
}

const destacadoMeta = await sharp(join(APP, PLAY, 'grafico-destacado-1024x500.png')).metadata();
console.log(`grafico-destacado-1024x500.png -> ${destacadoMeta.width}x${destacadoMeta.height}, canales ${destacadoMeta.channels}, alpha ${destacadoMeta.hasAlpha}`);
if (destacadoMeta.hasAlpha || destacadoMeta.width !== 1024 || destacadoMeta.height !== 500) {
  console.error('ERROR: el grafico destacado tiene que ser 1024x500 sin canal alpha.');
  process.exitCode = 1;
}
