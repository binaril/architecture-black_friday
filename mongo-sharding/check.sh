#!/bin/bash

echo "Check shard1 countDocuments:"

docker compose exec -T mg_shard1 mongosh --port 27018 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "Check shard2 countDocuments:"

docker compose exec -T mg_shard2 mongosh --port 27019 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

sleep 20