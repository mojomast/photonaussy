import std/[unittest, strutils]
import photona

suite "Photona core parser and instruments":
  test "sample parses room task and booleans":
    let c = parseCase(sampleInput())
    check c.room == "kitchen counter"
    check c.task.contains("knife prep")
    check c.glossySurface
    check c.hasLux

  test "target illuminance shortage is high for fine older task at 180 lux":
    let r = illuminanceInstrument(parseCase(sampleInput()))
    check r.level == high
    check r.headline.contains("shortage")

  test "adequate lux lowers illuminance risk":
    let c = parseCase("task: reading\nlux: 650\n")
    check illuminanceInstrument(c).level == low

  test "borderline reading lux is moderate":
    let c = parseCase("task: reading\nlux: 250\n")
    check illuminanceInstrument(c).level == moderate

  test "direct glare flags high with multiple geometry signs":
    let c = parseCase("complaint: harsh glare\nexposed_bulb: yes\nlamp_aimed_at_eyes: yes\nglossy_surface: yes\n")
    let r = glareReflectionInstrument(c)
    check r.level == high
    check r.evidence.len >= 3

  test "glossy surface alone is moderate glare risk":
    let c = parseCase("glossy_surface: yes\n")
    check glareReflectionInstrument(c).level == moderate

  test "screen in dark room with window mismatch is high contrast risk":
    let c = parseCase("screen: yes\ndark_room: yes\nscreen_near_window: yes\n")
    check contrastScreenInstrument(c).level == high

  test "screen absent is low contrast risk":
    let c = parseCase("task: cooking\n")
    check contrastScreenInstrument(c).level == low

  test "color critical task infers color risk without high cri":
    let c = parseCase("task: makeup\nhigh_cri: no\n")
    let r = colorFlickerInstrument(c)
    check r.level == moderate
    check r.headline.contains("color")

  test "flicker symptoms plus dimmer is high":
    let c = parseCase("led_dimmer: yes\nflicker_symptoms: yes\n")
    check colorFlickerInstrument(c).level == high

  test "analysis report includes primary mode and interventions":
    let report = analyzeCase(parseCase(sampleInput()))
    check report.primaryFailure.len > 0
    check report.results.len == 4
    check report.interventions.len >= 5

  test "rendered report contains required household guidance sections":
    let txt = analyzeText(sampleInput())
    check txt.contains("Photona lighting pathway card")
    check txt.contains("Glare/reflection sketch")
    check txt.contains("Safe reversible intervention ladder")
    check txt.contains("Safety guardrails")

  test "safety flags escalate hazards and persistent symptoms":
    let report = analyzeCase(parseCase("electrical_hazard: yes\npersistent_pain: yes\n"))
    let safety = report.safety.join("\n")
    check safety.contains("Electrical hazard")
    check safety.contains("eye-care")
