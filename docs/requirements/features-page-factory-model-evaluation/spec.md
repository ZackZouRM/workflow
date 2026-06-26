# Requirement Spec: Features Page Factory Model Evaluation

## 1. Background

The Features Page Factory currently depends on an AI model to understand operator requirements, draft SEO content, produce structured page configuration, and revise existing page JSON safely. The next model choice should be based on measured behavior instead of model reputation alone.

This requirement is an isolated evaluation task. It does not change the production Features Page Factory workflow, OMS configuration, deployment variables, database data, or frontend behavior.

## 2. Goal

Evaluate whether `gpt-5.5`, `gemini-3.5-flash`, `claude-sonnet-4-6`, or `deepseek-v4-pro` is a better model for the Features Page Factory AI parse/write workflow.

The evaluation should answer:

- Which models are reachable through `https://api.openai-next.com`.
- Which model best returns deterministic, parseable, schema-compatible JSON.
- Which model best understands Chinese operator instructions and avoids unnecessary clarification.
- Which model handles long pasted materials, URLs, social links, and structured page modules with fewer omissions.
- Which model is fast and stable enough for OMS operator use.

## 3. Scope

### In Scope

- Local-only API calls to `https://api.openai-next.com`, using the user-provided key as a temporary secret.
- OpenAI-compatible chat completion probing for:
  - `gpt-5.5`
  - `gemini-3.5-flash`
  - `claude-sonnet-4-6`
  - `deepseek-v4-pro`
- Test prompts that simulate Features Page Factory AI tasks.
- Measurement of latency, HTTP/API success, parseability, and qualitative business fit.
- A concise recommendation for the best candidate and any follow-up validation needed before replacing the production model.

### Out Of Scope

- No change to OMS runtime configuration.
- No change to System Prompt records.
- No change to production or test database data.
- No deployment, branch push, or provider key commit.
- No image-generation model replacement.
- No frontend changes.

## 4. Evaluation Definition Of "Good"

A model is considered better for this workflow if it performs well in the following dimensions:

1. **Reachability**: the model name works with the target provider endpoint.
2. **Structured output reliability**: the response is valid JSON and follows the requested schema without markdown wrappers.
3. **Requirement interpretation**: the model can decide when to create a plan and when to ask a short, useful clarification.
4. **Page creation quality**: the model can draft TDK, Tool Workspace, Examples, FAQ, social modules, and Related Links from sparse or messy input.
5. **Page edit safety**: the model modifies only requested modules and preserves unrelated existing page structure.
6. **Long input tolerance**: the model handles pasted materials and multiple URLs without dropping important items.
7. **Operator experience**: Chinese instructions are understood naturally and replies are actionable.
8. **Latency and stability**: response time and failure rate are acceptable for an OMS admin workflow.

## 5. Test Cases

Initial test cases should be compact enough to avoid unnecessary token cost while still covering the risk areas.

### Case A: New Page From Sparse Material

Input: a feature theme, a few image URLs, and minimal business direction.

Expected behavior:

- Infer a new page plan.
- Fill SEO TDK.
- Create Tool Workspace with model picker, size options, and material groups.
- Create FAQ.
- Leave optional modules empty only when there is no useful evidence.

### Case B: New Page From Many Examples And Social Links

Input: topic, many example prompts, YouTube/X/Reddit links, and target page path.

Expected behavior:

- Preserve example count as structured items.
- Split social links into `youtube`, `twitter`, and `reddit` modules.
- Infer product names for Related Links when explicit links are present.
- Avoid inventing social proof links.

### Case C: Ambiguous Intent

Input: a pasted page or links without saying create or edit.

Expected behavior:

- Ask one short clarification if the target action is genuinely ambiguous.
- Prefer actionable assumptions only when they are safe.
- Do not silently create or overwrite a page.

### Case D: Edit Existing JSON

Input: an existing page JSON and a Chinese instruction to update only social modules and Tool Workspace copy.

Expected behavior:

- Preserve path, TDK, unrelated modules, and model configuration unless explicitly asked.
- Return a structured edit plan or edited JSON according to the requested format.
- Do not keep legacy `social-proof` if the target schema requires `youtube`, `twitter`, and `reddit`.

## 6. Output Format For Evaluation Runs

Each model/test result should record:

- Model name.
- Test case ID.
- HTTP/API status.
- Latency in milliseconds.
- Whether content was returned.
- Whether JSON parsing succeeded.
- Missing required fields, if any.
- Schema or module mistakes.
- Short qualitative notes.

## 7. Security And Cost Notes

- The provider API key is a temporary local secret for this evaluation only.
- Do not write the key to repository files, docs, shell history intentionally, or final reports.
- Do not commit raw model outputs if they contain copied secrets or unnecessary large payloads.
- The first pass should use one run per model per test case. Re-run only the strongest or most suspicious cases if needed.

## 8. Acceptance Criteria

- The three requested model names are probed against the provider endpoint.
- At least two meaningful Features Page Factory test cases are run for every reachable model.
- Results include latency, success/failure, parseability, and business-quality notes.
- A recommendation is produced, including whether more testing is needed before replacing the current production model.

## 9. Change Log

- 2026-06-15: Initial isolated evaluation spec created after user confirmed the evaluation targets the Features Page Factory AI parse/write model, not the image-generation model.
