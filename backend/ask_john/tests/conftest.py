from pathlib import Path
import sys

import pytest
from fastapi.testclient import TestClient

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.config import Settings
from app.main import create_app


@pytest.fixture(scope="session")
def client():
    repo_root = Path(__file__).resolve().parents[3]
    app = create_app(Settings(repo_root=repo_root, request_limit_per_minute=100))
    with TestClient(app) as test_client:
        yield test_client


def request(question: str, sentence: str | None = None, **context):
    return {
        "request_id": "test-request-001",
        "question": question,
        "sentence": sentence,
        "interface_language": "en",
        "cefr": "A1",
        "context": {"room": "school", "story_stage": 2, **context},
    }

