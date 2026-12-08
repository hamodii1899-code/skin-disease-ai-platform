// models/disease_model.dart

class DiseaseModel {
  final String id;
  final String name;
  final String description;
  final List<String> symptoms;
  final String treatment;
  final List<String> images;

  DiseaseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.symptoms,
    required this.treatment,
    required this.images,
  });

  factory DiseaseModel.fromJson(Map<String, dynamic> json) {
    return DiseaseModel(
      id: json['_id'],
      name: json['name'],
      description: json['description'],
      symptoms: List<String>.from(json['symptoms']),
      treatment: json['treatment'] ?? '',
      images: List<String>.from(json['images']),
    );
  }
}
