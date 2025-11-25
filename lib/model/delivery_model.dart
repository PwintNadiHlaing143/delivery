class Staff {
  final int staffId;
  final String staffName;
  final String staffPhone;
  final String staffAddress;
  final bool staffStatus;
  final String groupName;
  final String? createdAt;
  final String? updatedAt;

  Staff({
    required this.staffId,
    required this.staffName,
    required this.staffPhone,
    required this.staffAddress,
    required this.staffStatus,
    required this.groupName,
    this.createdAt,
    this.updatedAt,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      staffId: json['staff_id'] ?? 0, // default 0 if null
      staffName: json['staff_name'] ?? '',
      staffPhone: json['staff_phone'] ?? '',
      staffAddress: json['staff_address'] ?? '',
      staffStatus: json['staff_status'] ?? 0, // default 0 if null
      groupName: json['group_name'] ?? '',
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
