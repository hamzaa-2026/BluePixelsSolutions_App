/// Represents the login payload returned by the server.
/// Fields:
/// - userName: authenticated username
/// - token: JWT or auth token string
/// - userType: type/role descriptor (if any)
/// - userId: unique user identifier
/// - userRoles: list of roles assigned to the user
/// - userCompanies: list of companies the user can access
class LoginResponse {
  final String userName;
  final String email;
  final String token;
  final String userType;
  final int userId;
  final List<UserRole> userRoles;
  final List<UserCompany> userCompanies;
  final List<GroupMenu> groupedMenusList;
  LoginResponse({
    required this.userName,
    required this.email,
    required this.token,
    required this.userType,
    required this.userId,
    required this.userRoles,
    required this.userCompanies,
    required this.groupedMenusList,
  });
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawUserId = json['userId'] ?? json['id'];
    return LoginResponse(
      userName: json['userName'] ?? json['username'] ?? '',
      email: json['email'] ?? json['userEmail'] ?? json['mail'] ?? '',
      token: json['token'] ?? '',
      userType: json['userType'] ?? '',
      userId: rawUserId is int ? rawUserId : int.tryParse('$rawUserId') ?? 0,
      userRoles: (json['userRoles'] as List? ?? [])
          .map((e) => UserRole.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      userCompanies: (json['userCompanies'] as List? ?? [])
          .map((e) => UserCompany.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      groupedMenusList: (json['groupedMenusList'] as List? ?? [])
          .map((e) => GroupMenu.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

/// A role entry for the user.
/// - id, userId: identifiers
/// - userName: name of the user
/// - roleId, roleName: role info
/// - status: whether role is active
class UserRole {
  final int id;
  final int userId;
  final String userName;
  final int roleId;
  final String roleName;
  final bool status;
  UserRole({
    required this.id,
    required this.userId,
    required this.userName,
    required this.roleId,
    required this.roleName,
    required this.status,
  });
  factory UserRole.fromJson(Map<String, dynamic> json) => UserRole(
        id: json['id'] ?? 0,
        userId: json['userId'] ?? 0,
        userName: json['userName'] ?? '',
        roleId: json['roleId'] ?? 0,
        roleName: json['roleName'] ?? '',
        status: json['status'] ?? false,
      );
}

/// A company the user can access.
/// - companyId: selected context identifier
/// - company: company name
/// - city: optional city descriptor
class UserCompany {
  final int id;
  final int userId;
  final int companyId;
  final String company;
  final String city;
  UserCompany({
    required this.id,
    required this.userId,
    required this.companyId,
    required this.company,
    required this.city,
  });
  factory UserCompany.fromJson(Map<String, dynamic> json) => UserCompany(
        id: json['id'] ?? 0,
        userId: json['userId'] ?? 0,
        companyId: json['companyId'] ?? 0,
        company: json['company'] ?? '',
        city: '${json['city'] ?? ''}',
      );
}

/// Payload returned by selectCompany.
/// - companyId: selected context
/// - groupedMenusList: menu tree configured for the company
/// - subscription: current subscription info (optional)
/// - unAssignedSubscription: any non-assigned subscription payload passthrough
class SelectCompanyResponse {
  final int companyId;
  final List<GroupMenu> groupedMenusList;
  final Subscription? subscription;
  final dynamic unAssignedSubscription;
  SelectCompanyResponse({
    required this.companyId,
    required this.groupedMenusList,
    this.subscription,
    this.unAssignedSubscription,
  });
  factory SelectCompanyResponse.fromJson(Map<String, dynamic> json) {
    return SelectCompanyResponse(
      companyId: json['companyId'] ?? 0,
      groupedMenusList: (json['groupedMenusList'] as List? ?? [])
          .map((e) => GroupMenu.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subscription: json['subscription'] == null
          ? null
          : Subscription.fromJson(Map<String, dynamic>.from(json['subscription'] as Map)),
      unAssignedSubscription: json['unAssignedSubscription'],
    );
  }
}

/// Top-level menu grouping for the company.
/// - menuName: group title
/// - sysSubMenu: entries in the group
class GroupMenu {
  final int id;
  final String menuName;
  final List<SysSubMenu> sysSubMenu;
  GroupMenu({required this.id, required this.menuName, required this.sysSubMenu});
  factory GroupMenu.fromJson(Map<String, dynamic> json) => GroupMenu(
        id: json['id'] ?? 0,
        menuName: json['menuName'] ?? '',
        sysSubMenu: (json['sysSubMenu'] as List? ?? [])
            .map((e) => SysSubMenu.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'menuName': menuName,
        'sysSubMenu': sysSubMenu.map((s) => s.toJson()).toList(),
      };
}

/// A leaf menu entry with permissions.
/// - controllerName: backend route/controller name
/// - isCreateAllowed/isReadAllowed/...: per-entry permissions
class SysSubMenu {
  final int id;
  final String menuName;
  final String controllerName;
  final bool isCreateAllowed;
  final bool isReadAllowed;
  final bool isUpdateAllowed;
  final bool isDeleteAllowed;
  SysSubMenu({
    required this.id,
    required this.menuName,
    required this.controllerName,
    required this.isCreateAllowed,
    required this.isReadAllowed,
    required this.isUpdateAllowed,
    required this.isDeleteAllowed,
  });
  factory SysSubMenu.fromJson(Map<String, dynamic> json) => SysSubMenu(
        id: json['id'] ?? 0,
        menuName: json['menuName'] ?? '',
        controllerName: json['controllerName'] ?? '',
        isCreateAllowed: json['isCreateAllowed'] ?? false,
        isReadAllowed: json['isReadAllowed'] ?? false,
        isUpdateAllowed: json['isUpdateAllowed'] ?? false,
        isDeleteAllowed: json['isDeleteAllowed'] ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'menuName': menuName,
        'controllerName': controllerName,
        'isCreateAllowed': isCreateAllowed,
        'isReadAllowed': isReadAllowed,
        'isUpdateAllowed': isUpdateAllowed,
        'isDeleteAllowed': isDeleteAllowed,
      };
}

/// Subscription details for the company.
/// - subscription fields describe plan type, dates, status, price, etc.
class Subscription {
  final int id;
  final String subscriptionNo;
  final String subscriptionName;
  final int subscriptionTypeId;
  final String subscriptionType;
  final String subscriptionDate;
  final String subscriptionExpiry;
  final String subscriptionStatus;
  final String subscriptionDescription;
  final String subscriptionStripeId;
  final int customerMasterAdminId;
  final String customerMasterAdmin;
  final num totalPrice;
  final bool status;
  final int companyId;
  final String companyName;
  Subscription({
    required this.id,
    required this.subscriptionNo,
    required this.subscriptionName,
    required this.subscriptionTypeId,
    required this.subscriptionType,
    required this.subscriptionDate,
    required this.subscriptionExpiry,
    required this.subscriptionStatus,
    required this.subscriptionDescription,
    required this.subscriptionStripeId,
    required this.customerMasterAdminId,
    required this.customerMasterAdmin,
    required this.totalPrice,
    required this.status,
    required this.companyId,
    required this.companyName,
  });
  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: json['id'] ?? 0,
        subscriptionNo: json['subscriptionNo'] ?? '',
        subscriptionName: json['subscriptionName'] ?? '',
        subscriptionTypeId: json['subscriptionTypeId'] ?? 0,
        subscriptionType: json['subscriptionType'] ?? '',
        subscriptionDate: json['subscriptionDate'] ?? '',
        subscriptionExpiry: json['subscriptionExpiry'] ?? '',
        subscriptionStatus: json['subscriptionStatus'] ?? '',
        subscriptionDescription: json['subscriptionDescription'] ?? '',
        subscriptionStripeId: json['subscriptionStripeId'] ?? '',
        customerMasterAdminId: json['customerMasterAdminId'] ?? 0,
        customerMasterAdmin: json['customerMasterAdmin'] ?? '',
        totalPrice: json['totalPrice'] ?? 0,
        status: json['status'] ?? false,
        companyId: json['companyId'] ?? 0,
        companyName: json['companyName'] ?? '',
      );
}
