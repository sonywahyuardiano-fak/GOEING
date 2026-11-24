import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../models/bus_model.dart';

class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const terms = '/terms';
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/home';
  static const history = '/history';
  static const account = '/account';
  static const customerService = '/customer-service';
  static const searchResults = '/search-results';
  static const busDetail = '/bus-detail';
  static const chooseSeat = '/choose-seat';
  static const completeBooking = '/complete-booking';
  static const payment = '/payment';
  static const detailPayment = '/detail-payment';
  static const bookingSuccess = '/booking-success';
  static const ticketDetail = '/ticket-detail';
  static const refund = '/refund';
  static const refundSuccess = '/refund-success';
  static const adminHome = '/admin-home';
  static const adminBusList = '/admin-bus-list';
  static const adminAccount = '/admin-account';
  static const adminAddEditBus = '/admin-add-edit-bus';
  static const adminBusDetail = '/admin-bus-detail';
  static const adminSeatLayout = '/admin-seat-layout';
  static const adminRefundApproval = '/admin-refund-approval';
  static const adminRefundSuccess = '/admin-refund-success';
  static const adminReports = '/admin-reports';
}

class AppPageRoute<T> extends MaterialPageRoute<T> {
  AppPageRoute({
    required String name,
    Object? arguments,
    required super.builder,
  }) : super(
         settings: RouteSettings(name: name, arguments: arguments),
       );
}

void navigateBack(BuildContext context, {required String fallbackRoute}) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    navigator.pushReplacementNamed(fallbackRoute);
  }
}

Map<String, dynamic> busRouteData(BusModel? bus) {
  return bus == null ? <String, dynamic>{} : {'bus': bus.toJson()};
}

Map<String, dynamic> bookingRouteData(BookingModel? booking) {
  if (booking == null) return <String, dynamic>{};
  return {
    'booking': {
      ...booking.toJson(),
      if (booking.tanggalPesan != null)
        'tanggal_pesan': booking.tanggalPesan!.toIso8601String(),
      if (booking.bus != null) 'bus': booking.bus!.toJson(),
      if (booking.user != null)
        'users': {
          'id_user': booking.user!.idUser,
          'nama_lengkap': booking.user!.namaLengkap,
          'email': booking.user!.email,
          'nomor_hp': booking.user!.nomorHp,
          'role': booking.user!.role,
        },
    },
  };
}
