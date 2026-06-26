# Features Page Factory Model Evaluation Architecture

## Scope Boundary

This is a local evaluation requirement. It should not change repositories, databases, deployment variables, System Prompt rows, menus, permissions, or production behavior.

## External Dependency

Provider endpoint: `https://api.openai-next.com` for candidate model probing, plus DeepSeek comparison where explicitly confirmed.

Provider keys are temporary local secrets and must not be committed.

