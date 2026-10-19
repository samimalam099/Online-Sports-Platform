import 'package:flutter/material.dart';

class SportImageResolver {
  static const Map<String, String> _sportsImages = {
    'archery':
        'https://images.unsplash.com/photo-1511067007772-9da29974ce44?auto=format&fit=crop&w=800&q=80',
    'athletics':
        'https://images.unsplash.com/photo-1552674605-db6ffd4facb5?auto=format&fit=crop&w=800&q=80',
    'badminton':
        'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
    'basketball':
        'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=800&q=80',
    'boxing':
        'https://images.unsplash.com/photo-1549719386-74dfcbf7dbed?auto=format&fit=crop&w=800&q=80',
    'chess':
        'https://images.unsplash.com/photo-1529699211952-734e80c4d42b?auto=format&fit=crop&w=800&q=80',
    'cricket':
        'https://images.unsplash.com/photo-1531415074868-036b1c57e329?auto=format&fit=crop&w=800&q=80',
    'cycling':
        'https://images.unsplash.com/photo-1541625602330-2277a4c46182?auto=format&fit=crop&w=800&q=80',
    'esports':
        'https://images.unsplash.com/photo-1542751371-adc38448a05e?auto=format&fit=crop&w=800&q=80',
    'fitness':
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
    'football':
        'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?auto=format&fit=crop&w=800&q=80',
    'golf':
        'https://images.unsplash.com/photo-1535131749006-b7f58c99034b?auto=format&fit=crop&w=800&q=80',
    'gymnastics':
        'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=800&q=80',
    'handball':
        'https://images.unsplash.com/photo-1517649763962-0c623266ddc0?auto=format&fit=crop&w=800&q=80',
    'hockey':
        'https://images.unsplash.com/photo-1580748141549-71748dbe0bdc?auto=format&fit=crop&w=800&q=80',
    'kabaddi':
        'https://images.unsplash.com/photo-1569517282132-25d22f4573e6?auto=format&fit=crop&w=800&q=80',
    'kho-kho':
        'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?auto=format&fit=crop&w=800&q=80',
    'mma':
        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
    'multi-sport':
        'https://images.unsplash.com/photo-1471295253337-3ceaaedca402?auto=format&fit=crop&w=800&q=80',
    'padel':
        'https://images.unsplash.com/photo-1599474924187-334a4ae5bd3c?auto=format&fit=crop&w=800&q=80',
    'pickleball':
        'https://images.unsplash.com/photo-1618519764620-7403abdbdfe9?auto=format&fit=crop&w=800&q=80',
    'rugby':
        'https://images.unsplash.com/photo-1544698310-74ea9d1c8258?auto=format&fit=crop&w=800&q=80',
    'shooting':
        'https://images.unsplash.com/photo-1595590424283-b8f17842773f?auto=format&fit=crop&w=800&q=80',
    'skating':
        'https://images.unsplash.com/photo-1564769625905-50e93615e769?auto=format&fit=crop&w=800&q=80',
    'snooker':
        'https://images.unsplash.com/photo-1577741314755-048d8525d31e?auto=format&fit=crop&w=800&q=80',
    'squash':
        'https://images.unsplash.com/photo-1554068865-24cecd4e34b8?auto=format&fit=crop&w=800&q=80',
    'swimming':
        'https://images.unsplash.com/photo-1530549387789-4c1017266635?auto=format&fit=crop&w=800&q=80',
    'table-tennis':
        'https://images.unsplash.com/photo-1534158914592-062992fbe900?auto=format&fit=crop&w=800&q=80',
    'tennis':
        'https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?auto=format&fit=crop&w=800&q=80',
    'volleyball':
        'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?auto=format&fit=crop&w=800&q=80',
    'wrestling':
        'https://images.unsplash.com/photo-1574680096145-d05b474e2155?auto=format&fit=crop&w=800&q=80',
    'yoga':
        'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&w=800&q=80',
  };

  static String getSportImageUrl(String slugOrName, {String? customUrl}) {
    if (customUrl != null &&
        customUrl.trim().isNotEmpty &&
        customUrl.startsWith('http')) {
      return customUrl;
    }

    final key = slugOrName.toLowerCase().trim().replaceAll(' ', '-').replaceAll('_', '-');
    if (_sportsImages.containsKey(key)) {
      return _sportsImages[key]!;
    }

    // Try partial search
    for (final entry in _sportsImages.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) {
        return entry.value;
      }
    }

    return 'https://images.unsplash.com/photo-1471295253337-3ceaaedca402?auto=format&fit=crop&w=800&q=80';
  }

  static List<Color> getSportGradient(String slugOrName) {
    final key = slugOrName.toLowerCase().trim().replaceAll(' ', '-').replaceAll('_', '-');

    if (key.contains('cricket') || key.contains('football') || key.contains('hockey') || key.contains('golf')) {
      return const [Color(0xFF0F9B0F), Color(0xFF004D40)];
    } else if (key.contains('badminton') || key.contains('swimming') || key.contains('water')) {
      return const [Color(0xFF00B4D8), Color(0xFF0077B6)];
    } else if (key.contains('basketball') || key.contains('boxing') || key.contains('mma') || key.contains('wrestling')) {
      return const [Color(0xFFFF5722), Color(0xFFC2185B)];
    } else if (key.contains('tennis') || key.contains('padel') || key.contains('pickleball') || key.contains('archery')) {
      return const [Color(0xFFFF9800), Color(0xFFE65100)];
    } else if (key.contains('esports') || key.contains('chess')) {
      return const [Color(0xFF7B2CBF), Color(0xFF3C096C)];
    } else if (key.contains('yoga') || key.contains('gymnastics') || key.contains('fitness')) {
      return const [Color(0xFF10B981), Color(0xFF047857)];
    }

    return const [Color(0xFF2563EB), Color(0xFF1E40AF)];
  }

  static String getSportHighlightBadge(String slugOrName) {
    final key = slugOrName.toLowerCase().trim();
    if (key.contains('cricket')) return 'T20 & Box Turfs';
    if (key.contains('football')) return '5v5 & 11v11 Turfs';
    if (key.contains('badminton')) return 'Indoor Wooden & Synthetic';
    if (key.contains('tennis')) return 'Clay & Synthetic Courts';
    if (key.contains('basketball')) return 'Full & Half Court';
    if (key.contains('swimming')) return 'Olympic & Heated Pools';
    if (key.contains('archery')) return 'Recurve & Compound 70m';
    if (key.contains('athletics')) return 'Synthetic Track & Jumps';
    if (key.contains('boxing')) return 'Ring & Sparring Sessions';
    if (key.contains('pickleball')) return 'Dedicated Courts';
    if (key.contains('table-tennis') || key.contains('table tennis')) return 'ITTF Approved Tables';
    if (key.contains('kabaddi')) return 'Pro Mat & Clay Mats';
    if (key.contains('squash')) return 'Glass-Back Courts';
    if (key.contains('padel')) return 'Glass-Walled Panoramic';
    if (key.contains('golf')) return 'Driving Range & 18-Hole';
    if (key.contains('esports')) return 'Lan & Tournament Hubs';
    return 'Venues & Coaches Available';
  }
}
