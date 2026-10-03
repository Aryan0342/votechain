import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/constants/env_config.dart';
import 'core/network/network_logging_interceptor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Month names and AM/PM for every supported language (English and Urdu).
  await initializeDateFormatting();
  NetworkDebugLogger.logStartupConfig();
  debugPrint('[VoteChain] API base URL: ${EnvConfig.apiBaseUrl}');
  runApp(const ProviderScope(child: VoteChainApp()));
}
