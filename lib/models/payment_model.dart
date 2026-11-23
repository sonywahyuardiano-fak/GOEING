class PaymentModel {
  final String idPayment;
  final String idBooking;
  final String metodePembayaran;
  final double totalBayar;
  final String? detailPayment;
  final String statusBayar;
  final DateTime? createdAt;

  PaymentModel({
    required this.idPayment,
    required this.idBooking,
    required this.metodePembayaran,
    required this.totalBayar,
    this.detailPayment,
    this.statusBayar = 'Success',
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      idPayment: json['id_payment']?.toString() ?? '',
      idBooking: json['id_booking']?.toString() ?? '',
      metodePembayaran: json['metode_pembayaran']?.toString() ?? '',
      totalBayar: double.tryParse(json['total_bayar']?.toString() ?? '0') ?? 0.0,
      detailPayment: json['detail_payment']?.toString(),
      statusBayar: json['status_bayar']?.toString() ?? 'Success',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'id_booking': idBooking,
      'metode_pembayaran': metodePembayaran,
      'total_bayar': totalBayar,
      'detail_payment': detailPayment ?? '',
      'status_bayar': statusBayar,
    };
    if (includeId && idPayment.isNotEmpty) {
      map['id_payment'] = idPayment;
    }
    return map;
  }
}
