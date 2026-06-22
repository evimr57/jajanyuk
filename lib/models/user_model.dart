class UserModel {
  int? id;
  String nama;
  String email;
  String password;
  String? foto;

  UserModel({
    this.id,
    required this.nama,
    required this.email,
    required this.password,
    this.foto,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'password': password,
      'foto': foto,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nama: map['nama'],
      email: map['email'],
      password: map['password'],
      foto: map['foto'],
    );
  }
}
