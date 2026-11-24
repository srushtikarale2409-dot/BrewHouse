export 'api_config_web.dart'
    if (dart.library.io) 'api_config_io.dart';





/*
    api_config.dart acts like a switch:

                     api_config.dart
                       │
             ┌─────────┴─────────┐
             │                   │
        Web platform        IO platform
             │                   │
             ▼                   ▼
   api_config_web.dart   api_config_io.dart

*/