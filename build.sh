set -e
mkdir -p site/models w/data w/ort
cp index.html site/
cd w
npm pack @imgly/background-removal-data@1.4.5 onnxruntime-web@1.21.0
tar xzf imgly-background-removal-data-1.4.5.tgz -C data
tar xzf onnxruntime-web-1.21.0.tgz -C ort
cd ..
cp w/ort/package/dist/ort.wasm.min.js w/ort/package/dist/ort-wasm-simd-threaded.mjs w/ort/package/dist/ort-wasm-simd-threaded.wasm site/
python3 - <<'PY'
import json
d='w/data/package/dist/'
c=json.load(open(d+'resources.json'))['/models/small']['chunks']
b=b''.join(open(d+x['hash'],'rb').read() for x in c)
h=(len(b)+1)//2
open('site/models/isnet0.wasm','wb').write(b[:h])
open('site/models/isnet1.wasm','wb').write(b[h:])
PY
cd site
sha256sum -c <<'SUM'
c6f1cbcc749e75cb6d9d7bbf97501034a2bc09440cc8451839d5eded82fecc81  models/isnet0.wasm
693e4c2b21470c93d23681951aa6b93181b99106f84e3fcb8deba99f516de3e8  models/isnet1.wasm
06b3f98e5aa2fffec1e3ac57a48bf1073828c6624e14d210750bc596c2e35d65  ort-wasm-simd-threaded.wasm
SUM
