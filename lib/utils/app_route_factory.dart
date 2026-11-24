import 'package:flutter/material.dart';

import '../features/admin/screen/admin_account_screen.dart';
import '../features/admin/screen/admin_add_edit_bus_screen.dart';
import '../features/admin/screen/admin_bus_detail.dart' as admin_bus;
import '../features/admin/screen/admin_bus_list_screen.dart';
import '../features/admin/screen/admin_home_screen.dart';
import '../features/admin/screen/admin_refund_approval_screen.dart';
import '../features/admin/screen/admin_refund_success_screen.dart';
import '../features/admin/screen/admin_reports_screen.dart';
import '../features/admin/screen/admin_seat_layout_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/snk_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/welcome_screen.dart';
import '../features/home/screens/account_screen.dart';
import '../features/home/screens/booking_success_screen.dart';
import '../features/home/screens/bus_detail_screen.dart' as home_bus;
import '../features/home/screens/choose_seat_screen.dart';
import '../features/home/screens/complete_booking_screen.dart';
import '../features/home/screens/customer_service_screen.dart';
import '../features/home/screens/detail_payment_screen.dart';
import '../features/home/screens/history_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/home/screens/payment_screen.dart';
import '../features/home/screens/refund_screen.dart';
import '../features/home/screens/refund_success_screen.dart';
import '../features/home/screens/search_result_screen.dart';
import '../features/home/screens/ticket_detail_screen.dart';
import '../models/booking_model.dart';
import '../models/bus_model.dart';
import 'app_routes.dart';

Route<dynamic>? buildAppRoute(RouteSettings settings) {
  final name = settings.name;
  final args = _arguments(settings.arguments);
  WidgetBuilder? builder;

  switch (name) {
    case AppRoutes.splash:
      builder = (_) => const SplashScreen();
    case AppRoutes.welcome:
      builder = (_) => const WelcomeScreen();
    case AppRoutes.terms:
      builder = (_) => const SnkScreen();
    case AppRoutes.login:
      builder = (_) => const LoginScreen();
    case AppRoutes.signup:
      builder = (_) => const SignupScreen();
    case AppRoutes.home:
      builder = (_) => const HomeScreen();
    case AppRoutes.history:
      builder = (_) => const HistoryScreen();
    case AppRoutes.account:
      builder = (_) => const AccountScreen();
    case AppRoutes.customerService:
      builder = (_) => const CustomerServiceScreen();
    case AppRoutes.searchResults:
      builder = (_) => SearchResultScreen(
        initialFrom: args['initialFrom'] as String?,
        initialTo: args['initialTo'] as String?,
        initialDate: args['initialDate'] as String?,
        passengers: _intArgument(args, 'passengers', 2),
      );
    case AppRoutes.busDetail:
      builder = (_) => home_bus.BusDetailScreen(
        bus: _bus(args),
        passengers: _intArgument(args, 'passengers', 2),
      );
    case AppRoutes.chooseSeat:
      builder = (_) => ChooseSeatScreen(
        bus: _bus(args),
        passengersCount: _intArgument(args, 'passengersCount', 2),
      );
    case AppRoutes.completeBooking:
      builder = (_) => CompleteBookingScreen(
        bus: _bus(args),
        selectedSeats: _stringList(args['selectedSeats']),
      );
    case AppRoutes.payment:
      builder = (_) => PaymentScreen(
        bus: _bus(args),
        selectedSeats: _stringList(args['selectedSeats']),
        totalAmount: _doubleArgument(args, 'totalAmount', 200000),
      );
    case AppRoutes.detailPayment:
      builder = (_) => DetailPaymentScreen(
        bus: _bus(args),
        selectedSeats: _stringList(args['selectedSeats']),
        totalAmount: _doubleArgument(args, 'totalAmount', 200000),
        paymentMethod: args['paymentMethod'] as String? ?? 'Credit Card',
      );
    case AppRoutes.bookingSuccess:
      builder = (_) => const BookingSuccessScreen();
    case AppRoutes.ticketDetail:
      builder = (_) => TicketDetailScreen(booking: _booking(args));
    case AppRoutes.refund:
      builder = (_) => RefundScreen(booking: _booking(args));
    case AppRoutes.refundSuccess:
      builder = (_) => const RefundSuccessScreen();
    case AppRoutes.adminHome:
      builder = (_) => const AdminHomeScreen();
    case AppRoutes.adminBusList:
      builder = (_) => const AdminBusListScreen();
    case AppRoutes.adminAccount:
      builder = (_) => const AdminAccountScreen();
    case AppRoutes.adminAddEditBus:
      builder = (_) => AdminAddEditBusScreen(bus: _bus(args));
    case AppRoutes.adminBusDetail:
      builder = (_) => admin_bus.BusDetailScreen(bus: _bus(args));
    case AppRoutes.adminSeatLayout:
      builder = (_) => AdminSeatLayoutScreen(bus: _bus(args));
    case AppRoutes.adminRefundApproval:
      builder = (_) => const AdminRefundApprovalScreen();
    case AppRoutes.adminRefundSuccess:
      builder = (_) => const AdminRefundSuccessScreen();
    case AppRoutes.adminReports:
      builder = (_) => const AdminReportsScreen();
  }

  if (builder == null) return null;
  return MaterialPageRoute<void>(settings: settings, builder: builder);
}

Map<String, dynamic> _arguments(Object? arguments) {
  if (arguments is Map) {
    return arguments.map((key, value) => MapEntry(key.toString(), value));
  }
  return <String, dynamic>{};
}

BusModel? _bus(Map<String, dynamic> arguments) {
  final value = arguments['bus'];
  if (value is Map) {
    return BusModel.fromJson(_arguments(value));
  }
  return null;
}

BookingModel? _booking(Map<String, dynamic> arguments) {
  final value = arguments['booking'];
  if (value is Map) {
    return BookingModel.fromJson(_arguments(value));
  }
  return null;
}

int _intArgument(Map<String, dynamic> arguments, String key, int fallback) {
  final value = arguments[key];
  return value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
}

double _doubleArgument(
  Map<String, dynamic> arguments,
  String key,
  double fallback,
) {
  final value = arguments[key];
  return value is num
      ? value.toDouble()
      : double.tryParse('$value') ?? fallback;
}

List<String> _stringList(Object? value) {
  return value is List
      ? value.map((item) => item.toString()).toList()
      : const [];
}
