class Staff {
  final int staffId;
  final String staffName;
  final String staffPhone;
  final String staffAddress;
  final int staffStatus;
  final int groupId;
  final String createdAt;
  final String updatedAt;

  Staff({
    required this.staffId,
    required this.staffName,
    required this.staffPhone,
    required this.staffAddress,
    required this.staffStatus,
    required this.groupId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      staffId: json['staff_id'],
      staffName: json['staff_name'],
      staffPhone: json['staff_phone'],
      staffAddress: json['staff_address'],
      staffStatus: json['staff_status'],
      groupId: json['group_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
