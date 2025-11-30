# report_service.nim
# ساخت گزارش HTML / PDF / CSV
proc buildReport(data: seq[string], format: string = "html") =
  echo "buildReport: format=", format, " items=", data.len
