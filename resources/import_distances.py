import json
from pymongo import MongoClient

col = MongoClient("localhost", 27017)["agile_data_science"]["origin_dest_distances"]
col.drop()
with open("data/origin_dest_distances.jsonl") as f:
    docs = [json.loads(line) for line in f if line.strip()]
col.insert_many(docs)
col.create_index([("Origin", 1), ("Dest", 1)])
print("Insertados:", col.count_documents({}))
