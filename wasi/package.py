"""Bundle the same WASI commands for offline browser and CLI use."""
import base64
import json
from pathlib import Path
import sys
import zipfile

out = Path('build/wasi')
def encode(name):
    return base64.b64encode((out / name).read_bytes()).decode()

licenses = Path('LICENSE').read_text() + '\n' + (Path(sys.argv[1]) / 'LICENSE').read_text()
assets = dict(compiler=encode('simc.wasm'), runner=encode('simrun.wasm'),
              licenses=licenses, worker=Path('wasi/worker.js').read_text(),
              examples={name: Path(f'examples/{name}.sim').read_text() for name in
                        ['recursive', 'hello', 'factorial', 'array', 'points', 'utf8']})
html = Path('wasi/index.html').read_text().replace('/*ASSETS*/', json.dumps(assets).replace('<', r'\u003c'))
(out / 'simula.html').write_text(html)
with zipfile.ZipFile(out / 'crx-simula-wasi.zip', 'w', zipfile.ZIP_DEFLATED) as archive:
    for name in ['simc.wasm', 'simrun.wasm', 'simula.html']:
        archive.write(out / name, name)
    archive.writestr('LICENSE.txt', licenses)
    archive.write('wasi/README.md', 'README.md')
    for name in assets['examples']:
        archive.write(f'examples/{name}.sim')
