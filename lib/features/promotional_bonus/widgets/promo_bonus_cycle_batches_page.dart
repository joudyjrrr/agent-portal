import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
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

class PromoBonusCycleBatchesPage extends StatefulWidget {
  const PromoBonusCycleBatchesPage({
    super.key,
    required this.cycle,
    this.initialTourContent,
  });

  final PromoBonusCycle cycle;
  final ClientsTourContent? initialTourContent;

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
        return Stack(
          children: [
            Scaffold(
              backgroundColor: AppColors.navyDark,
              appBar: AppBar(
                backgroundColor: AppColors.navyDark,
                elevation: 0,
                foregroundColor: AppColors.white,
                title: Text(
                  widget.cycle.title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              body: KeyedSubtree(
                key: _pageKey,
                child: RefreshIndicator(
                  color: AppColors.teal,
                  backgroundColor: AppColors.navy,
                  onRefresh: _load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeaderBar(
                          loading: _loading,
                          onRefresh: _load,
                          onAddBatch: _openAddBatch,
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
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    if (mounted) _load();
                                  });
                                },
                              ),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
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

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.loading,
    required this.onRefresh,
    required this.onAddBatch,
  });

  final bool loading;
  final VoidCallback onRefresh;
  final VoidCallback onAddBatch;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Material(
              color: _addBatchBlue,
              borderRadius: BorderRadius.circular(8.r),
              child: InkWell(
                onTap: onAddBatch,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  child: Text(
                    AppStrings.addPromoBonusBatch,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Material(
              color: AppColors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8.r),
              child: InkWell(
                onTap: loading ? null : onRefresh,
                borderRadius: BorderRadius.circular(8.r),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (loading)
                        SizedBox(
                          width: 14.w,
                          height: 14.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      else
                        Icon(
                          Icons.refresh_rounded,
                          color: AppColors.white.withValues(alpha: 0.85),
                          size: 16.sp,
                        ),
                      SizedBox(width: 6.w),
                      Text(
                        AppStrings.refreshLabel,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.85),
                          fontSize: 11.sp,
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
    );
  }
}
