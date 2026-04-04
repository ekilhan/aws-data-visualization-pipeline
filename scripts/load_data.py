import boto3
import json

def load_tasks(table_name, file_path):
    dynamodb = boto3.resource('dynamodb', region_name='us-east-1')
    table = dynamodb.Table(table_name)
    
    with open(file_path) as f:
        items = json.load(f)
    
    for item in items:
        table.put_item(Item=item)
        print(f"Inserted: {item['TaskID']}")

if __name__ == "__main__":
    load_tasks('MyTasksTable', 'data/tasks.json')
