# logger_base.nim
# لاگر پایه استفاده‌شده در تمام ماژول‌ها
import times, strformat

proc log(msg: string) =
  let t = now().format("yyyy-MM-dd HH:mm:ss")
  echo &"[{t}] {msg}"
