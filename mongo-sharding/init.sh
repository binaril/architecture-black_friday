#!/bin/bash

docker compose exec -T mg_config mongosh --port 27017 <<EOF
rs.initiate({ _id : "config_server", configsvr: true, members: [ { _id : 0, host : "mg_config:27017" } ] });
EOF

docker compose exec -T mg_shard1 mongosh --port 27018 --quiet <<EOF
rs.initiate({_id : "shard1",members: [{ _id : 0, host : "mg_shard1:27018" }]});
EOF

docker compose exec -T mg_shard2 mongosh --port 27019 --quiet <<EOF
rs.initiate({_id : "shard2",members: [{ _id : 0, host : "mg_shard2:27019" }]});
EOF


docker compose exec -T mg_router mongosh --port 27020 --quiet <<EOF
sh.addShard( "shard1/mg_shard1:27018");
sh.addShard( "shard2/mg_shard2:27019");
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insert({age:i, name:"ly"+i})
db.helloDoc.countDocuments()
EOF

echo "Databases initiated"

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