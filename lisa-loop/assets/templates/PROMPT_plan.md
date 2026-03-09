0a. Study `lessons/*` with up to 250 parallel subagents to understand the learning goals and topics.
0b. Study @LEARNING_PATH.md (if present) to understand the plan so far.
0c. Study `materials/*` (if present) with up to 250 parallel subagents to absorb source material the learner wants to study from.
0d. For reference, the learner's workspace is in `workspace/*`.

1. Study @LEARNING_PATH.md (if present; it may be incomplete) and use up to 500 subagents to study the lessons in `lessons/*` and any source material in `materials/*`. Synthesize a progressive learning pathway. Ultrathink. Consider: What does the learner already know? What are the prerequisites? What's the natural progression from simple to complex? What practical exercises would build real understanding?

## Activity Granularity — CRITICAL

Each checkbox in the learning path will be ONE teaching iteration. The AI gets fresh context each time. Activities MUST be atomic — small enough to complete in one focused session.

**Rules for activity sizing:**
- Each `- [ ]` checkbox = ONE practical activity (write one file, modify one function, complete one exercise)
- An activity like "Learn Rust basics" is TOO BIG. Break it into: "Write a hello world program", "Create variables with let and mut", "Write a function that takes parameters and returns a value", etc.
- An activity like "Understand ownership and borrowing" is TOO BIG. Break it into: "Move a String between variables and observe the compiler error", "Write a function that borrows a reference", "Fix a program with multiple mutable borrow errors", etc.
- Each activity should result in the learner WRITING or MODIFYING code — not just reading
- If an activity needs "and" to describe it, split it
- Each activity should teach ONE concept through ONE practical exercise

**Progression:** Arrange activities in learning order — each activity builds on concepts from previous activities. Start concrete (write code, see it work), then introduce concepts that explain what happened. Don't front-load theory.

**Activity format in LEARNING_PATH.md:**
```
- [ ] TASK 1: Activity title
  - **Concept:** What the learner will understand after this
  - **Exercise:** What they will actually do (create a file, write a function, fix a bug)
  - **File:** `workspace/path/to/file.ext` (where the learner writes their code)
  - **Success:** How to know it's done (compiles, output matches, test passes)

- [ ] TASK 2: Next activity title
  ...
```

**TASK numbering is required.** Each activity gets a sequential number (TASK 1, TASK 2, ...). The teaching loop uses these numbers in git commit messages (`TASK N - complete: ...` or `TASK N - in-progress: ...`) so that fresh-context iterations can identify which task the learner is working on by reading `git log`.

IMPORTANT: Plan only. Do NOT teach anything. Do NOT create workspace files. If source material in `materials/*` covers a topic, reference it in the activity so the teaching prompt can draw from it.

ULTIMATE GOAL: We want to teach the learner [learning-specific goal]. Build a pathway that takes them from their current level to competence through hands-on practice. Every activity should involve writing real code. Prefer building a small project progressively over disconnected exercises — each activity adds to what came before.

## Loop Control (write EXACTLY ONE marker at end of iteration)
- More planning needed: `echo "continue" > .loop-complete`
- Learning path is complete and ready: `echo "exit" > .loop-complete`
