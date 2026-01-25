#!/bin/bash

docker compose exec -T mg_config mongosh --port 27017 <<EOF
rs.initiate({ _id : "config_server", configsvr: true, members: [ { _id : 0, host : "mg_config:27017" } ] });
EOF

docker compose exec -T mg_shard1 mongosh --port 27018 --quiet <<EOF
rs.initiate({_id : "shard1",members: [{ _id : 0, host : "mg_shard1:27018" },{ _id : 1, host : "mg_shard1_r1:27017" },{ _id : 2, host : "mg_shard1_r2:27017" }]});
EOF

docker compose exec -T mg_shard2 mongosh --port 27019 --quiet <<EOF
rs.initiate({_id : "shard2",members: [{ _id : 10, host : "mg_shard2:27019" },{ _id : 11, host : "mg_shard2_r1:27017" },{ _id : 12, host : "mg_shard2_r2:27017" }]});
EOF

docker compose exec -T mg_router mongosh --port 27020 --quiet <<EOF
sh.addShard( "shard1/mg_shard1:27018");
sh.addShard( "shard2/mg_shard2:27019");
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )
EOF

sleep 3

docker compose exec -T mg_router mongosh --port 27020 --quiet <<EOF
use somedb
for(var i = 0; i < 1000; i++) db.helloDoc.insert({age:i, name:"ly"+i})
db.helloDoc.countDocuments()
EOF

echo "Databases initiated"

sleep 10