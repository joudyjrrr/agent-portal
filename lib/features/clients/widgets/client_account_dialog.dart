import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_labels.dart';
import '../data/client_account_repository.dart';
import '../models/client_account_details.dart';

const Color _tileBgDark = Color(0xFF0A0E1B);
const Color _balanceAccent = Color(0xFF38BDF8);
const Color _bonusAccent = Color(0xFFA78BFA);
const Color _dateAccent = Color(0xFFFBBF24);
const Color _commissionAccent = Color(0xFF22C55E);
const Color _commissionValue = Color(0xFF4ADE80);
const Color _labelColor = Color(0xFFB0B8C8);
const Color _verifiedColor = Color(0xFF86EFAC);
const Color _verifiedBg = Color(0x1A22C55E);
const Color _unverifiedColor = Color(0xFFFCA5A5);
const Color _unverifiedBg = Color(0x1AEF4444);
const Color _statusGreen = Color(0xFF86EFAC);
const Color _statusGreenBg = Color(0x1A22C55E);

Future<void> showClientAccountDialog(
  BuildContext context, {
  required int clientId,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (context) => ClientAccountDialog(clientId: clientId),
  );
}

class ClientAccountDialog extends StatefulWidget {
  const ClientAccountDialog({super.key, required this.clientId});

  final int clientId;

  @override
  State<ClientAccountDialog> createState() => _ClientAccountDialogState();
}

class _ClientAccountDialogState extends State<ClientAccountDialog> {
  final _repository = ClientAccountRepository();
  late Future<ClientAccountDetails> _future = _repository.fetch(widget.clientId);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Container(
          constraints: BoxConstraints(maxWidth: 420.w, maxHeight: 640.h),
          decoration: appCardDecoration().copyWith(
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: FutureBuilder<ClientAccountDetails>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.teal),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: _CloseButton(onTap: () => Navigator.pop(context)),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        snapshot.error is ClientAccountException
                            ? (snapshot.error as ClientAccountException).message
                            : AppStrings.loadClientAccountError,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.7),
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _future = _repository.fetch(widget.clientId);
                          });
                        },
                        child: Text(AppStrings.retry),
                      ),
                    ],
                  ),
                );
              }

              return _ClientAccountContent(details: snapshot.data!);
            },
          ),
        ),
      ),
    );
  }
}

class _ClientAccountContent extends StatelessWidget {
  const _ClientAccountContent({required this.details});

  final ClientAccountDetails details;

  @override
  Widget build(BuildContext context) {
    final client = details.client;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 14.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    details.displayName,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _CloseButton(onTap: () => Navigator.pop(context)),
              ],
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _CardBadge(
                  label: client.kycApproved
                      ? AppStrings.verifiedBadge
                      : AppStrings.unverifiedBadge,
                  color: client.kycApproved
                      ? _verifiedColor
                      : _unverifiedColor,
                  background: client.kycApproved
                      ? _verifiedBg
                      : _unverifiedBg,
                ),
                _CardBadge(
                  label: client.isReferred
                      ? AppStrings.referralBadge
                      : AppStrings.transferBadge,
                  color: const Color(0xFF38BDF8),
                  background: const Color(0xFF0C1A2E),
                ),
                _CardBadge(
                  label: client.realFunded
                      ? AppStrings.depositingTrader
                      : AppStrings.nonDepositor,
                  color: client.realFunded
                      ? _statusGreen
                      : AppColors.white.withValues(alpha: 0.55),
                  background: client.realFunded
                      ? _statusGreenBg
                      : Colors.transparent,
                  outlined: !client.realFunded,
                ),
                _CountryBadge(country: client.country),
              ],
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: _SummaryTile(
                    label: AppStrings.numberOfAccounts,
                    value: '${details.accounts.length}',
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _SummaryTile(
                    label: AppStrings.totalCommissions,
                    value: '${details.totalCommissionsDisplay} USD',
                    valueColor: const Color(0xFF4ADE80),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _SummaryTile(
                    label: AppStrings.creationDate,
                    value: details.creationDateDisplay,
                  ),
                ),
              ],
            ),
            SizedBox(height: 18.h),
            Text(
              AppStrings.tradingAccounts,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12.h),
            for (var i = 0; i < details.accounts.length; i++) ...[
              if (i > 0) SizedBox(height: 10.h),
              _TradingAccountCard(account: details.accounts[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
          ),
          child: Icon(
            Icons.close_rounded,
            size: 16.sp,
            color: AppColors.white.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }
}

class _CardBadge extends StatelessWidget {
  const _CardBadge({
    required this.label,
    required this.color,
    required this.background,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final Color background;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : background,
        borderRadius: BorderRadius.circular(7.r),
        border: Border.all(color: color.withValues(alpha: outlined ? 0.22 : 0.28)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CountryBadge extends StatelessWidget {
  const _CountryBadge({required this.country});

  final String country;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(7.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            country,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.85),
              fontSize: 11.sp,
            ),
          ),
          SizedBox(width: 5.w),
          Container(
            width: 6.w,
            height: 6.w,
            decoration: const BoxDecoration(
              color: Color(0xFF38BDF8),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    this.valueColor = AppColors.white,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.55),
              fontSize: 11.sp,
              height: 1.25,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TradingAccountCard extends StatelessWidget {
  const _TradingAccountCard({required this.account});

  final TradingAccountDetail account;

  String _formatUnixDate(int timestamp) {
    if (timestamp <= 0) return '—';
    final date =
        DateTime.fromMillisecondsSinceEpoch(timestamp * 1000, isUtc: true)
            .toLocal();
    return DateLabels.isoDate(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.navyDark,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _CardBadge(
                label: account.active
                    ? AppStrings.activeStatus
                    : AppStrings.archivedStatus,
                color: account.active ? _statusGreen : AppColors.white.withValues(alpha: 0.55),
                background: account.active ? _statusGreenBg : Colors.transparent,
                outlined: !account.active,
              ),
              const Spacer(),
              _CardBadge(
                label: AppStrings.accountLabel,
                color: const Color(0xFF38BDF8),
                background: const Color(0xFF0C1A2E),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            '${account.login}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          if (account.name.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              account.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.65),
                fontSize: 10.sp,
              ),
            ),
          ],
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _MetricCell(
                  label: AppStrings.balance,
                  value: '${account.balance} USD',
                  accent: _balanceAccent,
                  valueColor: _commissionValue,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _MetricCell(
                  label: AppStrings.bonus,
                  value: '${account.credit} USD',
                  accent: _bonusAccent,
                  valueColor: _balanceAccent,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: _MetricCell(
                  label: AppStrings.totalCommissions,
                  value: '${account.totalCommissions} USD',
                  accent: _commissionAccent,
                  valueColor: _commissionValue,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _MetricCell(
                  label: AppStrings.openingDate,
                  value: _formatUnixDate(account.registration),
                  accent: _dateAccent,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          _MetricCell(
            label: AppStrings.lastAccess,
            value: _formatUnixDate(account.lastAccess),
            accent: _dateAccent,
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    required this.accent,
    this.valueColor = AppColors.white,
  });

  final String label;
  final String value;
  final Color accent;
  final Color valueColor;

  Color get _bgTint => Color.lerp(_tileBgDark, accent, 0.1)!;
  Color get _borderFade => Color.lerp(_tileBgDark, accent, 0.22)!;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        constraints: BoxConstraints(minHeight: 36.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_bgTint, _tileBgDark],
            begin: AlignmentDirectional.centerEnd,
            end: AlignmentDirectional.centerStart,
          ),
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.04),
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [accent, _borderFade],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _labelColor,
                          fontSize: 11.sp,
                          height: 1.05,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            color: valueColor,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
