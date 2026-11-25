#!/bin/bash
# Arranca Kafka, MongoDB, el predictor de Spark y Flask (idempotente)
export PROJECT_HOME=${PROJECT_HOME:-$HOME/practica_creativa}
export KAFKA_HOME=${KAFKA_HOME:-$HOME/tools/kafka_2.13-4.2.0}
export SPARK_HOME=${SPARK_HOME:-$HOME/tools/spark-4.1.1-bin-hadoop3}
source "$HOME/.sdkman/bin/sdkman-init.sh"
export PATH=$HOME/tools/mongodb-linux-x86_64-ubuntu2204-7.0.17/bin:$SPARK_HOME/bin:$PATH
cd "$PROJECT_HOME"
mkdir -p logs

echo "[1/5] Kafka"
if ! pgrep -f "kafka.Kafka" > /dev/null; then
  if [ ! -f /tmp/kraft-combined-logs/meta.properties ]; then
    ID=$($KAFKA_HOME/bin/kafka-storage.sh random-uuid)
    $KAFKA_HOME/bin/kafka-storage.sh format --standalone -t "$ID" -c $KAFKA_HOME/config/server.properties
  fi
  $KAFKA_HOME/bin/kafka-server-start.sh -daemon $KAFKA_HOME/config/server.properties
  sleep 12
fi
$KAFKA_HOME/bin/kafka-topics.sh --create --if-not-exists --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 --topic flight-delay-ml-request

echo "[2/5] MongoDB"
if ! pgrep -x mongod > /dev/null; then
  mkdir -p data_mongo
  mongod --dbpath ./data_mongo --fork --logpath ./data_mongo/mongod.log
fi

echo "[3/5] Distancias en Mongo"
source venv/bin/activate
python resources/import_distances.py

echo "[4/5] Predictor Spark (tarda ~1 min en estar listo)"
if ! pgrep -f MakePrediction > /dev/null; then
  nohup spark-submit \
    --class es.upm.dit.ging.predictor.MakePrediction \
    --packages org.apache.spark:spark-sql-kafka-0-10_2.13:4.1.1,org.mongodb.spark:mongo-spark-connector_2.13:10.5.0 \
    --driver-memory 2g \
    flight_prediction/target/scala-2.13/flight_prediction_2.13-0.1.jar > logs/predictor.log 2>&1 &
fi

echo "[5/5] Flask"
if ! pgrep -f predict_flask > /dev/null; then
  cd resources/web
  nohup python predict_flask.py > "$PROJECT_HOME/logs/flask.log" 2>&1 &
  cd "$PROJECT_HOME"
fi

echo "Listo. Espera ~1 min y abre http://localhost:5000/flights/delays/predict_kafka"
echo "Logs en $PROJECT_HOME/logs/"
