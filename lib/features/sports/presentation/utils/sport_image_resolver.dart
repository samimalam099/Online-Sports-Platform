import 'package:flutter/material.dart';
import '../../../../core/utils/image_url_helper.dart';

class SportImageResolver {
  static const Map<String, String> _sportsImages = {
    'archery':
        'https://images.unsplash.com/photo-1513297887119-d46091b24bfa?auto=format&fit=crop&w=800&q=80',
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
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80',
    'cycling':
        'https://images.unsplash.com/photo-1541625602330-2277a4c46182?auto=format&fit=crop&w=800&q=80',
    'esports':
        'https://images.unsplash.com/photo-1542751371-adc38448a05e?auto=format&fit=crop&w=800&q=80',
    'fitness':
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
    'football':
        'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=800&q=80',
    'golf':
        'https://images.unsplash.com/photo-1535131749006-b7f58c99034b?auto=format&fit=crop&w=800&q=80',
    'gymnastics':
        'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=800&q=80',
    'handball':
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
    'hockey':
        'https://images.unsplash.com/photo-1580748141549-71748dbe0bdc?auto=format&fit=crop&w=800&q=80',
    'kabaddi':
        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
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

  /// Returns the file name of the 3D sport equipment logo
  static String getSportFileName(String slugOrName) {
    final key = slugOrName
        .toLowerCase()
        .trim()
        .replaceAll(' ', '_')
        .replaceAll('-', '_');

    if (key == 'all' || key == 'all_grounds' || key.contains('trophy')) {
      return 'custom_game.png';
    }
    if (key.contains('badminton')) return 'badminton.png';
    if (key.contains('box_cricket')) {
      return 'box_cricket.png';
    }
    if (key.contains('cricket_nets') || key.contains('nets')) {
      return 'cricket_nets.png';
    }
    if (key.contains('leather_cricket') ||
        key.contains('tennis_cricket') ||
        key.contains('cricket')) {
      return 'cricket.png';
    }
    if (key.contains('football') || key.contains('soccer')) {
      return 'football.png';
    }
    if (key.contains('table_tennis') || key.contains('ping_pong')) {
      return 'table_tennis.png';
    }
    if (key.contains('golf')) return 'golf.png';
    if (key.contains('squash')) return 'squash.png';
    if (key.contains('billiard') || key.contains('pool') || key.contains('snooker')) {
      return 'billiard.png';
    }
    if (key.contains('motor') || key.contains('kart') || key.contains('racing')) {
      return 'motor_sport.png';
    }
    if (key.contains('padel')) return 'padel.png';
    if (key.contains('pickleball')) return 'pickleball.png';
    if (key.contains('swimming') || key.contains('pool')) {
      return 'swimming.png';
    }
    if (key.contains('basketball')) return 'basketball.png';
    if (key.contains('volleyball')) return 'volleyball.png';
    if (key.contains('tennis')) return 'tennis.png';
    if (key.contains('hockey')) return 'hockey.png';
    if (key.contains('kabaddi')) return 'kabaddi.png';
    if (key.contains('kho_kho') || key.contains('khokho')) {
      return 'kho_kho.png';
    }
    if (key.contains('athletics') ||
        key.contains('running') ||
        key.contains('track')) {
      return 'athletics.png';
    }
    if (key.contains('boxing')) return 'boxing.png';
    if (key.contains('mma') || key.contains('martial')) {
      return 'mma.png';
    }
    if (key.contains('wrestling')) return 'wrestling.png';
    if (key.contains('archery')) return 'archery.png';
    if (key.contains('shooting')) return 'shooting.png';
    if (key.contains('handball')) return 'handball.png';
    if (key.contains('rugby')) return 'rugby.png';
    if (key.contains('chess')) return 'chess.png';
    if (key.contains('cycling') || key.contains('cycle')) {
      return 'cycling.png';
    }
    if (key.contains('skating') || key.contains('roller')) {
      return 'skating.png';
    }
    if (key.contains('esports') || key.contains('gaming')) {
      return 'esports.png';
    }
    if (key.contains('fitness') || key.contains('gym') || key.contains('workout')) {
      return 'fitness.png';
    }
    if (key.contains('yoga')) return 'yoga.png';

    return 'custom_game.png';
  }

  /// Returns the local asset path
  static String getSportAssetPath(String slugOrName) {
    return 'assets/images/sports/${getSportFileName(slugOrName)}';
  }

  /// Returns the live backend URL for the 3D sport equipment logo
  static String getSportBackendUrl(String slugOrName) {
    return ImageUrlHelper.normalize('/public/sports/${getSportFileName(slugOrName)}');
  }

  /// Builds a high-resolution 3D sport equipment widget that prioritizes:
  /// 1. Backend network image (live from API/server over HTTP)
  /// 2. Local asset image (offline/bundled)
  /// 3. Fallback widget
  static Widget buildSportImage({
    required String slugOrName,
    String? customUrl,
    double size = 44,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
  }) {
    final fileName = getSportFileName(slugOrName);
    final rawUrl = (customUrl != null && customUrl.trim().isNotEmpty)
        ? customUrl.trim()
        : '/public/sports/$fileName';
    final networkUrl = ImageUrlHelper.normalize(rawUrl);
    final assetPath = 'assets/images/sports/$fileName';

    Widget fallbackWidget = fallback ??
        Icon(
          Icons.sports_rounded,
          size: size * 0.6,
          color: Colors.grey,
        );

    Widget assetWidget = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, __, ___) => fallbackWidget,
    );

    if (networkUrl.isEmpty) {
      return assetWidget;
    }

    return Image.network(
      networkUrl,
      width: size,
      height: size,
      fit: fit,
      cacheWidth: 500,
      errorBuilder: (_, __, ___) => assetWidget,
    );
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
