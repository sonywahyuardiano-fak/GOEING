import 'bus_model.dart';
import 'user_model.dart';

class BookingModel {
  final String idBooking;
  final String userId;
  final String busId;
  final int jumlahKursi;
  final double totalPembayaran;
  final DateTime? tanggalPesan;
  final String statusPemesanan;
  final String? nomorKursi;
  final String? refundReason;
  final String? refundChannel;
  final BusModel? bus;
  final UserModel? user;

  BookingModel({
    required this.idBooking,
    required this.userId,
    required this.busId,
    required this.jumlahKursi,
    required this.totalPembayaran,
    this.tanggalPesan,
    this.statusPemesanan = 'Paid',
    this.nomorKursi,
    this.refundReason,
    this.refundChannel,
    this.bus,
    this.user,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      idBooking: json['id_booking']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      busId: json['bus_id']?.toString() ?? '',
      jumlahKursi: int.tryParse(json['jumlah_kursi']?.toString() ?? '1') ?? 1,
      totalPembayaran:
          double.tryParse(json['total_pembayaran']?.toString() ?? '0') ?? 0.0,
      tanggalPesan: json['tanggal_pesan'] != null
          ? DateTime.tryParse(json['tanggal_pesan'].toString())
          : null,
      statusPemesanan: json['status_pemesanan']?.toString() ?? 'Paid',
      nomorKursi: json['nomor_kursi']?.toString(),
      refundReason: json['refund_reason']?.toString(),
      refundChannel: json['refund_channel']?.toString(),
      bus: json['bus'] != null && json['bus'] is Map<String, dynamic>
          ? BusModel.fromJson(json['bus'])
          : null,
      user: json['users'] != null && json['users'] is Map<String, dynamic>
          ? UserModel.fromJson(json['users'])
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'user_id': userId,
      'bus_id': busId,
      'jumlah_kursi': jumlahKursi,
      'total_pembayaran': totalPembayaran,
      'status_pemesanan': statusPemesanan,
    };
    if (includeId && idBooking.isNotEmpty) {
      map['id_booking'] = idBooking;
    }
    if (nomorKursi != null && nomorKursi!.isNotEmpty) {
      map['nomor_kursi'] = nomorKursi;
    }
    if (refundReason != null && refundReason!.isNotEmpty) {
      map['refund_reason'] = refundReason;
    }
    if (refundChannel != null && refundChannel!.isNotEmpty) {
      map['refund_channel'] = refundChannel;
    }
    return map;
  }
}
