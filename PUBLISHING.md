# Velocity for GitHub Pages

This package uses the same root-level layout as leocebillo/Velocity. Upload the extracted contents on main. Include .github/workflows/velocity.yml. If the browser uploader skips that folder, use Add file → Create new file and paste the supplied workflow into that exact path.

Choose GitHub Actions under Settings → Pages. Run Velocity downloads under Actions on main. The Mac runner compiles both architectures, checks the signature and ZIP, adds the app beside the source, updates checksums and deploys the site. A failed build leaves the previous deployment in place. Check the Actions log before announcing availability.

For a branch-hosted site you can instead build on a Mac with bash mac/Build.command, move the resulting Velocity_v0.7.5_macOS.zip into downloads/, run python3 publish.py and upload the updated files. Keep the source ZIP. The app is experimental and not notarized.
