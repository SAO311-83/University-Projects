[University Projects](../../README.md) / [Advanced Programming](../) / Project 04

# Exam generator and practice history

A C++20 console application that builds multiple-choice tests from a question bank. Each completed session changes which questions receive priority on the next test.

## Try a short practice session

The [sample bank](examples/questions.csv) contains twelve original questions across math and computer science. The [Makefile](Makefile) targets `interactive`, which takes the CSV path as its argument.

```text
create_template 'Warmup' Math:easy:2 CS:medium:1
generate_test 'Round 1' 'Warmup'
attend 'Round 1'
```

During a test, enter an option from `1` to `4`, leave a line blank to skip a question, or type `previous` to revisit the preceding answer. After the session, use `report all` for a summary or `auto_generate 'Round 2'` to create a follow-up test.

## How practice changes the next test

[Question.cpp](Question.cpp) gives each question a priority of **3 × incorrect answers + blanks − 2 × correct answers**. A question missed twice and answered correctly once has priority 4. An unseen question starts at 0.

[TestManager.cpp](TestManager.cpp) filters questions by subject and difficulty, sorts by priority, and uses question text to break ties. Automatic generation ranks subjects by the fraction of correct answers and draws six questions from the lowest-ranked subject and four from the next.

| Component | Role |
| --- | --- |
| [QuestionBank](QuestionBank.cpp) | Parse a question, four options, the answer index, difficulty, and subject from each CSV row |
| [TemplateManager](TemplateManager.cpp) | Store named sets of subject, difficulty, and count requirements |
| [TestSession](TestSession.cpp) | Present questions and collect responses |
| [HistoryManager](HistoryManager.cpp) | Track correct, incorrect, and skipped answers |
| [CommandProcessor](CommandProcessor.cpp) | Dispatch commands, calculate reports, and select subjects for practice |

The separate [template](main_create_template.cpp), [generation](main_generate_test.cpp), and [attendance](main_attend.cpp) programs illustrate individual stages of the workflow.
