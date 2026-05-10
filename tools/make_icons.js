// Generate Cortex launcher icons from icon.svg using sharp.
// Outputs:
//   - icon.png (1024x1024, master source for flutter_launcher_icons)
//   - icon_foreground.png (1024x1024, padded foreground for Android adaptive)
const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

const svg = fs.readFileSync(path.join(__dirname, '..', 'web', 'icon.svg'));

async function main() {
  // Full 1024 icon — the master used by flutter_launcher_icons.
  await sharp(svg, { density: 384 })
    .resize(1024, 1024, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 1 } })
    .png()
    .toFile(path.join(__dirname, 'icon.png'));

  // Foreground (transparent background, glyph 70% scale) for Android
  // adaptive icons. The bg is solid black supplied by the adaptive config.
  const foregroundSvg = svg.toString()
    .replace(/<rect[^>]*\/>/, '');   // drop the black rect; keep glyph only
  await sharp(Buffer.from(foregroundSvg), { density: 384 })
    .resize(1024, 1024, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
    .extend({
      top: 256, bottom: 256, left: 256, right: 256,
      background: { r: 0, g: 0, b: 0, alpha: 0 },
    })
    .resize(1024, 1024)
    .png()
    .toFile(path.join(__dirname, 'icon_foreground.png'));

  console.log('Generated icon.png and icon_foreground.png');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
