# logger.nim (output)
import ../../utils/logger_base

proc outputLog(msg: string) =
  logger_base.log("[output] " & msg)
