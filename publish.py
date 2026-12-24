from pathlib import Path
import hashlib,zipfile
root=Path(__file__).resolve().parent
out=root/'downloads'
mac=out/'Velocity_v0.7.5_macOS.zip'
if mac.exists():
    with zipfile.ZipFile(mac) as archive:
        if archive.testzip(): raise ValueError('Invalid archive')
        for f in ('MacOS/Velocity','Resources/index.html','Info.plist'):
            archive.getinfo('Velocity.app/Contents/'+f)
    for name in ['index.html','downloads.html']:
        page=root/name
        html=page.read_text()
        if 'name="mac-build"' not in html:
            html=html.replace('</head>','<meta name="mac-build" content="ready"></head>')
        html=html.replace('<span id="pending">App ZIP unavailable</span>','<a id="macApp" download href="downloads/'+mac.name+'">Download app ZIP <svg><use href="#arrow"/></svg></a>')
        page.write_text(html)
files=sorted(p for p in out.iterdir() if p.suffix in ('.apk','.zip'))
(out/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256(f.read_bytes()).hexdigest()+'  '+f.name+'\n' for f in files))
