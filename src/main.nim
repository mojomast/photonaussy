import std/[os, strutils]
import photona

const HelpText = """
Photona — home lighting comfort and task-visibility triage

Usage:
  photona --help
  photona sample
  photona demo
  photona analyze <file>

Commands:
  sample          Print a sample line-based case file you can edit.
  demo            Analyze the built-in kitchen-counter example.
  analyze <file>  Analyze a local key:value case file.

Case format:
  One key per line: room, task, complaint, time, lux, age_group,
  exposed_bulb, lamp_aimed_at_eyes, bright_window, glossy_surface,
  shadow, screen, screen_near_window, dark_room, dark_surfaces,
  led_dimmer, flicker_symptoms, color_critical, high_cri,
  electrical_hazard, persistent_pain, rental.

Photona gives practical lighting ergonomics guidance; it is not a medical,
electrical, building-code, or circadian-health authority.
"""

proc fail(msg: string; code = 1) =
  stderr.writeLine("photona: " & msg)
  stderr.writeLine("Try: photona --help")
  quit(code)

proc main() =
  let args = commandLineParams()
  if args.len == 0 or args[0] in ["--help", "-h", "help"]:
    echo HelpText.strip
    quit(0)

  case args[0]
  of "sample":
    if args.len != 1: fail("sample takes no arguments")
    stdout.write(sampleInput())
  of "demo":
    if args.len != 1: fail("demo takes no arguments")
    echo renderReport(analyzeCase(demoCase()))
  of "analyze":
    if args.len != 2: fail("analyze requires exactly one file path")
    if not fileExists(args[1]): fail("file not found: " & args[1])
    echo analyzeText(readFile(args[1]))
  else:
    fail("unknown command: " & args[0])

when isMainModule:
  main()
