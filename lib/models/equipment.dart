class Equipment {
  final String id;
  final String name;
  final String type;
  final String status;
  final List<String> imageUrls;
  final bool isBlocked;

  Equipment({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.imageUrls,
    required this.isBlocked,
  });

  factory Equipment.fromFirestore(Map<String, dynamic> data, String id) {
    return Equipment(
      id: id,
      name: data['name'] ?? '',
      type: data['type'] ?? '',
      status: data['status'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      isBlocked: data['isBlocked'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'type': type,
      'status': status,
      'imageUrls': imageUrls,
      'isBlocked': isBlocked,
    };
  }
}