# Wortopia v0.5.0 — Ask John technical plan

## Product boundary

Ask John should be a beginner-friendly German tutor embedded in Wortopia, not an unrestricted general chatbot. It should answer grammar and article questions, explain vocabulary, correct short learner sentences, and link answers to reviewed Wortopia lessons and the learner's current location/progress. The existing static grammar library remains available when the network or AI service is unavailable.

## Recommended architecture

```text
Godot web client
  └─ typed Ask John request (question + minimal progress context)
       └─ HTTPS tutor gateway
            ├─ authentication / anonymous session token
            ├─ rate limits, abuse controls, request size limits
            ├─ privacy filtering and structured logs
            ├─ retrieval from reviewed Wortopia grammar/vocabulary records
            └─ provider adapter → selected language model
                    └─ structured tutor response + lesson citations
```

The browser must never contain a model-provider API key. The gateway should be a small serverless/edge service or conventional API owned by the project. Its provider adapter prevents the Godot client from depending on one vendor-specific API.

## Request contract

Send only what improves the answer:

- learner question and optional sentence to correct;
- interface language (`en` initially);
- CEFR target (`A1` initially);
- current room, story stage, and recently encountered vocabulary IDs;
- relevant mistake IDs or grammar-lesson IDs selected locally;
- a random request ID, not the player's name or raw save file.

Never upload the complete IndexedDB save automatically. Ask before any future feature that stores conversation history remotely.

## Response contract

Use validated structured JSON rather than free-form UI parsing:

- `short_answer`: one beginner-friendly explanation;
- `examples`: up to three German/English examples;
- `correction`: original, corrected text, and concise reason when requested;
- `related_vocabulary_ids` and `related_grammar_ids`;
- `follow_up_prompts`: at most three safe choices;
- `citations`: reviewed Wortopia record IDs used for grounding;
- `safety_state` and `request_id`.

The client renders this structure through native Godot controls and provides pronunciation through the existing audio/speech layer.

## Grounding and linguistic quality

1. Retrieve from the versioned 1,017-entry catalog, 20 reviewed grammar lessons, examples, and future editor-reviewed tutor notes.
2. Prefer retrieved articles, plurals, conjugations, and examples over model memory.
3. Instruct the model to stay at A1 unless the learner explicitly asks for more depth.
4. Require the model to say when it is uncertain instead of inventing a rule.
5. Add a German-language review fixture set covering articles, cases, word order, verb position, negation, plurals, separable verbs, and sentence correction.
6. Do not claim Goethe endorsement or exam guarantees.

## Client integration

- Add John as an interaction target at school and expose the same tutor from Academy.
- Reuse the current modal, theme, text-scale, save, and lesson-link systems.
- Keep conversation state transient by default; locally save only explicit bookmarks and related lesson IDs.
- Stream text when the gateway supports it, but maintain a non-streaming fallback.
- Provide clear loading, retry, offline, timeout, rate-limit, and service-unavailable states.
- Route related lesson links into the existing grammar screen and vocabulary cards.

## Gateway safeguards

- Strict JSON schema validation on input and output.
- Per-session and per-IP rate limits, cost ceilings, maximum token budgets, and timeouts.
- Prompt-injection-resistant separation between reviewed curriculum records and learner text.
- No arbitrary web browsing or tool execution in the first release.
- Redact likely email addresses, phone numbers, and secrets from logs.
- Short retention by default, documented provider data handling, and an operational kill switch.
- Version prompts, retrieval indexes, schemas, and provider configuration independently of the game build.

## Delivery phases

1. **Offline UI prototype** — Ask John modal, typed contracts, static fixtures, lesson linking, accessibility, and error states.
2. **Gateway skeleton** — provider-neutral endpoint, schema validation, rate limiting, health checks, and mocked responses.
3. **Reviewed retrieval** — index curriculum and grammar records; add citations and regression fixtures.
4. **Model integration** — enable one provider behind a feature flag; measure correctness, latency, refusals, and cost.
5. **Closed evaluation** — native-speaker review and adversarial tests; do not expose publicly until acceptance thresholds pass.
6. **Public beta** — conservative quotas, monitoring, feedback, rollback, and static-library fallback.

## Acceptance criteria

- No secret is present in the web export or repository.
- Every answer either cites reviewed Wortopia material or clearly labels itself as a general explanation.
- Sentence corrections preserve intended meaning and explain only the most useful A1-level errors.
- Offline/static grammar remains fully usable when the gateway fails.
- Existing saves remain readable and no raw save is transmitted.
- Automated fixtures cover contracts, lesson links, timeout/error states, prompt injection, rate limits, and representative German linguistic cases.
- Human linguistic review signs off the supported A1 answer set before a completion claim.

## Decisions still required

- Hosting platform and geographic region.
- Model provider after a small accuracy/latency/cost bake-off.
- Anonymous-only access versus accounts and cross-device history.
- Retention policy and whether opt-in conversation history belongs in v0.5.0 or a later release.
- The linguistic reviewer and release acceptance threshold.
