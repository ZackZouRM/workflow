# Features Page Factory Model Evaluation Tasks

## Status

Spec created. No production workflow, database, deployment, or remote branch has been changed.

## Task List

- [x] Confirm evaluation target: Features Page Factory AI parse/write model, not image-generation execution.
- [x] Create isolated requirement spec outside the main Features Page Factory implementation task.
- [x] Probe `https://api.openai-next.com` with `gpt-5.5`, `gemini-3.5-flash`, and `claude-sonnet-4-6`.
- [x] Build compact local prompts for creation, social-link extraction, ambiguity handling, and edit safety.
- [x] Run one pass per reachable model and record latency, response status, parseability, and qualitative notes.
- [x] Compare the models against the evaluation dimensions.
- [x] Produce a recommendation and note follow-up validation before any production replacement.

## Execution Rules

- Keep API key local and temporary.
- Do not commit provider secrets.
- Do not mutate OMS System Prompt, databases, menus, or deployment configuration.
- Do not push any branch unless the user explicitly asks.
- If a model name is rejected by the provider, record it as reachability failure instead of guessing a replacement name.

## Verification Notes

- 2026-06-15 API probe: all three model names were reachable through `https://api.openai-next.com/v1/chat/completions`.
- Probe results:
  - `gpt-5.5`: HTTP 200, valid compact JSON, about 3.5s on tiny probe.
  - `gemini-3.5-flash`: HTTP 200, about 2.1s on tiny probe, but first tiny response was truncated JSON.
  - `claude-sonnet-4-6`: HTTP 200, valid compact JSON, about 1.8s on tiny probe.

## Evaluation Results

Business samples:

1. `A_create_sparse`: create a new AI Sticker Generator page from sparse material.
2. `B_create_social_examples`: create a South Park Character Generator page with many examples and social links.
3. `D_edit_social_safety`: edit existing JSON by replacing legacy `social-proof` with `youtube`, `twitter`, and `reddit`, preserving unrelated modules.

| Model | Parseable runs | Latency range | Quality notes | Current fit |
| --- | ---: | ---: | --- | --- |
| `gpt-5.5` | 3/3 | 15.0s-36.4s | Best structured-output reliability. Preserved edit scope, split social links correctly, did not invent social links, and filled SEO/modules more completely. Main downside is latency. | Best primary candidate if slower responses are acceptable. |
| `gemini-3.5-flash` | 3/3 | 9.6s-12.3s | Fastest usable candidate. Edit safety passed. However it omitted or under-filled some creation details: sparse create did not produce enough example items, and social/examples create omitted `tool-workspace`, which is critical for page factory pages. | Good speed candidate, but needs stronger prompt/schema validation before replacement. |
| `claude-sonnet-4-6` | 1/3 in long business run | 10.5s-42.2s | Two long create cases returned HTTP 200 with empty assistant content. Edit case was parseable only after fenced JSON extraction. A shorter follow-up probe returned content but drifted schema by putting `tdk` inside modules and turning keywords into a string. | Not recommended for direct replacement under current endpoint/parameters. |

## Recommendation

Use `gpt-5.5` as the leading candidate for Features Page Factory AI parse/write replacement because this workflow values deterministic, complete, parseable output more than raw speed.

Keep `gemini-3.5-flash` as a secondary candidate for a faster mode only if the backend prompt and validator are tightened enough to reject missing required modules such as `tool-workspace`.

Do not switch production to `claude-sonnet-4-6` without further provider-specific tuning, because the current OpenAI-compatible route produced empty content or schema drift on creation tasks.

## Follow-Up Validation Before Any Replacement

- Re-run the top candidate on 5-10 real pasted operator requests from OMS history or staging examples.
- Measure full end-to-end parse time inside OMS, not only provider latency.
- Confirm the production backend can set timeout high enough for `gpt-5.5` slow runs.
- Keep deterministic backend validation as the release gate: no model should be trusted to execute writes without schema checks.

## 2026-06-15 DeepSeek V4 Pro Comparison

The first recommendation was based on `gpt-5.5`, `gemini-3.5-flash`, and `claude-sonnet-4-6`. The user then asked for a direct comparison against the existing `deepseek-v4-pro` candidate.

### Probe

- `gpt-5.5` through `https://api.openai-next.com/v1/chat/completions` accepted `thinking: { "type": "disabled" }` on a tiny JSON probe.
- The older DeepSeek key returned authentication failure. The later DeepSeek key worked.
- `deepseek-v4-pro` through `https://api.deepseek.com/chat/completions` accepted the same OMS-style request shape: `temperature=0`, `response_format={"type":"json_object"}`, and `thinking={"type":"disabled"}`.

### Same-Parameter Business Run

Both models were tested with the same OMS-style payload:

- `temperature=0`
- `max_tokens=6000`
- `response_format={"type":"json_object"}`
- `thinking={"type":"disabled"}`
- same system prompt and same four test cases

Business samples:

1. `A_create_sparse`: create AI Sticker Generator from sparse material.
2. `B_create_social_examples`: create South Park Character Generator with examples and YouTube/X/Reddit links.
3. `C_ambiguous_intent`: pasted URL/material without clear create/edit instruction.
4. `D_edit_social_safety`: split legacy `social-proof` into `youtube`, `twitter`, and `reddit` while preserving unrelated JSON.

| Model | Parseable runs | Score summary | Latency range | Notes |
| --- | ---: | --- | ---: | --- |
| `gpt-5.5` with OMS-style `thinking=disabled` | 3/4 | A parse failed; B 5/10; C 1/4; D 10/10 | 2.6s-31.2s | This parameter combination produced serious instability: one response was plain greeting text, and later cases appeared to answer previous prompts. Edit safety was excellent when the correct task was followed. |
| `deepseek-v4-pro` with OMS-style `thinking=disabled` | 4/4 | A 7/11; B 9/10; C 4/4; D 10/10 | 2.3s-18.5s | More stable under the current backend request shape. It handled ambiguity correctly and edit safety well. Weakness: it used `decision=create` instead of the expected `decision=execute`, and the sparse-create case under-filled `sizeOptions`, `materialGroups`, and examples. |

### GPT-5.5 Control Runs

Because `gpt-5.5` had surprising failures under the exact OMS-style payload, targeted controls were run:

| GPT-5.5 config | Case A | Case C | Notes |
| --- | --- | --- | --- |
| `response_format=json_object`, no `thinking` field | parse OK, execute create, 31.4s | parse OK, clarify, 7.3s | Most reliable GPT-5.5 control shape, but slower on creation. |
| no `response_format`, no `thinking` field | parse OK, but clarified instead of creating, 9.3s | parse OK, clarify, 5.9s | Safer on ambiguity, but too conservative on creation. |
| no `response_format`, `thinking=disabled` | parse OK, execute create, 19.9s | parse OK, clarify, 4.3s | Usable, but not the current backend shape. |

### Revised Recommendation

Do not blindly replace `deepseek-v4-pro` with `gpt-5.5` using the current OMS request payload.

Current best reading:

- If we want the smallest code change and keep the existing OMS request shape, `deepseek-v4-pro` is safer today.
- If we want to test `gpt-5.5` seriously, update the AI request adapter so `gpt-5.5` does not receive the same `thinking` field combination as DeepSeek. The best control shape was `response_format=json_object` without a `thinking` field.
- `gpt-5.5` still looks strong for edit safety and complete structured writing when configured correctly, but it is not automatically better under the existing backend adapter.

The engineering decision should therefore be adapter-aware, not brand-aware:

1. Keep DeepSeek as the current stable baseline.
2. Add provider/model-specific request shaping if `gpt-5.5` is introduced.
3. Re-run 5-10 real OMS requests before production replacement.
