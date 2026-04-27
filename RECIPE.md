# Nim Build Recipe

## Step 1: Scaffold
```bash
cp -r ~/builds/templates/nim/* ~/builds/<NAME>/
cd ~/builds/<NAME>
# Replace photona in .nimble, src/main.nim, tests/test_main.nim
```

## Step 2: Core Module
- Implement logic in `src/photona.nim`
- Export public procs with `*`
- Use stdlib only; avoid nimble deps unless spec requires

## Step 3: CLI
- `src/main.nim` parses `commandLineParams()` or use `parseopt`
- Handle `--help`, exit codes, stderr for errors

## Step 4: Tests
- `nimble test` discovers tests in `tests/`
- Use `unittest` from stdlib
- Aim for 10+ tests minimum

## Step 5: Build & Verify
```bash
nimble build          # produces bin/<NAME>
./bin/<NAME> --help
nimble test
```

## Step 6: README + .gitignore
- Write README.md with install, usage, test commands
- Ensure .gitignore ignores `bin/`, `nimcache/`, `*.exe`
