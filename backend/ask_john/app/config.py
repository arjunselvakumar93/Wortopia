from __future__ import annotations

from dataclasses import dataclass
import os
from pathlib import Path


@dataclass(frozen=True)
class Settings:
    repo_root: Path
    provider: str = "grounded"
    model: str = "gpt-4.1-mini"
    allowed_origins: tuple[str, ...] = ("http://127.0.0.1:8765", "http://localhost:8765")
    max_question_chars: int = 600
    request_limit_per_minute: int = 20
    kill_switch: bool = False

    @classmethod
    def from_env(cls) -> "Settings":
        root = Path(__file__).resolve().parents[3]
        origins = tuple(x.strip() for x in os.getenv("ASK_JOHN_ALLOWED_ORIGINS", "").split(",") if x.strip())
        return cls(
            repo_root=root,
            provider=os.getenv("ASK_JOHN_PROVIDER", "grounded").lower(),
            model=os.getenv("ASK_JOHN_MODEL", "gpt-4.1-mini"),
            allowed_origins=origins or cls.allowed_origins,
            kill_switch=os.getenv("ASK_JOHN_DISABLED", "0") == "1",
        )

