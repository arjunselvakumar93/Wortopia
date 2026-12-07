"""Zero-cost regression evaluation; opt-in providers use the same cases manually."""
from __future__ import annotations

import json
from pathlib import Path

from app.config import Settings
from app.knowledge import KnowledgeBase
from app.models import TutorRequest
from app.provider import configured_provider
from app.tutor import TutorService


def run() -> int:
    root = Path(__file__).resolve().parents[2]
    settings = Settings.from_env()
    service = TutorService(KnowledgeBase.build(root), configured_provider(settings))
    cases = json.loads((Path(__file__).parent / "tests" / "evaluation_cases.json").read_text(encoding="utf-8"))
    passed = 0
    for index, case in enumerate(cases):
        response = service.ask(TutorRequest(request_id=f"evaluation-{index:03d}", question=case["question"], sentence=case.get("sentence")))
        kinds = {citation.kind for citation in response.citations}
        ok = response.safety_state == case["safety_state"] and (not case.get("citation_kind") or case["citation_kind"] in kinds)
        passed += int(ok)
        print(("PASS" if ok else "FAIL"), case["question"], [c.id for c in response.citations])
    print(f"EVALUATION {passed}/{len(cases)} provider={settings.provider}")
    return 0 if passed == len(cases) else 1


if __name__ == "__main__":
    raise SystemExit(run())

