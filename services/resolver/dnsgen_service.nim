# dnsgen_service.nim
# تولید دامنه‌های جهشی / ترکیبی برای کشف زیر دامنه‌ها
proc generate(wordlistFile: string, domain: string) =
  echo "generate: ", wordlistFile, domain
