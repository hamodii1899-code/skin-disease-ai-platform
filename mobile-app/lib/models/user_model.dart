// models/user_model.dart
class UserModel {
  final String? name;
  final String? email;
  final String? medicalLicense;



  UserModel({required this.name,required this.email,required this.medicalLicense, 
    
   
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'],
      email: json['email'],
      medicalLicense: json['medicalLicense'],
    );
  }

}
