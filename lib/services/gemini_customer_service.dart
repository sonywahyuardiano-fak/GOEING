import 'package:supabase_flutter/supabase_flutter.dart';

class GeminiCustomerService {
  GeminiCustomerService._();

  static final GeminiCustomerService instance = GeminiCustomerService._();

  Future<String> replyTo(List<Map<String, String>> messages) async {
    final response = await Supabase.instance.client.functions.invoke(
      'customer-service',
      body: {'messages': messages},
    );
    final data = response.data;
    if (data is! Map || data['reply'] is! String) {
      throw const FormatException(
        'Respons customer service tidak valid. Silakan coba lagi.',
      );
    }

    final reply = (data['reply'] as String).trim();
    if (reply.isEmpty) {
      throw const FormatException(
        'Customer service belum memberikan jawaban. Silakan coba lagi.',
      );
    }
    return reply;
  }
}
