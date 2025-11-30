# database_service.nim
# ذخیره‌سازی داده‌ها — نمونه با SQLite یا دیگر دیتابیس‌ها
proc initDB(path: string) =
  echo "initDB at ", path
