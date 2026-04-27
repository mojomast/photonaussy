import std/[strutils, tables, sequtils, math]

type
  LightingCase* = object
    room*: string
    task*: string
    complaint*: string
    timeOfDay*: string
    lux*: float
    hasLux*: bool
    ageGroup*: string
    dominantHand*: string
    lightPosition*: string
    exposedBulb*: bool
    lampAimedAtEyes*: bool
    brightWindowInView*: bool
    glossySurface*: bool
    screenUse*: bool
    screenNearWindow*: bool
    darkRoom*: bool
    darkSurfaces*: bool
    underCabinetOrBodyShadow*: bool
    ledOnDimmer*: bool
    flickerSymptoms*: bool
    colorCritical*: bool
    criKnownHigh*: bool
    eveningUse*: bool
    electricalHazard*: bool
    persistentSymptoms*: bool
    rentalLimited*: bool
    notes*: string

  RiskLevel* = enum
    low, moderate, high

  InstrumentResult* = object
    name*: string
    level*: RiskLevel
    headline*: string
    evidence*: seq[string]
    advice*: seq[string]

  AnalysisReport* = object
    caseFile*: LightingCase
    primaryFailure*: string
    confidence*: string
    results*: seq[InstrumentResult]
    interventions*: seq[string]
    safety*: seq[string]

const FineTasks = ["reading", "sewing", "craft", "painting", "makeup", "medicine", "medication", "repair", "knife", "cooking", "labels", "study", "desk", "laptop"]
const ColorTasks = ["makeup", "paint", "painting", "clothing", "food", "cooking", "craft", "medicine", "stain"]

proc `$`*(r: RiskLevel): string =
  case r
  of low: "low"
  of moderate: "moderate"
  of high: "high"

proc yn(s: string): bool =
  let v = s.strip.toLowerAscii
  v in ["yes", "y", "true", "1", "on", "present", "high", "older"]

proc norm(s: string): string = s.strip.toLowerAscii

proc mentionsAny(s: string; words: openArray[string]): bool =
  let n = norm(s)
  for w in words:
    if n.contains(w): return true
  false

proc boolField(data: Table[string, string]; keys: openArray[string]): bool =
  for k in keys:
    if data.hasKey(k): return yn(data[k])
  false

proc strField(data: Table[string, string]; keys: openArray[string]; default = ""): string =
  for k in keys:
    if data.hasKey(k): return data[k].strip
  default

proc parseCase*(text: string): LightingCase =
  ## Parse a local-first, line-based case file. Format: key: value or key=value.
  var data = initTable[string, string]()
  for raw in text.splitLines:
    let line = raw.strip
    if line.len == 0 or line.startsWith("#"): continue
    var idx = line.find(':')
    if idx < 0: idx = line.find('=')
    if idx <= 0: continue
    let key = line[0 ..< idx].strip.toLowerAscii.replace("-", "_").replace(" ", "_")
    let val = line[idx + 1 .. ^1].strip
    data[key] = val

  result.room = strField(data, ["room"], "unspecified room")
  result.task = strField(data, ["task", "activity"], "general visibility")
  result.complaint = strField(data, ["complaint", "problem"], "unknown")
  result.timeOfDay = strField(data, ["time", "time_of_day"], "unspecified")
  result.ageGroup = strField(data, ["age", "age_group", "eyes"], "unspecified")
  result.dominantHand = strField(data, ["dominant_hand", "hand"], "unspecified")
  result.lightPosition = strField(data, ["light_position", "lamp_position", "fixture_position"], "unspecified")
  result.notes = strField(data, ["notes"], "")
  let luxStr = strField(data, ["lux", "task_lux", "phone_lux"], "")
  if luxStr.len > 0:
    try:
      result.lux = parseFloat(luxStr)
      result.hasLux = true
    except ValueError:
      result.hasLux = false
  result.exposedBulb = boolField(data, ["exposed_bulb", "bare_bulb", "unshielded_led"])
  result.lampAimedAtEyes = boolField(data, ["lamp_aimed_at_eyes", "aimed_at_eyes", "lamp_in_eyes"])
  result.brightWindowInView = boolField(data, ["bright_window", "window_in_view", "bright_window_in_view"])
  result.glossySurface = boolField(data, ["glossy_surface", "glossy_desk", "glossy_page", "reflective_counter", "mirror_glass"])
  result.screenUse = boolField(data, ["screen", "screen_use", "monitor", "tv"])
  result.screenNearWindow = boolField(data, ["screen_near_window", "window_behind_screen", "window_reflection"])
  result.darkRoom = boolField(data, ["dark_room", "mostly_dark", "low_ambient"])
  result.darkSurfaces = boolField(data, ["dark_surfaces", "dark_walls", "dark_desk"])
  result.underCabinetOrBodyShadow = boolField(data, ["shadow", "body_shadow", "hand_shadow", "under_cabinet", "cabinet_shadow"])
  result.ledOnDimmer = boolField(data, ["led_dimmer", "dimmer", "dimmed_led"])
  result.flickerSymptoms = boolField(data, ["flicker", "flicker_symptoms", "headache_when_dimmed"])
  result.colorCritical = boolField(data, ["color_critical", "color_accuracy", "color_matters"]) or mentionsAny(result.task, ColorTasks)
  result.criKnownHigh = boolField(data, ["high_cri", "cri_90", "good_cri"])
  result.eveningUse = boolField(data, ["evening", "night", "bedtime"]) or norm(result.timeOfDay).contains("evening") or norm(result.timeOfDay).contains("night")
  result.electricalHazard = boolField(data, ["electrical_hazard", "burning_smell", "buzzing", "damaged_fixture", "hot_plug"])
  result.persistentSymptoms = boolField(data, ["persistent_pain", "vision_changes", "severe_headaches", "medical_flag"])
  result.rentalLimited = boolField(data, ["rental", "no_permanent_changes"])

proc targetLux(c: LightingCase): tuple[minLux, preferredLux: float] =
  let fine = mentionsAny(c.task, FineTasks)
  let older = norm(c.ageGroup).contains("older") or norm(c.ageGroup).contains("60") or norm(c.ageGroup).contains("senior")
  if fine and older: (500.0, 750.0)
  elif fine: (300.0, 500.0)
  elif mentionsAny(c.task, ["hall", "relax", "tv", "navigation"]): (50.0, 150.0)
  else: (150.0, 300.0)

proc fmtLux(x: float): string = $int(round(x))

proc illuminanceInstrument*(c: LightingCase): InstrumentResult =
  result.name = "Illuminance / task-fit"
  let tgt = targetLux(c)
  if c.hasLux:
    result.evidence.add("rough task-plane reading: " & fmtLux(c.lux) & " lux; practical target band about " & fmtLux(tgt.minLux) & "-" & fmtLux(tgt.preferredLux) & " lux")
    if c.lux < tgt.minLux * 0.65:
      result.level = high
      result.headline = "likely illuminance shortage for this task"
    elif c.lux < tgt.minLux:
      result.level = moderate
      result.headline = "borderline task light; improve placement before buying brighter bulbs"
    else:
      result.level = low
      result.headline = "measured brightness is probably not the main failure"
  else:
    result.evidence.add("no lux reading supplied; using task and geometry clues")
    if mentionsAny(c.complaint, ["dim", "hard", "read", "labels"]) or c.underCabinetOrBodyShadow:
      result.level = moderate
      result.headline = "possible task-plane light shortage"
    else:
      result.level = low
      result.headline = "no strong illuminance-shortage evidence"
  if c.underCabinetOrBodyShadow: result.evidence.add("shadow source reported near task plane")
  if c.darkSurfaces: result.evidence.add("dark surfaces absorb useful bounce light")
  result.advice = @["Measure or estimate light at the work surface, phone flat on the plane if available.", "Try moving an existing lamp closer and to the non-dominant-hand side before increasing wattage.", "Add ambient fill if a single bright point feels harsh."]

proc glareReflectionInstrument*(c: LightingCase): InstrumentResult =
  result.name = "Glare / reflection / shadow geometry"
  var score = 0
  if c.exposedBulb: inc score; result.evidence.add("exposed or unshielded source reported")
  if c.lampAimedAtEyes: inc score; result.evidence.add("lamp or LED is aimed toward eyes")
  if c.brightWindowInView: inc score; result.evidence.add("bright window is in the visual field")
  if c.glossySurface: inc score; result.evidence.add("glossy/reflective work surface can create veiling reflections")
  if c.underCabinetOrBodyShadow: inc score; result.evidence.add("cabinet/hand/body shadow likely blocks useful light")
  if mentionsAny(c.complaint, ["glare", "harsh", "reflection", "shadow"]): inc score; result.evidence.add("complaint language points to glare/reflection/shadow")
  if score >= 3: result.level = high; result.headline = "geometry problem likely: glare, reflection, or shadow"
  elif score >= 1: result.level = moderate; result.headline = "some glare/reflection/shadow risk"
  else: result.level = low; result.headline = "no strong glare geometry flags"
  result.advice = @["Shield bare bulbs or bounce light off a wall/ceiling instead of exposing LEDs to the eye.", "Move shiny pages, screens, or glossy counters until bright-source reflections disappear from the viewing angle.", "Place task lamps opposite the dominant hand to reduce hand shadows."]

proc contrastScreenInstrument*(c: LightingCase): InstrumentResult =
  result.name = "Luminance contrast / screen-window balance"
  var score = 0
  if c.screenUse and c.darkRoom: score += 2; result.evidence.add("screen in a dark room creates large bright/dark adaptation jumps")
  if c.screenNearWindow: score += 2; result.evidence.add("screen/window mismatch or reflected window risk")
  if c.brightWindowInView and c.darkSurfaces: score += 1; result.evidence.add("bright window plus dark surroundings can force repeated adaptation")
  if mentionsAny(c.complaint, ["fatigue", "tiring", "uneven", "screen"]): inc score; result.evidence.add("complaint suggests luminance-ratio discomfort")
  if score >= 3: result.level = high; result.headline = "visual field contrast is probably too extreme"
  elif score >= 1: result.level = moderate; result.headline = "moderate luminance-ratio risk"
  else: result.level = low; result.headline = "screen/contrast balance appears acceptable"
  result.advice = @["Add soft ambient fill behind or beside the screen rather than making the screen brighter.", "Avoid facing a bright window directly; rotate desk or use blinds/curtains for tests.", "Keep task/background brightness closer together while preserving enough task detail contrast."]

proc colorFlickerInstrument*(c: LightingCase): InstrumentResult =
  result.name = "Color trust / flicker suspicion / evening constraint"
  var score = 0
  if c.colorCritical and not c.criKnownHigh: inc score; result.evidence.add("task depends on trustworthy color but high CRI is not confirmed")
  if c.ledOnDimmer: inc score; result.evidence.add("LED on dimmer is a common flicker suspicion combination")
  if c.flickerSymptoms: score += 2; result.evidence.add("symptoms are temporally associated with flicker/dimming")
  if c.eveningUse: inc score; result.evidence.add("evening use calls for comfort without unsafe dimness")
  if score >= 3: result.level = high; result.headline = "color/flicker/evening tradeoff needs testing"
  elif score >= 1: result.level = moderate; result.headline = "some color, flicker, or evening constraints"
  else: result.level = low; result.headline = "no major color/flicker flags"
  result.advice = @["For makeup, food, medicine labels, art, and clothing, test a known high-CRI bulb rather than only changing CCT.", "If headaches or shimmer occur on a dimmer, test the same task with a non-dimmed lamp or different bulb; do not treat this as a medical diagnosis.", "In the evening, prefer low-glare warm ambient fill plus local task light over an exposed high-output source."]

proc choosePrimary(results: seq[InstrumentResult]): string =
  var best = results[0]
  for r in results:
    if ord(r.level) > ord(best.level): best = r
  best.name & " — " & best.headline

proc buildInterventions*(c: LightingCase; results: seq[InstrumentResult]): seq[string] =
  result.add("1. Reversible geometry test: sit/stand in the task position and move the existing lamp until light lands on the work, not in the eyes.")
  if c.exposedBulb or c.lampAimedAtEyes: result.add("2. Add shade/diffusion or bounce the source off a wall/ceiling; avoid staring at bare LEDs or bulbs.")
  if c.underCabinetOrBodyShadow: result.add("3. Put task light on the side opposite the dominant hand or add under-cabinet/task fill for counters.")
  if c.glossySurface or c.screenNearWindow: result.add("4. Break reflection paths: rotate glossy pages/screens, use matte desk pads, or soften window light with blinds.")
  if c.screenUse and c.darkRoom: result.add("5. Add soft background light near the screen to reduce eye adaptation jumps.")
  if c.hasLux and c.lux < targetLux(c).minLux: result.add("6. If geometry fixes are not enough, add a closer task lamp before replacing every room bulb.")
  if c.colorCritical and not c.criKnownHigh: result.add("7. For color-critical work, test a labeled high-CRI lamp and compare familiar objects.")
  if c.ledOnDimmer or c.flickerSymptoms: result.add("8. Test without dimming or with a different quality bulb; stop if symptoms persist.")
  if c.eveningUse: result.add("9. Evening compromise: low, shielded, warm ambient fill plus task-only light; keep paths safely visible.")
  if c.rentalLimited: result.add("10. Rental-safe options: plug-in lamps, clamp lamps, shades, curtains, matte pads, and bulb swaps; avoid permanent wiring.")

proc analyzeCase*(c: LightingCase): AnalysisReport =
  result.caseFile = c
  result.results = @[illuminanceInstrument(c), glareReflectionInstrument(c), contrastScreenInstrument(c), colorFlickerInstrument(c)]
  result.primaryFailure = choosePrimary(result.results)
  let highs = result.results.filterIt(it.level == high).len
  let mods = result.results.filterIt(it.level == moderate).len
  result.confidence = if highs >= 1 and mods >= 1: "medium-high" elif highs >= 1 or mods >= 2: "medium" else: "low-medium"
  result.interventions = buildInterventions(c, result.results)
  result.safety = @["This is household lighting triage, not medical diagnosis, code compliance, or electrical repair instruction."]
  if c.electricalHazard: result.safety.add("Electrical hazard flag: stop using the suspect fixture/cord and call a qualified professional.")
  if c.persistentSymptoms: result.safety.add("Persistent eye pain, vision changes, severe headaches, or migraine concerns should be discussed with a clinician/eye-care professional.")
  result.safety.add("Treat phone lux readings as rough evidence; sensors vary with angle, distance, and calibration.")

proc sampleInput*(): string =
  """# Photona sample case file (key: value)
room: kitchen counter
task: cooking knife prep and reading labels
complaint: shadowy, harsh under cabinet, hard-to-read labels
time: evening
lux: 180
age_group: older adult
lamp_position: overhead behind body
exposed_bulb: no
lamp_aimed_at_eyes: no
bright_window: no
glossy_surface: yes
shadow: yes
screen: no
led_dimmer: yes
flicker_symptoms: no
color_critical: yes
high_cri: no
electrical_hazard: no
persistent_pain: no
rental: yes
notes: renter wants reversible changes only
"""

proc demoCase*(): LightingCase = parseCase(sampleInput())

proc renderReport*(report: AnalysisReport): string =
  var lines: seq[string] = @[]
  let c = report.caseFile
  lines.add("# Photona lighting pathway card")
  lines.add("")
  lines.add("Room/task: " & c.room & " / " & c.task)
  lines.add("Complaint: " & c.complaint)
  lines.add("Primary failure mode: " & report.primaryFailure)
  lines.add("Confidence: " & report.confidence)
  lines.add("")
  lines.add("## Instrument readings")
  for r in report.results:
    lines.add("- " & r.name & ": " & $r.level & " — " & r.headline)
    for e in r.evidence: lines.add("  evidence: " & e)
    if r.advice.len > 0: lines.add("  first move: " & r.advice[0])
  lines.add("")
  lines.add("## Glare/reflection sketch")
  lines.add("```")
  lines.add("[window/bulb] ---> (eye?)        direct glare check")
  lines.add("[lamp] ----> [task plane] ---> (eye?) reflected glare check")
  lines.add("[body/hand/cabinet] XXX [task]   shadow blockage check")
  lines.add("```")
  lines.add("")
  lines.add("## Safe reversible intervention ladder")
  for i in report.interventions: lines.add("- " & i)
  lines.add("")
  lines.add("## Safety guardrails")
  for s in report.safety: lines.add("- " & s)
  lines.join("\n")

proc analyzeText*(text: string): string = renderReport(analyzeCase(parseCase(text)))
