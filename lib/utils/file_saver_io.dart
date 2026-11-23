import 'dart:io';

Future<String> saveReportToDevice(String fileName, String content) async {
  try {
    final userProfile = Platform.environment['USERPROFILE'] ?? '.';
    final downloadDir = Directory('$userProfile/Downloads');
    final targetDir = await downloadDir.exists() ? downloadDir : Directory.current;

    final file = File('${targetDir.path}/$fileName');
    await file.writeAsString(content);
    return 'Laporan berhasil disimpan ke perangkat: ${file.path}';
  } catch (e) {
    final file = File(fileName);
    await file.writeAsString(content);
    return 'Laporan berhasil disimpan ke: ${file.path}';
  }
}
