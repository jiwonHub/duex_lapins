class EmailSignupDetails {
  const EmailSignupDetails({
    required this.email,
    required this.password,
    this.name,
    this.nickname,
    this.phone,
    this.marketingSms = false,
    this.marketingEmail = false,
  });

  final String email;
  final String password;
  final String? name;
  final String? nickname;
  final String? phone;
  final bool marketingSms;
  final bool marketingEmail;
}