# Cortex · Privacy Policy

Standalone bilingual (AR/EN) privacy policy page. Drop this folder onto any
static host — Apple App Store Connect and Google Play Console both accept any
public HTTPS URL.

## Fastest publish (no account, ~30 seconds)

1. Visit https://app.netlify.com/drop
2. Drag the **whole `privacy/` folder** onto the drop zone.
3. Netlify gives you a URL like `https://gleaming-cortex-priv.netlify.app/`.
4. Copy that URL into App Store Connect → App Information → Privacy Policy URL,
   and into Google Play Console → App content → Privacy policy.

That's it. You can later swap to a custom domain.

## Other free options

### GitHub Pages
```sh
# in a new repo (e.g. cortex-privacy)
git init && git add . && git commit -m "init"
git branch -M main
git remote add origin https://github.com/<you>/cortex-privacy.git
git push -u origin main
# Settings → Pages → Source: main, Folder: /(root) → save
# URL: https://<you>.github.io/cortex-privacy/
```

### Vercel
```sh
npm i -g vercel
vercel
# pick scope → confirm name → confirm directory
# URL: https://cortex-privacy-<hash>.vercel.app/
```

### Cloudflare Pages
1. Push to GitHub.
2. Cloudflare dashboard → Workers & Pages → Create → Pages → Connect Git.
3. Build command: empty. Output directory: `.`.

### Surge
```sh
npm i -g surge
surge .
# follow prompts; pick a subdomain
```

## What the page does

- Bilingual (AR default, EN toggle in sticky header)
- True-black theme matching the app
- IBM Plex Sans Arabic / Latin / Mono via Google Fonts
- `?lang=en` query param or `#en` hash, persists to localStorage
- No tracking, no analytics, no third-party JS
- Single self-contained file — copy / move freely

## Contact

The page lists `alofi9899@gmail.com` as the support contact.
