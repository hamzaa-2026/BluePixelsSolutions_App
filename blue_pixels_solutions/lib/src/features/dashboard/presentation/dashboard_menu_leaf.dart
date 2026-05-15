/// Dashboard-side menu DTO used for building the Drawer dynamically.
///
/// We keep this model close to the Dashboard feature (instead of global domain)
/// because it mirrors backend menu/module payloads.
class MenuLeaf {
  final int id;
  final String menuName;
  final int parentId;
  final String controllerName;

  const MenuLeaf({
    required this.id,
    required this.menuName,
    required this.parentId,
    required this.controllerName,
  });

  /// Backend payloads for menus/module series sometimes vary in key casing.
  /// This parser is defensive so the UI doesn't show "No menus assigned" due to casing mismatch.
  factory MenuLeaf.fromJson(Map<String, dynamic> json) {
    final dynamic rawId =
        json['id'] ?? json['Id'] ?? json['moduleId'] ?? json['ModuleId'];
    final dynamic rawParentId = json['parentId'] ?? json['ParentId'];
    final dynamic rawName =
        json['menuName'] ??
        json['MenuName'] ??
        json['moduleName'] ??
        json['ModuleName'] ??
        json['name'] ??
        json['Name'];
    final dynamic rawController =
        json['controllerName'] ??
        json['ControllerName'] ??
        json['tableName'] ??
        json['TableName'] ??
        json['controller'] ??
        json['Controller'];

    return MenuLeaf(
      id: (rawId as num?)?.toInt() ?? int.tryParse('$rawId') ?? 0,
      menuName: (rawName ?? '').toString(),
      parentId:
          (rawParentId as num?)?.toInt() ?? int.tryParse('$rawParentId') ?? 0,
      controllerName: (rawController ?? '').toString(),
    );
  }
}
