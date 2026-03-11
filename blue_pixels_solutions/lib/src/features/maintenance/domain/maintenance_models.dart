class WorkOrder {
  final String id;
  final String title;
  final String priority;
  final String status;
  WorkOrder({required this.id, required this.title, required this.priority, required this.status});
  factory WorkOrder.fromJson(Map<String, dynamic> json) => WorkOrder(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        priority: '${json['priority'] ?? ''}',
        status: '${json['status'] ?? ''}',
      );
}
