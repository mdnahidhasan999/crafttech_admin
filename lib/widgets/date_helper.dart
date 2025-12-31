import 'package:intl/intl.dart';

class DateHelper {
  // 🔥 বাংলা ডিজিট থেকে ইংরেজি ডিজিট
  static String bnToEn(String input) {
    const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    for (int i = 0; i < bn.length; i++) {
      input = input.replaceAll(bn[i], en[i]);
    }
    return input;
  }

  // 🔥 DB safe format: yyyy-MM-dd
  static String normalizeDate(String raw) {
    if (raw.isEmpty) return '';
    raw = bnToEn(raw);

    try {
      // If the date contains time, extract only date part
      if (raw.contains("T")) raw = raw.split("T").first;
      if (raw.contains(" ")) raw = raw.split(" ").first;

      final dt = DateTime.parse(raw);
      return DateFormat('yyyy-MM-dd').format(dt);
    } catch (_) {
      return raw;
    }
  }

// 🔥 DB safe time: force HH:mm — but preserve original if parsing fails
  static String normalizeTime(String? raw) {
    if (raw == null) return "";

    raw = bnToEn(raw.trim());
    if (raw.isEmpty) return "";   // Empty হলে empty ফেরত

    final formats = [
      DateFormat("HH:mm"),
      DateFormat("H:mm"),
      DateFormat("hh:mm a"),
      DateFormat("h:mm a"),
      DateFormat("a h:mm"),
    ];

    for (final f in formats) {
      try {
        final dt = f.parse(raw);
        return DateFormat("HH:mm").format(dt);
      } catch (_) {}
    }

    // ❗ If parsing fails → return original time (never lose original)
    return raw;
  }

  // 🔥 Safe parser → NEVER crashes
  static DateTime? safeParse(String date, [String? time]) {
    try {
      final d = bnToEn(date.trim());
      final t = time == null ? "" : bnToEn(time.trim());

      // যদি time খালি → শুধু date parse
      if (t.isEmpty) {
        return DateTime.parse(d);
      }

      // time normalize করো (HH:mm) format এ
      final normalized = normalizeTime(t);

      // এখন parse করো YYYY-MM-DD HH:mm
      return DateTime.parse("$d $normalized:00");
    } catch (_) {
      return null;
    }
  }




  // 🔥 UI Date: 22 November 2025 in Bengali
  static String displayDate(DateTime dt) {
    return DateFormat('d MMMM, y', 'bn').format(dt);
  }

  // 🔥 UI Time: 10:30 AM → সকাল ১০:৩০
  // 🔥 বাংলা সময়: সকাল / দুপুর / বিকাল / রাত — Auto detect
  static String displayTime(DateTime dt) {
    final hour = dt.hour;
    final minute = dt.minute;

    String period = "";

    if (hour >= 4 && hour < 12) {
      period = "সকাল";
    } else if (hour >= 12 && hour < 16) {
      period = "দুপুর";
    } else if (hour >= 16 && hour < 19) {
      period = "বিকাল";
    } else {
      period = "রাত";
    }

    // সময় 12-ঘণ্টা ফরম্যাটে দেখানো
    final formattedTime = DateFormat('h:mm', 'bn').format(dt);

    return "$period $formattedTime";
  }

}