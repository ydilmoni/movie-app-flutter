// ─── תאריך לתצוגה ────────────────────────────────────────────────────────────

/// הופכת תאריך של המאגר, 2026-12-22, לסדר שרגילים אליו: 22.12.2026
String formatDate(String isoDate) {
  if (isoDate.isEmpty) return '';
  return isoDate.split('-').reversed.join('.');
}