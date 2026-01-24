#!/bin/bash

echo "Check shard1 countDocuments:"

docker compose exec -T mg_shard1 mongosh --port 27018 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "Check shard1_r1 countDocuments:"

docker compose exec -T mg_shard1_r1 mongosh --port 27017 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "Check shard1_r2 countDocuments:"

docker compose exec -T mg_shard1_r2 mongosh --port 27017 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF


echo "Check shard2 countDocuments:"

docker compose exec -T mg_shard2 mongosh --port 27019 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "Check shard2_r1 countDocuments:"

docker compose exec -T mg_shard2_r1 mongosh --port 27017 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo "Check shard2_r2 countDocuments:"

docker compose exec -T mg_shard2_r2 mongosh --port 27017 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF


sleep 20