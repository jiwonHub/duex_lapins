import 'package:http/http.dart' as http;

import 'package:deux_lapins/features/auth/data/services/kakao_http_client_stub.dart'
if (dart.library.js_interop) 'package:deux_lapins/features/auth/data/services/kakao_http_client_web.dart' as implementation;

http.Client createKakaoHttpClient() =>
    implementation.createKakaoHttpClient();