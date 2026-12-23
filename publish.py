from pathlib import Path
import hashlib,zipfile
root=Path(__file__).resolve().parent/'site'
out=root/'downloads'
mac=out/'Velocity_v0.7.5_macOS.zip'
page=root/'downloads.html'
html=page.read_text(encoding='utf8')
if mac.exists():
    with zipfile.ZipFile(mac) as archive:
        assert archive.testzip() is None
        for f in ('MacOS/Velocity','Resources/index.html','Info.plist'):
            assert 'Velocity.app/Contents/'+f in archive.namelist()
    for old,new in [
      ('Source kit · Requires Xcode Command Line Tools','Apple silicon &amp; Intel · Experimental · Not notarized'),
      ('Velocity_v0.7.5_Mac_Source.zip',mac.name),
      ('>Mac source <','>Download ZIP <'),
      ('The Mac download contains source code. Extract it and run <code>bash Build.command</code> in the mac folder using Terminal. Open the resulting ZIP to get Velocity.app.', 'Extract the ZIP to get Velocity.app. The <a href="downloads/Velocity_v0.7.5_Mac_Source.zip" download>Mac source kit</a> is also available.')]:
        assert old in html
        html=html.replace(old,new)
    home=root/"index.html"
    home.write_text(home.read_text(encoding="utf8").replace("</head>",'<meta name="mac-build" content="ready"></head>'),encoding="utf8")
    page.write_text(html,encoding='utf8')
files=sorted(p for p in out.iterdir() if p.suffix in ('.apk','.zip'))
(out/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256(f.read_bytes()).hexdigest()+'  '+f.name+'\n' for f in files))
