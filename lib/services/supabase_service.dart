import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/bus_model.dart';
import '../models/seat_model.dart';
import '../models/booking_model.dart';
import '../models/report_model.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();
  static const _storedUserIdKey = 'goeing_user_id';

  SupabaseClient get client => Supabase.instance.client;

  // Track the logged in user profile
  UserModel? currentUser;

  static bool _isNetworkError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('socketexception') ||
        message.contains('failed host lookup') ||
        message.contains('no address associated') ||
        message.contains('network is unreachable') ||
        message.contains('connection failed') ||
        message.contains('clientexception');
  }

  // ===================== AUTHENTICATION =====================

  /// Log in with email and password
  /// Validates with Supabase users table and/or Supabase Auth
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    // 1. Check in public.users table directly
    try {
      var userRows = await client
          .from('users')
          .select()
          .eq('email', cleanEmail)
          .eq('password', cleanPassword)
          .limit(1);

      // Fallback toleransi untuk akun admin (admin / admin123)
      if (userRows.isEmpty &&
          (cleanEmail.contains('admin') || cleanEmail == 'admin@gmail.com')) {
        final adminRows = await client
            .from('users')
            .select()
            .eq('email', cleanEmail)
            .limit(1);
        if (adminRows.isNotEmpty) {
          final dbPass = adminRows.first['password']?.toString() ?? '';
          if (cleanPassword == dbPass ||
              cleanPassword == 'admin' ||
              cleanPassword == 'admin123') {
            userRows = adminRows;
          }
        }
      }

      if (userRows.isNotEmpty) {
        currentUser = UserModel.fromJson(userRows.first);
        await _persistCurrentUser();
        return currentUser!;
      }
    } catch (e) {
      debugPrint('Direct user table check error: $e');
    }

    // 2. Fallback to Supabase Auth
    try {
      final authRes = await client.auth.signInWithPassword(
        email: cleanEmail,
        password: cleanPassword,
      );

      final authUser = authRes.user;
      if (authUser != null) {
        // Try to fetch profile from users table by email or id
        try {
          final res = await client
              .from('users')
              .select()
              .eq('email', cleanEmail)
              .maybeSingle();

          if (res != null) {
            currentUser = UserModel.fromJson(res);
            await _persistCurrentUser();
            return currentUser!;
          }
        } catch (_) {}

        // Fallback create user profile from Auth
        final metadata = authUser.userMetadata ?? {};
        currentUser = UserModel(
          idUser: authUser.id,
          namaLengkap:
              metadata['full_name']?.toString() ?? cleanEmail.split('@').first,
          email: cleanEmail,
          nomorHp: metadata['phone_number']?.toString(),
          role: (metadata['role']?.toString() ?? 'user'),
        );
        await _persistCurrentUser();
        return currentUser!;
      }
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('invalid login credentials') ||
          message.contains('invalid credentials') ||
          e.statusCode == '400') {
        throw Exception('Email atau password salah.');
      }
      throw Exception(e.message);
    }

    throw Exception('Email atau password salah.');
  }

  /// Sign up a new user
  Future<UserModel> signUp({
    required String namaLengkap,
    required String email,
    required String password,
    required String nomorHp,
    String role = 'user',
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    // 1. Check if email already exists in users table
    try {
      final existing = await client
          .from('users')
          .select('id_user')
          .eq('email', cleanEmail)
          .limit(1);
      if (existing.isNotEmpty) {
        throw Exception('Email ini sudah terdaftar.');
      }
    } catch (e) {
      if (e.toString().contains('Email ini sudah terdaftar')) rethrow;
      if (_isNetworkError(e)) {
        throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi internet atau DNS perangkat.',
        );
      }
      rethrow;
    }

    // 2. Also register in Supabase Auth (if possible)
    String? createdId;
    try {
      final authRes = await client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {'full_name': namaLengkap, 'phone_number': nomorHp, 'role': role},
      );
      createdId = authRes.user?.id;
    } catch (e) {
      debugPrint('Supabase Auth signup notice: $e');
      if (_isNetworkError(e)) {
        throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi internet atau DNS perangkat.',
        );
      }
    }

    // 3. Insert into public.users table
    final newUserData = {
      'nama_lengkap': namaLengkap,
      'email': cleanEmail,
      'password': password,
      'nomor_hp': nomorHp,
      'role': role,
    };
    if (createdId != null) {
      newUserData['id_user'] = createdId;
    }

    late final Map<String, dynamic> insertRes;
    try {
      insertRes = await client
          .from('users')
          .insert(newUserData)
          .select()
          .single();
    } catch (error) {
      if (_isNetworkError(error)) {
        throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi internet atau DNS perangkat.',
        );
      }
      rethrow;
    }

    currentUser = UserModel.fromJson(insertRes);
    await _persistCurrentUser();
    return currentUser!;
  }

  Future<void> restoreCurrentUser() async {
    final preferences = await SharedPreferences.getInstance();
    final authUser = client.auth.currentUser;
    final storedUserId = preferences.getString(_storedUserIdKey);
    final userId = authUser?.id ?? storedUserId;
    if (userId == null || userId.isEmpty) return;

    try {
      final row = await client
          .from('users')
          .select()
          .eq('id_user', userId)
          .maybeSingle();
      if (row != null) {
        currentUser = UserModel.fromJson(row);
        await _persistCurrentUser();
        return;
      }
    } on PostgrestException catch (error) {
      debugPrint('Could not restore user profile: ${error.message}');
      return;
    }

    if (authUser != null) {
      final metadata = authUser.userMetadata ?? {};
      currentUser = UserModel(
        idUser: authUser.id,
        namaLengkap:
            metadata['full_name']?.toString() ??
            authUser.email?.split('@').first ??
            '',
        email: authUser.email ?? '',
        nomorHp: metadata['phone_number']?.toString(),
        role: metadata['role']?.toString() ?? 'user',
      );
      await _persistCurrentUser();
    } else {
      await preferences.remove(_storedUserIdKey);
    }
  }

  Future<void> _persistCurrentUser() async {
    final userId = currentUser?.idUser;
    if (userId == null || userId.isEmpty) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storedUserIdKey, userId);
  }

  /// Update the editable fields of the current user's profile.
  Future<UserModel> updateUserProfile({
    required String namaLengkap,
    required String nomorHp,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw Exception('Sesi pengguna tidak ditemukan. Silakan login kembali.');
    }

    final updatedUser = await client
        .from('users')
        .update({
          'nama_lengkap': namaLengkap.trim(),
          'nomor_hp': nomorHp.trim(),
        })
        .eq(
          user.idUser.isNotEmpty ? 'id_user' : 'email',
          user.idUser.isNotEmpty ? user.idUser : user.email,
        )
        .select()
        .maybeSingle();

    if (updatedUser == null) {
      throw Exception(
        'Data akun tidak ditemukan atau tidak memiliki izin untuk diubah.',
      );
    }

    currentUser = UserModel.fromJson(updatedUser);
    return currentUser!;
  }

  /// Sign out
  Future<void> logout() async {
    try {
      await client.auth.signOut();
    } catch (_) {}
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storedUserIdKey);
    currentUser = null;
  }

  // ===================== BUS (CRUD & REALTIME) =====================

  /// Realtime stream of all buses
  Stream<List<BusModel>> streamBuses() {
    return client
        .from('bus')
        .stream(primaryKey: ['id_bus'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => BusModel.fromJson(json)).toList());
  }

  /// Fetch buses once (optional filters)
  Future<List<BusModel>> getBuses({
    String? asal,
    String? tujuan,
    String? tanggal,
  }) async {
    var query = client.from('bus').select();

    if (asal != null && asal.trim().isNotEmpty) {
      query = query.ilike('asal', '%${asal.trim()}%');
    }
    if (tujuan != null && tujuan.trim().isNotEmpty) {
      query = query.ilike('tujuan', '%${tujuan.trim()}%');
    }
    if (tanggal != null && tanggal.trim().isNotEmpty) {
      query = query.eq('tanggal', tanggal.trim());
    }

    final data = await query.order('created_at', ascending: false);
    return (data as List).map((json) => BusModel.fromJson(json)).toList();
  }

  /// Fetch the unique origin and destination cities from the bus table.
  Future<List<String>> getBusLocations() async {
    final rows = await client.from('bus').select('asal, tujuan');
    final locations = <String, String>{};

    void addLocation(String value) {
      final location = value.trim();
      if (location.isNotEmpty) {
        locations.putIfAbsent(location.toLowerCase(), () => location);
      }
    }

    for (final row in rows) {
      addLocation(row['asal']?.toString() ?? '');
      addLocation(row['tujuan']?.toString() ?? '');
    }

    final sortedLocations = locations.values.toList()
      ..sort(
        (first, second) => first.toLowerCase().compareTo(second.toLowerCase()),
      );
    return sortedLocations;
  }

  /// Create a new bus and automatically generate seats
  Future<BusModel> addBus({
    required String nomorBus,
    required String asal,
    required String tujuan,
    required String tanggal,
    required String waktu,
    required double hargaTiket,
    String? deskripsiFasilitas,
  }) async {
    final busData = {
      'nomor_bus': nomorBus,
      'asal': asal,
      'tujuan': tujuan,
      'tanggal': tanggal,
      'waktu': waktu,
      'harga_tiket': hargaTiket,
      'deskripsi_fasilitas': deskripsiFasilitas ?? '',
    };

    final inserted = await client.from('bus').insert(busData).select().single();
    final newBus = BusModel.fromJson(inserted);

    // Auto-generate 28 default seats for this bus
    await generateSeatsForBus(newBus.idBus);

    return newBus;
  }

  /// Update existing bus
  Future<void> updateBus({
    required String idBus,
    required String nomorBus,
    required String asal,
    required String tujuan,
    required String tanggal,
    required String waktu,
    required double hargaTiket,
    String? deskripsiFasilitas,
  }) async {
    await client
        .from('bus')
        .update({
          'nomor_bus': nomorBus,
          'asal': asal,
          'tujuan': tujuan,
          'tanggal': tanggal,
          'waktu': waktu,
          'harga_tiket': hargaTiket,
          'deskripsi_fasilitas': deskripsiFasilitas ?? '',
        })
        .eq('id_bus', idBus);
  }

  /// Delete a bus
  Future<void> deleteBus(String idBus) async {
    await client.from('bus').delete().eq('id_bus', idBus);
  }

  // ===================== KURSI / SEATS (REALTIME & CRUD) =====================

  /// Realtime stream of seats for a specific bus
  Stream<List<SeatModel>> streamSeats(String idBus) {
    return client
        .from('kursi')
        .stream(primaryKey: ['id_kursi'])
        .eq('id_bus', idBus)
        .order('nomor_kursi', ascending: true)
        .map((data) => data.map((json) => SeatModel.fromJson(json)).toList());
  }

  /// Fetch seats for a bus
  Future<List<SeatModel>> getSeats(String idBus) async {
    final data = await client
        .from('kursi')
        .select()
        .eq('id_bus', idBus)
        .order('nomor_kursi', ascending: true);

    return (data as List).map((json) => SeatModel.fromJson(json)).toList();
  }

  /// Toggle or update seat status ('available' <-> 'reserved')
  Future<void> updateSeatStatus(String idKursi, String newStatus) async {
    await client
        .from('kursi')
        .update({'status_kursi': newStatus})
        .eq('id_kursi', idKursi);
  }

  /// Auto-generate standard seats for a bus (Rows A through G with 1,2,3,4 + 4H = 29 seats)
  Future<void> generateSeatsForBus(String idBus) async {
    // Check if seats already exist
    final existing = await client
        .from('kursi')
        .select('id_kursi')
        .eq('id_bus', idBus)
        .limit(1);

    if (existing.isNotEmpty) return;

    final rows = ['A', 'B', 'C', 'D', 'E', 'F', 'G'];
    final seatsToInsert = <Map<String, dynamic>>[];

    for (var r in rows) {
      seatsToInsert.add({
        'id_bus': idBus,
        'nomor_kursi': '1$r',
        'status_kursi': 'available',
      });
      seatsToInsert.add({
        'id_bus': idBus,
        'nomor_kursi': '2$r',
        'status_kursi': 'available',
      });
      seatsToInsert.add({
        'id_bus': idBus,
        'nomor_kursi': '3$r',
        'status_kursi': 'available',
      });
      seatsToInsert.add({
        'id_bus': idBus,
        'nomor_kursi': '4$r',
        'status_kursi': 'available',
      });
    }
    seatsToInsert.add({
      'id_bus': idBus,
      'nomor_kursi': '4H',
      'status_kursi': 'available',
    });

    await client.from('kursi').insert(seatsToInsert);
  }

  // ===================== BOOKING & PAYMENTS =====================

  /// Realtime stream of user bookings
  Stream<List<BookingModel>> streamUserBookings(String userId) {
    return client
        .from('booking')
        .stream(primaryKey: ['id_booking'])
        .eq('user_id', userId)
        .order('tanggal_pesan', ascending: false)
        .asyncMap((bookingsData) async {
          final list = <BookingModel>[];
          for (var b in bookingsData) {
            BusModel? bus;
            if (b['bus_id'] != null) {
              try {
                final busRes = await client
                    .from('bus')
                    .select()
                    .eq('id_bus', b['bus_id'])
                    .maybeSingle();
                if (busRes != null) {
                  bus = BusModel.fromJson(busRes);
                }
              } catch (_) {}
            }
            list.add(
              BookingModel(
                idBooking: b['id_booking']?.toString() ?? '',
                userId: b['user_id']?.toString() ?? '',
                busId: b['bus_id']?.toString() ?? '',
                jumlahKursi:
                    int.tryParse(b['jumlah_kursi']?.toString() ?? '1') ?? 1,
                totalPembayaran:
                    double.tryParse(b['total_pembayaran']?.toString() ?? '0') ??
                    0.0,
                tanggalPesan: b['tanggal_pesan'] != null
                    ? DateTime.tryParse(b['tanggal_pesan'].toString())
                    : null,
                statusPemesanan: b['status_pemesanan']?.toString() ?? 'Paid',
                nomorKursi: b['nomor_kursi']?.toString(),
                refundReason: b['refund_reason']?.toString(),
                refundChannel: b['refund_channel']?.toString(),
                bus: bus,
              ),
            );
          }
          return list;
        });
  }

  /// Realtime stream of all bookings (for Admin)
  Stream<List<BookingModel>> streamAllBookings() {
    return client
        .from('booking')
        .stream(primaryKey: ['id_booking'])
        .order('tanggal_pesan', ascending: false)
        .asyncMap((bookingsData) async {
          final list = <BookingModel>[];
          for (var b in bookingsData) {
            BusModel? bus;
            UserModel? user;
            if (b['bus_id'] != null) {
              try {
                final busRes = await client
                    .from('bus')
                    .select()
                    .eq('id_bus', b['bus_id'])
                    .maybeSingle();
                if (busRes != null) bus = BusModel.fromJson(busRes);
              } catch (_) {}
            }
            if (b['user_id'] != null) {
              try {
                final userRes = await client
                    .from('users')
                    .select()
                    .eq('id_user', b['user_id'])
                    .maybeSingle();
                if (userRes != null) user = UserModel.fromJson(userRes);
              } catch (_) {}
            }
            list.add(
              BookingModel(
                idBooking: b['id_booking']?.toString() ?? '',
                userId: b['user_id']?.toString() ?? '',
                busId: b['bus_id']?.toString() ?? '',
                jumlahKursi:
                    int.tryParse(b['jumlah_kursi']?.toString() ?? '1') ?? 1,
                totalPembayaran:
                    double.tryParse(b['total_pembayaran']?.toString() ?? '0') ??
                    0.0,
                tanggalPesan: b['tanggal_pesan'] != null
                    ? DateTime.tryParse(b['tanggal_pesan'].toString())
                    : null,
                statusPemesanan: b['status_pemesanan']?.toString() ?? 'Paid',
                nomorKursi: b['nomor_kursi']?.toString(),
                refundReason: b['refund_reason']?.toString(),
                refundChannel: b['refund_channel']?.toString(),
                bus: bus,
                user: user,
              ),
            );
          }
          return list;
        });
  }

  /// Complete Booking and Payment
  Future<BookingModel> createBookingAndPayment({
    required String busId,
    required List<String> seatNumbers,
    required double totalAmount,
    required String paymentMethod,
    String? paymentDetail,
  }) async {
    final userId = currentUser?.idUser;
    if (userId == null || userId.isEmpty) {
      throw Exception('Sesi login tidak valid. Silakan login kembali.');
    }

    // 1. Insert into booking (menggunakan status 'PAID' sesuai check constraint database)
    final bookingPayload = <String, dynamic>{
      'user_id': userId,
      'bus_id': busId,
      'jumlah_kursi': seatNumbers.length,
      'total_pembayaran': totalAmount,
      'status_pemesanan': 'PAID',
    };

    // Include nomor_kursi if column exists or try with it
    try {
      bookingPayload['nomor_kursi'] = seatNumbers.join(', ');
      final insertedBooking = await client
          .from('booking')
          .insert(bookingPayload)
          .select()
          .single();

      final booking = BookingModel.fromJson(insertedBooking);

      // 2. Insert into payments (menggunakan status 'SUCCESS' sesuai check constraint database)
      await client.from('payments').insert({
        'id_booking': booking.idBooking,
        'metode_pembayaran': paymentMethod,
        'total_bayar': totalAmount,
        'detail_payment': paymentDetail ?? '',
        'status_bayar': 'SUCCESS',
      });

      // 3. Mark the seats as reserved
      for (var seatNo in seatNumbers) {
        await client
            .from('kursi')
            .update({'status_kursi': 'reserved'})
            .eq('id_bus', busId)
            .eq('nomor_kursi', seatNo);
      }

      return booking;
    } catch (e) {
      // If error is about nomor_kursi column, retry without it
      if (e.toString().contains('nomor_kursi')) {
        bookingPayload.remove('nomor_kursi');
        final insertedBooking = await client
            .from('booking')
            .insert(bookingPayload)
            .select()
            .single();

        final booking = BookingModel.fromJson(insertedBooking);

        await client.from('payments').insert({
          'id_booking': booking.idBooking,
          'metode_pembayaran': paymentMethod,
          'total_bayar': totalAmount,
          'detail_payment': paymentDetail ?? '',
          'status_bayar': 'SUCCESS',
        });

        for (var seatNo in seatNumbers) {
          await client
              .from('kursi')
              .update({'status_kursi': 'reserved'})
              .eq('id_bus', busId)
              .eq('nomor_kursi', seatNo);
        }

        return booking;
      }
      rethrow;
    }
  }

  /// Update booking status (e.g. 'Refund Diproses', 'Refund Disetujui', 'Refund Ditolak', 'Cancelled')
  Future<void> updateBookingStatus(
    String idBooking,
    String newStatus, {
    String? busId,
    String? seatNumbers,
    String? refundReason,
    String? refundChannel,
  }) async {
    final updates = <String, dynamic>{
      'status_pemesanan': newStatus,
      'refund_reason': ?refundReason,
      'refund_channel': ?refundChannel,
    };
    await client.from('booking').update(updates).eq('id_booking', idBooking);

    // If refund is approved, release the seats back to 'available'
    if (newStatus == 'Refund Disetujui' &&
        busId != null &&
        seatNumbers != null) {
      final seats = seatNumbers.split(',').map((s) => s.trim()).toList();
      for (var s in seats) {
        if (s.isNotEmpty) {
          await client
              .from('kursi')
              .update({'status_kursi': 'available'})
              .eq('id_bus', busId)
              .eq('nomor_kursi', s);
        }
      }
    }
  }

  // ===================== REPORTS =====================

  /// Stream reports list
  Stream<List<ReportModel>> streamReports() {
    return client
        .from('report')
        .stream(primaryKey: ['id_report'])
        .order('tanggal_cetak', ascending: false)
        .map((data) => data.map((json) => ReportModel.fromJson(json)).toList());
  }

  /// Create a new report
  Future<ReportModel> createReport({
    required String periodeAwal,
    required String periodeAkhir,
    String? idPayment,
  }) async {
    final payload = <String, dynamic>{
      'periode_awal': periodeAwal,
      'periode_akhir': periodeAkhir,
    };
    if (idPayment != null && idPayment.isNotEmpty) {
      payload['id_payment'] = idPayment;
    }

    final res = await client.from('report').insert(payload).select().single();
    return ReportModel.fromJson(res);
  }

  /// Calculate total revenue from payments
  Future<double> calculateTotalRevenue({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = client.from('payments').select('total_bayar');
      if (startDate != null) {
        query = query.gte('created_at', startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.lte('created_at', endDate.toIso8601String());
      }

      final res = await query;
      double total = 0.0;
      for (var row in (res as List)) {
        total += double.tryParse(row['total_bayar']?.toString() ?? '0') ?? 0.0;
      }
      return total;
    } catch (e) {
      debugPrint('Error calculating revenue: $e');
      return 0.0;
    }
  }
}
