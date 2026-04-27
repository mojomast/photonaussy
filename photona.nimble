# Package
version       = "0.1.0"
author        = "mojomast"
description   = "Photometry-based home lighting comfort triage CLI"
license       = "MIT"
srcDir        = "src"
binDir        = "bin"
bin           = @["main"]

# Dependencies
requires "nim >= 2.0.0"

after build:
  exec "cp bin/main bin/photona"

task test, "Run Photona unit tests":
  exec "nim c -r --path:src tests/test_main.nim"
