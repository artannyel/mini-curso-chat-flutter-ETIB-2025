class User {
  late String name;
  late String email;

  User({required this.name, required this.email});

  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email};
  }

  User.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    email = json['email'];
  }
}
