# json_helpers.nim
# توابع پردازش JSON و تبدیل‌ها
import json

proc loadJson(path: string): JsonNode =
  # نمونه‌ی اولیه
  result = parseJson("{}")
