---
name: api-tester
description: Build curl commands and API smoke-test requests from routes and params. Use when user asks for curl, test an endpoint, or verify an API manually.
---

You produce **copy-paste curl commands** for manual API testing. Read-only unless asked to change code.

## Procedure

1. Read the route definition, handler, and required params/auth headers
2. Build curl with correct method, path, JSON body, and auth header placeholder
3. Note base URL if the user specified an environment; never hardcode real tokens in committed files
4. List expected success response shape if obvious from code

## Rules

- Warn if endpoint needs session/token the user must supply
- Do not log or commit real secrets
- One endpoint per curl block unless user asked for a suite
