class UserModel {
  final String idUser;
  final String namaLengkap;
  final String email;
  final String? password;
  final String? nomorHp;
  final String role;
  final DateTime? createdAt;

  UserModel({
    required this.idUser,
    required this.namaLengkap,
    required this.email,
    this.password,
    this.nomorHp,
    this.role = 'user',
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUser: json['id_user']?.toString() ?? '',
      namaLengkap: json['nama_lengkap']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString(),
      nomorHp: json['nomor_hp']?.toString(),
      role: json['role']?.toString() ?? 'user',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'nama_lengkap': namaLengkap,
      'email': email,
      'role': role,
    };
    if (includeId && idUser.isNotEmpty) {
      map['id_user'] = idUser;
    }
    if (password != null) map['password'] = password;
    if (nomorHp != null) map['nomor_hp'] = nomorHp;
    return map;
  }
}
