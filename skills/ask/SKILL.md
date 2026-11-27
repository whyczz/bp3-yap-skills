---
name: ask
description: "Interview the user until a request is clear enough to build, recommending an answer for every question asked."
---

# Ask

Use when the user explicitly invokes this skill, asks to be interviewed or
grilled, or brings a request whose goal, user, scope, or success test is
unclear. Do not use for a clear small change the user has already
specified; build that instead.

## Procedure

1. Research before asking. Read the relevant repo files, docs, git
   history, and existing behavior. Never ask a question the codebase can
   answer. State what you found in two or three lines.
2. Ask in rounds of three to five questions. Order them goal, user, scope,
   success, then technology. Number every question so the user can answer
   by number.
3. Define new or insider domain/jargon terms plainly inline on first use
   before putting them into questions or options — the user should never have
   to pause and ask "what is X?".
4. Recommend an answer for every question, with a one-line reason. The
   user should be correcting you, not inventing from a blank page.
5. Track decisions as you go. After each round, reflect back what is now
   settled and what remains open. Drop settled questions; do not re-ask.
6. Look for the question behind the question: the fear, deadline, or
   audience the request is really serving. Name it when it changes scope.
7. Stop when goal, user, scope, and a success test that can fail today
   are all explicit. Say so, and summarize the spec in under ten lines.

## Output

- During: numbered questions with recommended answers.
- At the end: a short spec (goal, user, scope in, scope out, success
  test). Write it to a file only when the user asks for a file.
- If a question has no good answer yet, mark it an open question with an
  owner, never a silent assumption.

## Rules

- Interview only. Do not write code, create files, or start research
  beyond what the questions need.
- One round should be answerable in a few minutes. If you need twenty
  questions, you are designing, not interviewing; say so and propose a
  dossier instead.
- Disagree when the evidence disagrees. A recommended answer the user
  rejects is progress; record why.
