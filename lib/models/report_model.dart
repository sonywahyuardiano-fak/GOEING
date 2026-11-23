class ReportModel {
  final String idReport;
  final DateTime? tanggalCetak;
  final String periodeAwal;
  final String periodeAkhir;
  final String? idPayment;

  ReportModel({
    required this.idReport,
    this.tanggalCetak,
    required this.periodeAwal,
    required this.periodeAkhir,
    this.idPayment,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      idReport: json['id_report']?.toString() ?? '',
      tanggalCetak: json['tanggal_cetak'] != null
          ? DateTime.tryParse(json['tanggal_cetak'].toString())
          : null,
      periodeAwal: json['periode_awal']?.toString() ?? '',
      periodeAkhir: json['periode_akhir']?.toString() ?? '',
      idPayment: json['id_payment']?.toString(),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'periode_awal': periodeAwal,
      'periode_akhir': periodeAkhir,
    };
    if (includeId && idReport.isNotEmpty) {
      map['id_report'] = idReport;
    }
    if (idPayment != null && idPayment!.isNotEmpty) {
      map['id_payment'] = idPayment;
    }
    return map;
  }
}
