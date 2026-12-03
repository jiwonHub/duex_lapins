import 'package:deux_lapins/app/app_routes.dart';
import 'package:deux_lapins/core/theme/app_theme.dart';
import 'package:deux_lapins/core/theme/app_typography.dart';
import 'package:deux_lapins/features/store_settings/domain/models/store_settings.dart';
import 'package:deux_lapins/features/store_settings/presentation/viewmodels/store_settings_view_model.dart';
import 'package:deux_lapins/shared/utils/price_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AppFooter extends ConsumerWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(storeSettingsViewModelProvider);
    final settings = state.asData?.value;

    return LayoutBuilder(
      builder: (context, constraints) {
        final mobile = constraints.maxWidth < 760;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            mobile ? 20 : 34,
            mobile ? 30 : 44,
            mobile ? 20 : 34,
            24,
          ),
          decoration: const BoxDecoration(
            color: AppTheme.background,
            border: Border(
              top: BorderSide(
                color: AppTheme.line,
                width: 0.8,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.isLoading)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    '쇼핑몰 운영 정보 확인 중...',
                    style: AppTypography.body(
                      fontSize: 12,
                      color: AppTheme.muted,
                    ),
                  ),
                ),

              if (state.hasError)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(
                        '운영 정보를 불러오지 못했습니다.',
                        style: AppTypography.body(
                          fontSize: 12,
                          color: AppTheme.muted,
                        ),
                      ),
                      _link(
                        '다시 시도',
                            () => ref.invalidate(
                          storeSettingsViewModelProvider,
                        ),
                        showArrow: false,
                      ),
                    ],
                  ),
                ),

              if (mobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _brand(context),
                    const SizedBox(height: 32),
                    _service(context, settings),
                    const SizedBox(height: 32),
                    _delivery(context, settings),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: _brand(context),
                    ),
                    const SizedBox(width: 28),
                    Expanded(
                      flex: 3,
                      child: _service(context, settings),
                    ),
                    const SizedBox(width: 28),
                    Expanded(
                      flex: 3,
                      child: _delivery(context, settings),
                    ),
                  ],
                ),

              SizedBox(height: mobile ? 30 : 40),
              const Divider(height: 1),
              const SizedBox(height: 14),

              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 24,
                runSpacing: 8,
                children: [
                  Text(
                    '© ${DateTime.now().year} DEUX LAPINS',
                    style: AppTypography.label(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppTheme.muted,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _scrollToTop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.text,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 10,
                      ),
                      minimumSize: const Size(44, 44),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 1,
                      ),
                    ),
                    icon: const Icon(
                      Icons.arrow_upward,
                      size: 15,
                    ),
                    label: const Text('BACK TO TOP'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _brand(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DEUX LAPINS',
          style: AppTypography.serif(
            fontSize: 34,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'MODERN HERITAGE',
          style: AppTypography.label(
            fontSize: 10,
            letterSpacing: 2,
            color: AppTheme.muted,
          ),
        ),
        const SizedBox(height: 20),
        _link(
          '브랜드 둘러보기',
              () => context.go(AppRoutePath.brands),
        ),
        _link(
          '저널',
              () => context.go(AppRoutePath.journal),
        ),
      ],
    );
  }

  Widget _service(
      BuildContext context,
      StoreSettings? settings,
      ) {
    final phone = settings?.csPhone?.trim() ?? '';
    final email = settings?.csEmail?.trim() ?? '';
    final hours = settings?.csHours?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading('CLIENT SERVICE'),
        const SizedBox(height: 16),

        if (phone.isNotEmpty) ...[
          SelectableText(
            phone,
            style: AppTypography.body(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
        ],

        if (email.isNotEmpty)
          SelectableText(
            email,
            style: AppTypography.body(
              fontSize: 12,
              color: AppTheme.muted,
            ),
          ),

        if (hours.isNotEmpty)
          Text(
            hours,
            style: AppTypography.body(
              fontSize: 12,
              color: AppTheme.muted,
            ),
          ),

        if (settings != null &&
            phone.isEmpty &&
            email.isEmpty &&
            hours.isEmpty)
          _info('등록된 고객센터 연락처가 없습니다.'),

        const SizedBox(height: 10),

        _link(
          '1:1 문의하기',
              () => context.push(AppRoutePath.inquiries),
        ),
      ],
    );
  }

  Widget _delivery(
      BuildContext context,
      StoreSettings? settings,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading('DELIVERY & RETURNS'),
        const SizedBox(height: 16),

        if (settings != null) ...[
          _info(
            '기본 배송비 '
                '${settings.shippingFee == 0 ? '무료' : formatPrice(settings.shippingFee)}',
          ),

          if (settings.shippingFee > 0 &&
              settings.freeShippingThreshold != null)
            _info(
              '${formatPrice(settings.freeShippingThreshold!)} '
                  '이상 무료배송',
            ),

          const SizedBox(height: 10),

          _link(
            '배송 · 교환 · 반품 안내',
                () => _showDeliveryGuide(
              context,
              settings,
            ),
          ),
        ] else
          _info('배송 정보 확인이 필요합니다.'),
      ],
    );
  }

  Widget _heading(String text) {
    return Text(
      text,
      style: AppTypography.label(
        fontSize: 11,
        letterSpacing: 1.3,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _info(String text) {
    return Text(
      text,
      style: AppTypography.body(
        fontSize: 12,
        height: 1.8,
        color: AppTheme.muted,
      ),
    );
  }

  Widget _link(
      String label,
      VoidCallback onPressed, {
        bool showArrow = true,
      }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.text,
        padding: const EdgeInsets.symmetric(vertical: 8),
        minimumSize: const Size(44, 40),
        alignment: Alignment.centerLeft,
        textStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          if (showArrow) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward,
              size: 14,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _scrollToTop(BuildContext context) async {
    final scrollable = Scrollable.maybeOf(
      context,
      axis: Axis.vertical,
    );

    if (scrollable == null) return;

    final position = scrollable.position;

    if (MediaQuery.of(context).disableAnimations) {
      position.jumpTo(position.minScrollExtent);
      return;
    }

    await position.animateTo(
      position.minScrollExtent,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _showDeliveryGuide(
      BuildContext context,
      StoreSettings settings,
      ) async {
    final carrier = settings.carrier?.trim() ?? '';
    final origin = settings.originAddress?.trim() ?? '';
    final returnAddress = settings.returnAddress?.trim() ?? '';
    final guide = settings.defaultGuide?.trim() ?? '';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.background,
          elevation: 0,
          scrollable: true,
          shape: const RoundedRectangleBorder(),
          title: Text(
            'Delivery & Returns',
            style: AppTypography.serif(
              fontSize: 30,
              fontWeight: FontWeight.w500,
            ),
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _heading('배송 안내'),
                const SizedBox(height: 12),

                _guideRow(
                  '기본 배송비',
                  settings.shippingFee == 0
                      ? '무료'
                      : formatPrice(settings.shippingFee),
                ),

                _guideRow(
                  '무료배송 기준',
                  settings.shippingFee == 0
                      ? '기본 배송비 무료'
                      : settings.freeShippingThreshold == null
                      ? '별도 기준 없음'
                      : '${formatPrice(settings.freeShippingThreshold!)} 이상',
                ),

                _guideRow(
                  '제주 추가 배송비',
                  formatPrice(settings.jejuExtraFee),
                ),
                _guideRow(
                  '도서산간 추가 배송비',
                  formatPrice(settings.islandExtraFee),
                ),

                if (carrier.isNotEmpty)
                  _guideRow(
                    '택배사',
                    carrier.toLowerCase() == 'cj'
                        ? 'CJ대한통운'
                        : carrier,
                  ),

                if (origin.isNotEmpty)
                  _guideRow('출고지', origin),

                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 20),

                _heading('교환 및 반품'),
                const SizedBox(height: 12),

                if (returnAddress.isNotEmpty)
                  _guideRow('반송 주소', returnAddress)
                else
                  _info(
                    '반송 주소는 고객센터에서 확인해주세요.',
                  ),

                if (guide.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _heading('공통 안내'),
                  const SizedBox(height: 8),
                  SelectableText(
                    guide,
                    style: AppTypography.body(
                      fontSize: 13,
                      height: 1.7,
                      color: AppTheme.muted,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  _info(
                    '교환 및 반품에 관한 세부 정책은 '
                        '고객센터에 문의해주세요.',
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(),
              child: const Text('닫기'),
            ),
          ],
        );
      },
    );
  }

  Widget _guideRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppTypography.body(
                fontSize: 12,
                color: AppTheme.muted,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 5,
            child: SelectableText(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.body(
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}