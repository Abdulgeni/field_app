import 'package:field_app/data/speech/speech_gateway.dart';
import 'package:field_app/data/speech/speech_to_text_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const bool _dictationEnabled = bool.fromEnvironment(
  'DICTATION',
  defaultValue: true,
);

final Provider<bool> dictationEnabledProvider = Provider<bool>(
  (Ref ref) => _dictationEnabled,
);

final Provider<SpeechGateway> speechGatewayProvider = Provider<SpeechGateway>(
  (Ref ref) => SpeechToTextGateway(),
);
