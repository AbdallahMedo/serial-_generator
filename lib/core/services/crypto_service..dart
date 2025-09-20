import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;

class CryptoService {
  static final _key = encrypt.Key.fromUtf8('12345678901234567890123456789012'); // 32 chars
  static final _iv = encrypt.IV.fromUtf8('1234567890123456'); // 16 chars
  static final _encrypter = encrypt.Encrypter(encrypt.AES(_key));

  static String encryptText(String text) {
    final encrypted = _encrypter.encrypt(text, iv: _iv);
    return base64Encode(encrypted.bytes);
  }

  static String decryptText(String base64Text) {
    final bytes = base64Decode(base64Text);
    final encrypted = encrypt.Encrypted(bytes);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }
}
