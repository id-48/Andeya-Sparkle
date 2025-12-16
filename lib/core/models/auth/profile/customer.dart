import 'dart:convert';

Customer customerFromJson(String str) => Customer.fromJson(json.decode(str));

String customerToJson(Customer data) => json.encode(data.toJson());

class Customer {
  String id;
  String firstName;
  String lastName;
  String mobileNo;
  String countryCode;
  String? email;
  String? image;
  String createdAt;
  String updatedAt;

  Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.mobileNo,
    required this.countryCode,
    this.email,
    this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json["id"],
    firstName: json["firstName"],
    lastName: json["lastName"],
    mobileNo: json["mobileNo"],
    countryCode: json["countryCode"],
    email: json["email"],
    image: json["image"],
    createdAt: json["createdAt"],
    updatedAt: json["updatedAt"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "firstName": firstName,
    "lastName": lastName,
    "mobileNo": mobileNo,
    "countryCode": countryCode,
    "email": email,
    "image": image,
    "createdAt": createdAt,
    "updatedAt": updatedAt,
  };

  // copyWith method for creating a copy with updated fields
  Customer copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? mobileNo,
    String? countryCode,
    String? email,
    String? image,
    String? createdAt,
    String? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      mobileNo: mobileNo ?? this.mobileNo,
      countryCode: countryCode ?? this.countryCode,
      email: email ?? this.email,
      image: image ?? this.image,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  String get fullName => '$firstName $lastName';
  String get formattedMobileNo => '+$countryCode $mobileNo';
}
