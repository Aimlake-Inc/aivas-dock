"""Package the complete portable Windows build, including runtime notices."""
import hashlib,json,subprocess,zipfile
from pathlib import Path

target = Path('target/x86_64-pc-windows-gnu/release')
out = Path('target/AIVAS-Dock-0.1.53-win64.zip')
files = {'muelle.exe':'AIVAS-Dock.exe',
         'muelle_hook.dll':'aivas_dock_hook.dll','WebView2Loader.dll':'WebView2Loader.dll'}
meta = json.loads(subprocess.check_output(['cargo','metadata','--locked','--offline','--format-version','1','--filter-platform','x86_64-pc-windows-gnu']))
notices = ['AIVAS Dock: see LICENSE for Aimlake public use terms. Muelle contributors: see third-party/Muelle-MIT.txt (MIT).','Microsoft Edge WebView2 Runtime: https://developer.microsoft.com/microsoft-edge/webview2/']
for item in meta['packages']:
    if not item['source']: continue
    root=Path(item['manifest_path']).parent
    notices.append('{} {}  {}  {}'.format(item['name'],item['version'],item['license'],item['repository'] or ''))
    for p in sorted(root.iterdir()):
        if p.is_file() and p.name.lower().startswith(('license','notice','copying')):
            notices.append(p.read_text(errors='replace'))
for name in ('react','react-dom','scheduler','@tauri-apps/api'):
    root=Path('apps/settings/node_modules')/name
    if name=='scheduler' and not root.exists():
        root=Path('apps/settings/node_modules/react-dom').resolve().parent/name
    notices.append(name)
    for p in root.glob('LICENSE*'):
        if p.is_file(): notices.append(p.read_text())
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for src,dst in files.items():
        binary=(target/src).read_bytes()
        assert binary.startswith(b'MZ')
        if src!='WebView2Loader.dll': assert 'AIVAS Dock'.encode('utf-16le') in binary
        z.writestr(dst,binary)
    for p in ['LICENSE','START-HERE.txt','apps/settings/wallpapers/SOURCES.md']:
        z.write(p,Path(p).name)
    z.write('third-party/Muelle-MIT.txt')
    z.writestr('THIRD-PARTY.txt','\n\n'.join(notices))
with zipfile.ZipFile(out) as z:
    assert [p for p in z.namelist() if p.lower().endswith('.exe')] == ['AIVAS-Dock.exe']
    app=z.read('AIVAS-Dock.exe')
    assert b'--settings' in app and b'AIVAS-Dock-Settings.exe' not in app
    assert z.testzip() is None
print(out, out.stat().st_size, hashlib.sha256(out.read_bytes()).hexdigest())
