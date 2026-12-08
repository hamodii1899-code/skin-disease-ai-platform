
class PostModel {
  final String? id;
  final String? username;
  final String? description;
  final String? image;
  final String? disease;
  final String? aiDesc;
  final bool isBloody;

  PostModel({
    this.id,
    this.username,
    this.description,
    this.image,
    this.disease,
    this.aiDesc,
    required this.isBloody,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final diseaseObj = json['disease'];

    return PostModel(
      id: json['_id']?.toString() ?? json['postId']?.toString(),
      username: json['userName']?.toString(),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      disease: diseaseObj?['name']?.toString(),
      aiDesc: diseaseObj?['description']?.toString(),
      isBloody: json['isBloody'] == true,
    );
  }

  /// ✅ URL SAFE FOR EMULATOR
  String get fixedImage {
    if (image == null || image!.isEmpty) return '';

    // إذا كان URL كامل
    if (image!.startsWith('http')) {
      return image!.replaceFirst(
        'http://localhost:5000',
        'http://192.168.43.220:5000',
      );
    }

    // إذا كان path نسبي
    return 'http://192.168.43.220:5000$image';
  }
}
