#!/bin/bash
# verify.sh — compile list_logs.se with Serpent bc4ce59 and compare to on-chain runtime
# Compiler: ethereum/serpent commit bc4ce59 (https://github.com/ethereum/serpent)
# Note: list_logs has a def init() constructor; runtime is at byte offset 18 in compiled output

set -e

ADDRESS="0xa619c3df689ecb7ef3b99526a1a7599d2e443f65"
IMAGE="serpent-bc4ce59"
ONCHAIN="onchain-runtime.hex"

echo "Compiling list_logs.se with Serpent bc4ce59..."
COMPILED=$(docker run --rm \
  -v "$(pwd)/list_logs.se:/tmp/list_logs.se" \
  "$IMAGE" \
  bash -c "PYTHONPATH=/serpent/build/lib.linux-aarch64-2.7 python2 -c \"
import serpent
result = serpent.compile(open('/tmp/list_logs.se').read())
# Contract has def init() — runtime is at byte offset 18 (after 18-byte init header)
# Runtime size = 302 bytes (total compiled = 324 bytes = 18 header + 302 runtime + 4 return tail)
runtime = result[18:18+302]
print runtime.encode('hex'),
\"" 2>/dev/null)

echo "Compiled: $((${#COMPILED}/2)) bytes"

ONCHAIN_HEX=$(cat "$ONCHAIN")

if [ "$COMPILED" = "$ONCHAIN_HEX" ]; then
    echo "✅ EXACT MATCH — bytecode is identical ($((${#ONCHAIN_HEX}/2)) bytes)"
else
    echo "❌ MISMATCH"
    python3 -c "
a='$ONCHAIN_HEX'; b='$COMPILED'
print(f'On-chain: {len(a)//2} bytes, Compiled: {len(b)//2} bytes')
for i in range(min(len(a),len(b))//2):
    if a[i*2:i*2+2] != b[i*2:i*2+2]:
        print(f'First diff at byte {i} (0x{i:04x}): onchain=0x{a[i*2:i*2+2]} compiled=0x{b[i*2:i*2+2]}')
        break
"
fi
