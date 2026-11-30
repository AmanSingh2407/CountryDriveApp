import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Environment { dev, staging, prod }

class EnvConfig {
  static Environment environment = Environment.dev;

  static Future<void> init({Environment env = Environment.dev}) async {
    environment = env;
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Fallback to dart-define or default constants when .env is not present
    }
  }

  static String get apiBaseUrl {
    const fromDefine = String.fromEnvironment('API_BASE_URL');
    if (fromDefine.isNotEmpty) return fromDefine;
    return dotenv.env['API_BASE_URL'] ?? 'http://localhost:4000/api/v1';
  }

  static String get razorpayKeyId {
    const fromDefine = String.fromEnvironment('RAZORPAY_KEY_ID');
    if (fromDefine.isNotEmpty) return fromDefine;
    return dotenv.env['RAZORPAY_KEY_ID'] ?? 'rzp_test_countrydrive_default';
  }

  static String get googleMapsApiKey {
    const fromDefine = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
    if (fromDefine.isNotEmpty) return fromDefine;
    return dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
  }

  static bool get useMockRepositories {
    const fromDefine = bool.fromEnvironment('USE_MOCK_REPOSITORIES', defaultValue: false);
    if (fromDefine) return true;
    final envVal = dotenv.env['USE_MOCK_REPOSITORIES'];
    return envVal?.toLowerCase() == 'true';
  }
}
