#!/bin/bash

# 1. Cleanup and prepare
rm -rf dist/
mkdir dist/

# 2. Generate .ts
protoc --plugin=$(npm root)/.bin/protoc-gen-ts \
    --ts_out=src/ \
    --ts_opt=no_namespace \
    -I=src/ \
    src/*.proto

# 3. Generate index.ts
echo "// Generated. DO NOT EDIT" > src/index.ts
for file in src/*.proto; do
    name=$(basename "$file" .proto)
    echo "export * from \"./$name.js\";" >> src/index.ts
done

# 4. Compile to .js and fix paths
bun run build:tojs
bun run build:fixpaths

# 5. Final cleanup
rm src/*.ts

echo "Compiled in dist/"