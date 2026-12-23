# First session: run a small Odin program

Read [the study plan](../README.md) first. This is a tutoring session for someone new to both Odin and UI engines. Only the notes exist so far. The learner asked to start implementation in a fresh session.

## Teach one change at a time

Start with lesson 1 only. Explain what the learner will see, show the smallest working example, then let them change it. Explain unfamiliar syntax where it appears. Give the exact command to run from the repo root and show the expected output. Pause for questions before moving to another lesson.

1. Check `odin version` and `task --version`. Both commands were available when these notes were written. No program has been compiled yet.
2. Start with a single Odin file. Introduce `package main`, `main :: proc()` and printing a number. Run it directly with `odin run .` so the learner sees what the compiler does.
3. Add a local counter and a procedure that takes a number and returns that number plus one. Print the counter before and after assigning the result back. Avoid pointers, allocators and extra packages for now.
4. With the first code, add the required `Taskfile.yml`. The default task should list tasks with `task --list`. Give `run`, `test` and `clear` descriptions and real commands appropriate to the example. Keep the direct Odin command visible.

Stop when the learner can run the program, change the starting value and predict both lines of output. A useful question: what happens if we print the original variable again without assigning the procedure's result to it?

Leave simulated input, a real window and graphics for later sessions. Before finishing, note what ran, what the learner tried and the next small exercise. Don't assume that a successful build means the lesson is understood.

## Suggested skills

- `clear-explanations` and `mado-mental-model` for short explanations and prediction exercises.
- `source-driven-development` to check Odin syntax and library calls against the installed version and official docs.
- `mado-lazy-tester` to keep verification focused on the current exercise.
