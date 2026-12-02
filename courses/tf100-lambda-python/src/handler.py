import json


def handler(event, context):
    name = event.get("name", "learner") if isinstance(event, dict) else "learner"
    return {
        "statusCode": 200,
        "body": json.dumps({"message": f"Hello, {name}!"}),
    }
