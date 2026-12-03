import 'package:deux_lapins/features/auth/domain/models/email_signup_details.dart';

class EmailSignupPayloadMapper {
  const EmailSignupPayloadMapper._();

  // Swagger 예시값은 1.0이며 운영 환경의 실제 약관 버전으로 재설정할 수 있습니다.
  static const String agreementVersion = String.fromEnvironment(
    'SIGNUP_AGREEMENT_VERSION',
    defaultValue: '1.0',
  );

  static Map<String, dynamic> toJson(EmailSignupDetails details) {
    return {
      'email': details.email,
      'password': details.password,
      if (details.name != null && details.name!.isNotEmpty)
        'name': details.name,
      if (details.nickname != null && details.nickname!.isNotEmpty)
        'nickname': details.nickname,
      if (details.phone != null && details.phone!.isNotEmpty)
        'phone': details.phone,
      'agreements': [
        _agreement('terms', true),
        _agreement('privacy', true),
        _agreement('age_14_over', true),
        _agreement('marketing_sms', details.marketingSms),
        _agreement('marketing_email', details.marketingEmail),
      ],
    };
  }

  static Map<String, dynamic> _agreement(String type, bool agreed) => {
    'type': type,
    'version': agreementVersion,
    'agreed': agreed,
  };
}