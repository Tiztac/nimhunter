# ===============================
# collector/logger.nim
# ===============================
import std/[times, strformat, os, asyncfile, locks, strutils, terminal, sequtils]
when defined(posix):
  import posix

# ---- Log Levels ----
type
  LogLevel* = enum
    llDebug = "DEBUG"
    llInfo  = "INFO"
    llWarn  = "WARN"
    llError = "ERROR"
    llCrit  = "CRITICAL"

# ---- Color Mapping ----
proc colorFor(level: LogLevel): ForegroundColor =
  case level
  of llDebug: fgCyan
  of llInfo:  fgGreen
  of llWarn:  fgYellow
  of llError: fgRed
  of llCrit:  fgMagenta

# ---- Logger Object ----
type
  CollectorLogger* = ref object
    lock*: Lock
    logFilePath*: string
    asyncFile*: AsyncFile
    maxFileSize*: int
    levelThreshold*: LogLevel
    enableConsole*: bool

# ---- Init Logger ----
proc newCollectorLogger*(filePath: string = "collector.log",
                         levelThreshold = llInfo,
                         enableConsole = true,
                         maxFileSize = 5_000_000): CollectorLogger =
  var f = openAsync(filePath, fmAppend)
  result = CollectorLogger(
    lock: initLock(),
    logFilePath: filePath,
    asyncFile: f,
    maxFileSize: maxFileSize,
    levelThreshold: levelThreshold,
    enableConsole: enableConsole
  )

# ---- Format Time ----
proc timeStamp(): string =
  let t = now().format("yyyy-MM-dd HH:mm:ss'.'fff")
  result = &"[{t}]"

# ---- Level comparison ----
proc levelToInt(l: LogLevel): int =
  case l
  of llDebug: 0
  of llInfo:  1
  of llWarn:  2
  of llError: 3
  of llCrit:  4

proc shouldLog(logger: CollectorLogger, level: LogLevel): bool =
  levelToInt(level) >= levelToInt(logger.levelThreshold)

# ---- Internal rotation check ----
proc checkRotation(logger: CollectorLogger) {.async.} =
  if fileExists(logger.logFilePath):
    let sz = getFileSize(logger.logFilePath)
    if sz > logger.maxFileSize:
      let rotated = logger.logFilePath & "." & format(now(), "yyyyMMdd_HHmmss")
      await logger.asyncFile.close()
      moveFile(logger.logFilePath, rotated)
      logger.asyncFile = openAsync(logger.logFilePath, fmAppend)

# ---- Core logging ----
proc log*(logger: CollectorLogger, level: LogLevel, msg: string) {.async.} =
  if not logger.shouldLog(level): return
  var line = &"{timeStamp()} [{level}] {msg}\n"

  acquire(logger.lock)
  try:
    await logger.checkRotation()
    await logger.asyncFile.write(line)
    await logger.asyncFile.flush()

    if logger.enableConsole:
      let c = colorFor(level)
      stdout.styledWriteLine(c, line.strip())
  finally:
    release(logger.lock)

# ---- Convenience shortcuts ----
proc debug*(logger: CollectorLogger, msg: string) {.async.} =
  await logger.log(llDebug, msg)

proc info*(logger: CollectorLogger, msg: string) {.async.} =
  await logger.log(llInfo, msg)

proc warn*(logger: CollectorLogger, msg: string) {.async.} =
  await logger.log(llWarn, msg)

proc error*(logger: CollectorLogger, msg: string) {.async.} =
  await logger.log(llError, msg)

proc critical*(logger: CollectorLogger, msg: string) {.async.} =
  await logger.log(llCrit, msg)

# ---- Close / cleanup ----
proc close*(logger: CollectorLogger) {.async.} =
  await logger.asyncFile.flush()
  await logger.asyncFile.close()
  deinitLock(logger.lock)
