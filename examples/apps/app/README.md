# Notes: a small program with its tests

Start a project of your own from it with `lume new app my-program`.

| file | what it is |
|---|---|
| `main.src` | the program: `add TEXT` writes a note, with nothing it lists them |
| `notes.src` | what it does, and its tests |

```
lume test notes.src
lume run main.src add "buy bread"
lume run main.src
lume build main.src -o notes
```

The tests show the two kinds. `note_ok` is pure: what it answers is all it does, so the test compares the answer. `note_add` changes a file: the test reads the file
back, since a function that wrote nothing could give the same answer. `lume test` warns with [W0010] when a function drops the answer of a call that
changes something outside and none of its tests looks at it.
