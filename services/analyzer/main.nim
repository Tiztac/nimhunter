# main.nim (analyzer manager)
import asyncdispatch

proc startAnalyzer() {.async.} =
  echo "Analyzer manager started"
