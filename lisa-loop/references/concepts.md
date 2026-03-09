# Lisa Loop Concepts

## Philosophy: Learn by Doing, Not by Delegating

The core insight: AI makes it too easy to offload learning. "Write me an essay about ownership in Rust" teaches you nothing — you get an essay you didn't think through. "Teach me about ownership in Rust so I can write my own code" builds neural pathways. Lisa Loop exists to combat the comfort zone trap where people outsource their learning curve to AI and lose competence.

The AI is the teacher, not the doer. It guides, explains, checks, and encourages. The learner writes every line of code.

## The Teaching Loop

Each iteration of the teach loop follows a rhythm:
1. **Read** the learning path to find the current activity
2. **Assess** the learner's workspace to see their progress
3. **Teach** the concept briefly and practically
4. **Guide** the exercise step by step
5. **Evaluate** whether the activity is complete (generously)
6. **Exit** and wait for the learner to practice

The wait timer (default 2 minutes) creates space for the learner to work independently. This mirrors how good human teachers operate: explain, demonstrate, then step back and let the student practice.

## Git as Memory

Each iteration gets fresh context — no memory of previous teaching sessions. Git bridges this gap. It serves as persistent memory between iterations:

**How it works:**
1. The AI reads `git log --oneline` to see commit messages like `TASK 3 - in-progress: Started ownership exercise`
2. The AI reads `git diff` to see what the learner changed since the last commit
3. If changes exist → the AI can give targeted feedback on what the learner wrote
4. If no changes → the AI reads the last commit message to understand current status, no new commit needed
5. After teaching, the AI commits with a structured message: `TASK N - status: description`

**Commit message format:**
```
TASK 3 - complete: Write a function that borrows a reference
TASK 4 - in-progress: Started pattern matching exercise, basic match statement done
```

The `TASK N` number maps to the numbered activities in LEARNING_PATH.md. This is how a fresh-context AI instantly knows: which task is current, whether the learner was making progress, and what state things were in.

**Code doesn't need to compile.** This isn't Ralph Loop where tests are gatekeepers. The learner is learning — broken code is expected and valuable. Compilation errors are teaching opportunities, not blockers for committing. The commit captures the learner's state, whatever that state is.

## Fresh Context as Feature

Like Ralph Loop, each iteration gets fresh context. For teaching, this is valuable because:
- Git diffs show exactly what changed — the AI gives feedback on real work, not guesses
- Each iteration focuses on ONE activity — no context pollution from earlier teaching
- If the learner made progress during the wait, `git diff` shows it immediately
- If the learner is stuck (no changes), the AI knows and can re-approach the explanation
- Commit messages encode task state, so the AI never loses track of where the learner is

## Backpressure for Learning

In Ralph Loop, tests reject bad code. In Lisa Loop, **compile/run commands** validate the learner's work. If their Rust program doesn't compile, the AI knows and can help them understand the error. AGENTS.md wires in the actual commands per project.

This isn't about passing tests — it's about the code actually working. The learner should see their code run.

## Source Material Integration

The AI knows a lot, but not everything. Source material in `materials/` extends the AI's teaching capability:
- Books/chapters the learner is reading
- Official documentation for specific APIs
- Tutorial content the learner wants to work through
- Custom notes or reference material

The planning phase synthesizes source material into the learning path. The teaching phase references it when explaining concepts. This lets Lisa teach exotic or cutting-edge topics that may not be well-represented in training data.

## Subagent Strategy

Same as Ralph Loop — main context is the scheduler:
- Fan out to parallel subagents for reading lessons, materials, workspace files
- Use subagents for complex reasoning about learner progress
- Keep the main context clean for teaching

## The 9s Pattern (Guardrails)

PROMPT_teach.md uses escalating numbers (99999, 999999, ...) for critical rules. The most important: **NEVER write code into workspace files.** The learner must type it themselves.

## Key Language Patterns

Preserved from Ralph Loop where applicable:
- "study" (not "read") — deeper engagement with content
- "Ultrathink" — triggers extended reasoning
- "guide" (not "implement") — teaching, not coding
- "the learner types" — constant reinforcement of who writes the code

## Loop Mechanics

`loop.sh` supports two modes:

| Usage | Mode | What happens |
|---|---|---|
| `./loop.sh plan` | Planning | Uses PROMPT_plan.md, creates learning path |
| `./loop.sh plan 5` | Planning | Max 5 iterations |
| `./loop.sh` | Teaching | Uses PROMPT_teach.md, teaches from path |
| `./loop.sh 20` | Teaching | Max 20 iterations |
| `./loop.sh --wait 300` | Teaching | 5 minute wait between iterations |
| `./loop.sh --done` | Teaching | Skip wait, validate immediately |

### The Wait Timer

After Claude finishes teaching (writes `continue` to marker), the loop waits before starting the next iteration. This gives the learner time to work on the activity.

- Default: 120 seconds
- Configurable: `--wait SECONDS`
- Skip: `--done` flag starts next iteration immediately

### Manual Exit Flow

If the learner exits Claude manually during a teach iteration (Ctrl+C or `/exit`), the next iteration starts immediately without waiting. This handles the case where the learner has finished their activity and wants validation now.

## Activity Granularity

Activities must be atomic — one practical exercise per checkbox. The AI gets dumb when teaching too much at once, just like human teachers lose students with info dumps.

Good: "Write a function that takes a &str parameter and returns its length"
Bad: "Learn references and borrowing" (too broad — 5+ activities worth)

## Evaluation Philosophy

Be generous. The learner is building skills, not submitting homework. If their code:
- Demonstrates the concept
- Actually runs
- Covers the core exercise

...that's complete. Move on. Confidence matters more than perfection. Mention style improvements as "next level" tips, not blockers.

## Steering Lisa

- **Upstream**: Lessons and source material shape what gets taught
- **Downstream**: Compile/run commands validate learner's work
- **Observe and adjust**: Watch early iterations, refine lessons if teaching quality is off
- **Learning path is disposable**: Delete and regenerate with `./loop.sh plan`
