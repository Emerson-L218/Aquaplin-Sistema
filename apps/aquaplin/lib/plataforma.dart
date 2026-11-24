import 'package:flutter/foundation.dart';

/// Verdadeiro no programa de computador (Windows; Linux só em desenvolvimento).
bool get ehDesktop =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS);
