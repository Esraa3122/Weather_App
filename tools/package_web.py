"""Package the compiled Flutter site with the loopback preview server."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
site = root / 'build/web'
launcher = root / 'tools/web_preview'
dest = root / 'build/distribution/Breeze-Web.zip'


def package():
    for name in ('index.html', 'main.dart.js', 'canvaskit/canvaskit.wasm',
                 'assets/assets/sky/logo.png'):
        if not (site / name).is_file():
            raise FileNotFoundError(f'Missing web asset {name}')
    dest.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(dest, 'w', ZIP_DEFLATED, compresslevel=6) as archive:
        for name in ('README.txt', 'start.py', 'Start-Web.bat'):
            archive.write(launcher / name, 'Breeze-Web/' + name)
        for file in sorted(site.rglob('*')):
            if file.is_file() and not file.name.startswith('.') and file.suffix not in ('.map', '.symbols'):
                archive.write(file, 'Breeze-Web/web/' + file.relative_to(site).as_posix())
    with ZipFile(dest) as archive:
        if archive.testzip() is not None:
            raise ValueError('Invalid preview archive')
    print(f'Packaged {dest.name}')


if __name__ == '__main__':
    package()
