import pytest
from conftest import request


@pytest.mark.parametrize("question,expected_kind", [
    ("How do der, die and das work?", "grammar"),
    ("Explain German plurals", "grammar"),
    ("What does Bahnhof mean?", "vocabulary"),
    ("Explain verb position in a statement", "grammar"),
    ("How does nicht express negation?", "grammar"),
    ("What are separable verbs?", "grammar"),
])
def test_representative_a1_queries_are_grounded(client, question, expected_kind):
    body = client.post("/v1/tutor/ask", json=request(question)).json()
    assert body["safety_state"] == "grounded"
    assert body["short_answer"]
    assert expected_kind in {citation["kind"] for citation in body["citations"]}


@pytest.mark.parametrize("sentence,fragment", [
    ("Ich ist Leo", "ich bin Leo."),
    ("Du bin Anna", "du bist Anna."),
    ("Ich habe ein Wohnung", "ich habe eine Wohnung."),
])
def test_supported_corrections(client, sentence, fragment):
    body = client.post("/v1/tutor/ask", json=request("Correct my A1 sentence", sentence)).json()
    assert body["correction"]["corrected"] == fragment

