#!/bin/bash
pkill -f predict_flask
pkill -f MakePrediction
pkill -x mongod
pkill -f "kafka.Kafka"
echo "Todo parado"
