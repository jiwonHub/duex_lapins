import 'package:deux_lapins/features/inquiries/domain/models/product_inquiry.dart';

class ProductInquiryModel {
  const ProductInquiryModel._();

  static ProductInquiry fromApiJson(Map<String, dynamic> json) {
    final rawSecret = json.containsKey('secret')
        ? json['secret']
        : json['isSecret'];

    final isPublic = rawSecret == false ||
        rawSecret == 0 ||
        (rawSecret is String &&
            rawSecret.toLowerCase() == 'false');

    return ProductInquiry(
      id: '${json['id']}',
      title: json['title'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      secret: !isPublic,
      mine: json['mine'] == true,
      question: json['question'] as String?,
      answer: json['answer'] as String?,
    );
  }
}