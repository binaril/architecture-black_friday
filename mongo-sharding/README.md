
docker-compose down -v

docker-compose up -d


.\init.sh

docker exec -it mg_config mongosh --port 27017

rs.initiate({ _id : "config_server", configsvr: true, members: [ { _id : 0, host : "mg_config:27017" } ] });

exit(); 




docker exec -it mg_shard1 mongosh --port 27018

rs.initiate({_id : "shard1",members: [{ _id : 0, host : "mg_shard1:27018" }]});

exit();

docker exec -it mg_shard2 mongosh --port 27019

rs.initiate({_id : "shard2",members: [{ _id : 0, host : "mg_shard2:27019" }]});

exit();




docker exec -it mg_router mongosh --port 27020

sh.addShard( "shard1/mg_shard1:27018");
sh.addShard( "shard2/mg_shard2:27019");

sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )

use somedb

for(var i = 0; i < 1000; i++) db.helloDoc.insert({age:i, name:"ly"+i})

db.helloDoc.countDocuments()

exit(); 