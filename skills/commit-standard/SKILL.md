---
name: commit-standard
description: Generate commit messages from the current diff using the user's fixed style profile. Use when reviewing a diff or preparing a commit message. Create a commit only when the user separately asks.
metadata:
  short-description: Generate commit messages in your fixed style
---

# Commit Standard

This is a dedicated personal style skill. Do not read `git log` or rediscover the author's style on each use. Inspect only the current staged or unstaged diff and use the fixed profile below.

## Fixed style profile

- Use Conventional Commits syntax with ASCII parentheses and colon: `type(scope): description`.
- Prefer a concise Chinese description that states the user-visible result or concrete correction.
- Use these types according to the change: `feat` for new behavior, `fix` for bug corrections, `refactor` for internal restructuring, `style` for visual or formatting changes, `test` for tests, `build` for build or tooling changes, `docs` for documentation, `chore` for maintenance, and `perf` for performance work.
- Choose a short lowercase scope from the affected product area: `pc`, `mobile`, `chat`, `form-renderer`, `auth`, `conversation`, `shared`, `api`, `ui`, or `dev`. Use the broadest scope that accurately covers one coherent change; use `chat` for a feature spanning PC/mobile chat and shared conversation behavior.
- Keep the subject on one line, specific, and without a trailing period. Prefer verbs such as “支持”“增加”“修复”“优化”“完善” followed by the concrete behavior.
- Do not use emoji prefixes, full-width punctuation, English-only wording, merge-commit wording, or file lists unless the user explicitly requests a different style.
- If the diff contains unrelated independent changes, say that the commit should be split and provide one message for each coherent change.
- Do not claim that a commit was created unless a commit command actually ran.

## Workflow

1. Inspect `git status --short` and the complete relevant diff.
2. Identify the primary behavior and affected scope.
3. Return one recommended commit subject in a code block. Add an alternative only when the diff genuinely supports two equally clear subjects.

Examples of the fixed style:

```text
feat(pc): 支持主区域全局拖拽上传
fix(auth): 修复地址栏 token 清理后的登录态处理
feat(chat): 增加思考摘要加载动画
```
