class BusModel {
  final String idBus;
  final String nomorBus;
  final String asal;
  final String tujuan;
  final String tanggal; // YYYY-MM-DD
  final String waktu; // HH:MM
  final double hargaTiket;
  final String? deskripsiFasilitas;
  final DateTime? createdAt;

  BusModel({
    required this.idBus,
    required this.nomorBus,
    required this.asal,
    required this.tujuan,
    required this.tanggal,
    required this.waktu,
    required this.hargaTiket,
    this.deskripsiFasilitas,
    this.createdAt,
  });

  factory BusModel.fromJson(Map<String, dynamic> json) {
    return BusModel(
      idBus: json['id_bus']?.toString() ?? '',
      nomorBus: json['nomor_bus']?.toString() ?? '',
      asal: json['asal']?.toString() ?? '',
      tujuan: json['tujuan']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      waktu: json['waktu']?.toString() ?? '',
      hargaTiket: double.tryParse(json['harga_tiket']?.toString() ?? '0') ?? 0.0,
      deskripsiFasilitas: json['deskripsi_fasilitas']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'nomor_bus': nomorBus,
      'asal': asal,
      'tujuan': tujuan,
      'tanggal': tanggal,
      'waktu': waktu,
      'harga_tiket': hargaTiket,
      'deskripsi_fasilitas': deskripsiFasilitas ?? '',
    };
    if (includeId && idBus.isNotEmpty) {
      map['id_bus'] = idBus;
    }
    return map;
  }
}
