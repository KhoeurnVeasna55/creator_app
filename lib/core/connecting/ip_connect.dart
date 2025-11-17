// ignore: non_constant_identifier_names
import 'package:flutter_dotenv/flutter_dotenv.dart';

String baseURL = dotenv.get("BASE_URL");
final String serverClientId = dotenv.env['SERVER_CLIENT_ID']!;
