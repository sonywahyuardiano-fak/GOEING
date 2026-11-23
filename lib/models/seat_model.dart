class SeatModel {
  final String idKursi;
  final String idBus;
  final String nomorKursi;
  final String statusKursi; // 'available', 'reserved', 'selected'
  final DateTime? createdAt;

  SeatModel({
    required this.idKursi,
    required this.idBus,
    required this.nomorKursi,
    this.statusKursi = 'available',
    this.createdAt,
  });

  bool get isAvailable => statusKursi.toLowerCase() == 'available' || statusKursi.toLowerCase() == 'tersedia';
  bool get isReserved => statusKursi.toLowerCase() == 'reserved' || statusKursi.toLowerCase() == 'terisi';

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      idKursi: json['id_kursi']?.toString() ?? '',
      idBus: json['id_bus']?.toString() ?? '',
      nomorKursi: json['nomor_kursi']?.toString() ?? '',
      statusKursi: json['status_kursi']?.toString() ?? 'available',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'id_bus': idBus,
      'nomor_kursi': nomorKursi,
      'status_kursi': statusKursi,
    };
    if (includeId && idKursi.isNotEmpty) {
      map['id_kursi'] = idKursi;
    }
    return map;
  }
}
