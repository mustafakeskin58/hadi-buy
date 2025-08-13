import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

Future<void> sendPasswordMail(String toMail, String password) async {
  String username = 'kesmus35@gmail.com';
  String appPassword = 'bolc rtiu fkck dgtw'; // Google'dan aldığın uygulama şifresi

  final smtpServer = gmail(username, appPassword);

  final message = Message()
    ..from = Address(username, 'Uygulama Adı')
    ..recipients.add(toMail)
    ..subject = 'Hesap Şifreniz'
    ..text = 'Merhaba, kayıt olduğunuz sistemde şifreniz: $password';

  try {
    final sendReport = await send(message, smtpServer);
    print('Mail gönderildi: ' + sendReport.toString());
  } catch (e) {
    print('Mail gönderilemedi: $e');
  }
}
