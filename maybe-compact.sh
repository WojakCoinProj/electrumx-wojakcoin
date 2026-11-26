#!/bin/bash
# Compact the ElectrumX history DB when the uint16 flush id is near overflow.
# Safe only while ElectrumX is not running (holds the LevelDB lock).
set -euo pipefail
cd /root/electrumx-wojakcoin

export COIN=WojakCoin
export DB_DIRECTORY=/root/electrumx-wojakcoin/db

COUNT=$(.venv/bin/python - <<'PY'
import ast
import plyvel
db = plyvel.DB("db/hist", create_if_missing=False)
try:
    raw = db.get(b"state\0\0")
finally:
    db.close()
if not raw:
    print(0)
else:
    print(int(ast.literal_eval(raw.decode()).get("flush_count", 0)))
PY
)

if [[ "$COUNT" -ge 60000 ]]; then
    echo "flush_count=${COUNT} >= 60000; compacting history (resets the counter)"
    .venv/bin/electrumx_compact_history
else
    echo "flush_count=${COUNT}; compaction not needed"
fi
