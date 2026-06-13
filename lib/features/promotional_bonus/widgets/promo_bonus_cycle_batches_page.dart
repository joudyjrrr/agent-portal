import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_batch.dart';
import '../models/promo_bonus_cycle.dart';
import 'add_promo_bonus_batch_dialog.dart';
import 'promo_bonus_batch_card.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);
const Color _addBatchBlue = Color(0xFF2563EB);

const double _kHeaderRadius = 16;
const double _kHeaderIconSize = 14;

class PromoBonusCycleBatchesPage extends StatefulWidget {
  const PromoBonusCycleBatchesPage({
    super.key,
    required this.cycle,
    this.initialTourContent,
    this.embedded = false,
    this.onBack,
  });

  final PromoBonusCycle cycle;
  final ClientsTourContent? initialTourContent;
  final bool embedded;
  final VoidCallback? onBack;

  @override
  State<PromoBonusCycleBatchesPage> createState() =>
      _PromoBonusCycleBatchesPageState();
}

class _PromoBonusCycleBatchesPageState extends State<PromoBonusCycleBatchesPage> {
  final _repository = PromoBonusRepository();
  final _pageKey = GlobalKey();
  final _batchCardKey = GlobalKey();

  bool _loading = true;
  bool _showTour = false;
  String? _error;
  List<PromoBonusBatch> _batches = const [];
  ClientsTourContent? _tourContent;

  @override
  void initState() {
    super.initState();
    _tourContent = widget.initialTourContent;
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final batches =
          await _repository.fetchBatches(cycleId: widget.cycle.id);
      if (!mounted) return;
      setState(() {
        _batches = batches;
        _loading = false;
        if (_tourContent != null && !_showTour) {
          _showTour = true;
        }
      });
    } on PromoBonusException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadPromoBonusBatchesError;
        _loading = false;
      });
    }
  }

  Future<void> _openAddBatch() async {
    final added = await showAddPromoBonusBatchDialog(
      context,
      cycleId: widget.cycle.id,
    );
    if (added == true && mounted) {
      await _load();
    }
  }

  List<ClientsTourTarget> _tourTargets() {
    return [
      ClientsTourTarget(
        id: 'cycleBatchesPage',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      if (_batches.isNotEmpty)
        ClientsTourTarget(
          id: 'cycleBatchesCard',
          key: _batchCardKey,
          padding: 8,
        ),
    ];
  }

  void _closeTour() {
    setState(() {
      _showTour = false;
      _tourContent = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final pageContent = KeyedSubtree(
          key: _pageKey,
          child: RefreshIndicator(
            color: AppColors.teal,
            backgroundColor: AppColors.navy,
            onRefresh: _load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.embedded) ...[
                    _EmbeddedHeader(
                      title: widget.cycle.title,
                      onBack: widget.onBack,
                    ),
                    SizedBox(height: 12.h),
                  ],
                  _HeaderBar(
                    loading: _loading,
                    onRefresh: _load,
                    onAddBatch: _openAddBatch,
                    showAddBatch: widget.cycle.canAddBatch(
                      loadedBatchesCount:
                          _batches.isEmpty ? null : _batches.length,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_loading && _batches.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.teal,
                        ),
                      ),
                    )
                  else if (_error != null && _batches.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                      child: Column(
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _mutedText,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          TextButton(
                            onPressed: _load,
                            child: Text(AppStrings.retry),
                          ),
                        ],
                      ),
                    )
                  else if (_batches.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                      child: Text(
                        AppStrings.noPromoBonusBatches,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _mutedText,
                          fontSize: 14.sp,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < _batches.length; i++) ...[
                      if (i > 0) SizedBox(height: 12.h),
                      if (i == 0)
                        KeyedSubtree(
                          key: _batchCardKey,
                          child: PromoBonusBatchCard(
                            batch: _batches[i],
                            onChanged: () {
                              if (!mounted) return;
                              WidgetsBinding.instance
                                  .addPostFrameCallback((_) {
                                if (mounted) _load();
                              });
                            },
                          ),
                        )
                      else
                        PromoBonusBatchCard(
                          batch: _batches[i],
                          onChanged: () {
                            if (!mounted) return;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) _load();
                            });
                          },
                        ),
                    ],
                ],
              ),
            ),
          ),
        );

        return Stack(
          children: [
            if (widget.embedded)
              pageContent
            else
              Scaffold(
                backgroundColor: AppColors.navyDark,
                appBar: AppBar(
                  backgroundColor: AppColors.navyDark,
                  elevation: 0,
                  toolbarHeight: 48.h,
                  foregroundColor: AppColors.white,
                  title: Text(
                    widget.cycle.title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                body: pageContent,
              ),
            if (_showTour && _tourContent != null && !_loading)
              ClientsTourOverlay(
                targets: _tourTargets(),
                content: _tourContent!,
                onClose: _closeTour,
              ),
          ],
        );
      },
    );
  }
}

class _EmbeddedHeader extends StatelessWidget {
  const _EmbeddedHeader({
    required this.title,
    this.onBack,
  });

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.w),
          onPressed: onBack,
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.white.withValues(alpha: 0.88),
            size: 16.sp,
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.loading,
    required this.onRefresh,
    required this.onAddBatch,
    this.showAddBatch = true,
  });

  final bool loading;
  final VoidCallback onRefresh;
  final VoidCallback onAddBatch;
  final bool showAddBatch;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: appCardDecoration(
        borderRadius: BorderRadius.circular(_kHeaderRadius),
      ).copyWith(
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kHeaderRadius),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 64.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.white.withValues(alpha: 0.06),
                      AppColors.white.withValues(alpha: 0.01),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
              child: Row(
                children: [
                  if (showAddBatch) ...[
                    Material(
                      color: _addBatchBlue,
                      borderRadius: BorderRadius.circular(8.r),
                      child: InkWell(
                        onTap: onAddBatch,
                        borderRadius: BorderRadius.circular(8.r),
                        splashColor: AppColors.white.withValues(alpha: 0.12),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          child: Text(
                            AppStrings.addPromoBonusBatch,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                  ],
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: loading ? null : onRefresh,
                      borderRadius: BorderRadius.circular(8.r),
                      splashColor: AppColors.white.withValues(alpha: 0.06),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (loading)
                              SizedBox(
                                width: 12.w,
                                height: 12.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            else
                              Icon(
                                Icons.refresh_rounded,
                                color: AppColors.white.withValues(alpha: 0.92),
                                size: _kHeaderIconSize,
                              ),
                            SizedBox(width: 4.w),
                            Text(
                              AppStrings.refreshLabel,
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.85),
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
