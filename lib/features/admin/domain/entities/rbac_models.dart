class Permission {
  static const String usersRead = 'users.read';
  static const String usersUpdate = 'users.update';
  static const String academiesRead = 'academies.read';
  static const String academiesVerify = 'academies.verify';
  static const String coachesRead = 'coaches.read';
  static const String coachesVerify = 'coaches.verify';
  static const String venuesRead = 'venues.read';
  static const String venuesVerify = 'venues.verify';
  static const String tournamentsManage = 'tournaments.manage';
  static const String matchesManage = 'matches.manage';
  static const String productsManage = 'products.manage';
  static const String sellersVerify = 'sellers.verify';
  static const String ordersRead = 'orders.read';
  static const String reviewsModerate = 'reviews.moderate';
  static const String reportsManage = 'reports.manage';
  static const String notificationsManage = 'notifications.manage';
  static const String analyticsRead = 'analytics.read';
  static const String auditRead = 'audit.read';

  static const List<String> allPermissions = [
    usersRead,
    usersUpdate,
    academiesRead,
    academiesVerify,
    coachesRead,
    coachesVerify,
    venuesRead,
    venuesVerify,
    tournamentsManage,
    matchesManage,
    productsManage,
    sellersVerify,
    ordersRead,
    reviewsModerate,
    reportsManage,
    notificationsManage,
    analyticsRead,
    auditRead,
  ];
}

class Role {
  final String id;
  final String name;
  final String description;
  final List<String> permissions;

  const Role({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
  });

  bool hasPermission(String permission) => permissions.contains(permission);
}

enum AdminRoleType {
  superAdmin,
  admin,
  moderator,
  academyManager,
  coachManager,
  tournamentManager,
  marketplaceManager,
  supportAgent,
  contentManager,
  financeManager,
}
