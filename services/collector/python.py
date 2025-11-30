import os
import re

PROJECT_DIR = os.path.expanduser("~/Tools/nimhunter/services/collector")

def scan_files():
    nim_files = [f for f in os.listdir(PROJECT_DIR) if f.endswith(".nim")]
    logger_defs = {}
    errors = {}

    for filename in nim_files:
        path = os.path.join(PROJECT_DIR, filename)
        with open(path, "r", encoding="utf-8") as file:
            lines = file.readlines()
        
        # جستجوی تعریف‌های logger تکراری
        count_logger = 0
        for i, line in enumerate(lines):
            if re.search(r'\bvar\s+logger\s*=', line):
                count_logger += 1
                if filename not in logger_defs:
                    logger_defs[filename] = []
                logger_defs[filename].append(i+1)

        # جستجوی خطاهای سینتکسی ساده (خطای identifier expected but got keyword type)
        for i, line in enumerate(lines):
            if re.search(r'\btype\b', line) and re.search(r"\b(identifier expected|syntax error)\b", ' '.join(lines[max(0,i-2):i+3])):
                if filename not in errors:
                    errors[filename] = []
                errors[filename].append((i+1, "Possible 'identifier expected, but got keyword type' syntax error"))

            # نمونه خطای دیگر: دو تعریف logger در یک فایل
            if count_logger > 1:
                if filename not in errors:
                    errors[filename] = []
                errors[filename].append((None, f"Multiple logger definitions ({count_logger})"))

    return logger_defs, errors

def print_report(logger_defs, errors):
    print("=== گزارش تعریف های تکراری logger در فایل ها ===")
    for filename, lines in logger_defs.items():
        if len(lines) > 1:
            print(f"فایل: {filename} - خطوط تعریف logger: {lines} (تکراری)")
        else:
            print(f"فایل: {filename} - تعریف logger در خط {lines[0]}")

    print("\n=== گزارش خطاهای سینتکسی شناسایی شده ===")
    if not errors:
        print("هیچ خطایی گزارش نشده است.")
    else:
        for filename, error_list in errors.items():
            print(f"\nفایل: {filename}")
            for line_num, msg in error_list:
                if line_num:
                    print(f"  خطا در خط {line_num}: {msg}")
                else:
                    print(f"  خطا: {msg}")

if __name__ == "__main__":
    logger_defs, errors = scan_files()
    print_report(logger_defs, errors)
