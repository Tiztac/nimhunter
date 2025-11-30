# api_service.nim
# API برای تعامل با کاربران و سرویس‌ها (مثال با Jester یا httpbeast)
proc startAPI(port: int = 8080) =
  echo "startAPI on port ", port
