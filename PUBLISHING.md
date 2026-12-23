# Velocity browser downloads

Open site/index.html locally to preview the website. All assets are bundled. No npm, tokens, tracking, external fonts or third-party analytics are required.

## Publish with automatic Mac builds

1. Create a GitHub repository on the main branch. Upload the contents of this extracted package at the repository root. Keep site/ and mac/ intact alongside publish.py, PUBLISHING.md, README.md and .github/workflows/velocity.yml. GitHub Desktop or git will include the hidden .github directory.
2. If using GitHub's web uploader, check that the workflow appears in the repository. If it was skipped, use Add file → Create new file, enter .github/workflows/velocity.yml and paste the contents of the packaged velocity.yml. Commit to main.
3. In Settings → Pages choose GitHub Actions as the source. Under Actions → Velocity downloads select Run workflow on main. Open the deployment URL shown by the publish job. Future pushes to main trigger another build.
4. Verify the download buttons on the deployed site. A successful Mac build gives visitors a universal ZIP. If compilation fails, the site still offers the explicitly labelled Mac source kit and the other downloads. Inspect the Mac build step in Actions before announcing Mac availability.

The Mac alpha is a new WebKit port of the tablet interface for macOS 13+. It has not been tested on a Mac. The build creates a local ad hoc signature only. It is not Developer ID signed or notarized. macOS may block it. For a wider public release, test on both architectures and arrange Apple signing and notarization.

## Static hosting without a workflow

Upload just the contents of site/ with index.html at the repository root. In Settings → Pages choose Deploy from a branch, main, / (root). This serves the Windows ZIP, Android APK and Mac source kit. The Mac app requires the workflow or a local Mac build. All paths work under a GitHub Pages project subdirectory.

## Release checklist

- Windows and Android are the original 0.7.5 alpha packages. The Windows archive includes project source and tests. Review the included files before making the repo public. Keep the Android signing key private and use the same key for updates.
- For a new version update the version, links and sizes in site/downloads.html, publish.py, the workflow and mac/ build files together. Replace the downloads, rebuild the Mac source ZIP from mac/ and run python3 publish.py to refresh checksums. Only run the Mac link replacement in a staging copy.
- For iOS replace the Coming later text in site/downloads.html with the real TestFlight or App Store link when available. Update the FAQ and the platform selector in site/site.js.
- The Windows interface previews were captured from the bundled HTML with simulated host messages. The wallpapers come from the browser itself.

## Multiple pages and support
The homepage, features.html, downloads.html and mission.html share the same site/ directory. Include config.js and site.js. On this version, download text and FAQ edits belong in downloads.html, and homepage links are in site.js. Keep download filenames and versions consistent with publish.py.

Set donationURL in site/config.js to your own public HTTPS donation page to enable the Donate button. The default opens an issue draft requesting a link. Enable Issues in the repository if using that fallback. Project Pages infer the repository from the deployed address. Change repository in config.js for custom domains. Never put a secret key here.
