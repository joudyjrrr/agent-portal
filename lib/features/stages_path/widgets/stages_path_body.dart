import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../data/stage_path_service.dart';
import '../data/stage_path_tour_repository.dart';
import '../models/stage_path_models.dart';
import 'stage_path_tour_overlay.dart';
import 'stage_path_widgets.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

class StagesPathBody extends StatefulWidget {
  const StagesPathBody({super.key});

  @override
  State<StagesPathBody> createState() => _StagesPathBodyState();
}

class _StagesPathBodyState extends State<StagesPathBody> {
  final _service = StagePathService();
  final _tourRepository = StagePathTourRepository();
  final _scrollController = ScrollController();
  final _nodeKeys = <GlobalKey>[];
  final _cardKeys = <GlobalKey>[];

  OverlayEntry? _tourOverlay;
  bool _tourLoading = false;
  late Future<StagePathPageData> _future = _load();

  Future<StagePathPageData> _load() => _service.load();

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  void _ensureKeys(int count) {
    while (_nodeKeys.length < count) {
      _nodeKeys.add(GlobalKey());
      _cardKeys.add(GlobalKey());
    }
  }

  void _closeTour() {
    _tourOverlay?.remove();
    _tourOverlay = null;
  }

  @override
  void dispose() {
    _closeTour();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startTour(StagePathPageData data) async {
    if (_tourLoading) return;

    setState(() => _tourLoading = true);
    final overlay = Overlay.of(context);

    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
        ),
      );
    }

    try {
      final content = await _tourRepository.fetch(data);
      if (!mounted) return;

      if (!mounted) return;
      _closeTour();
      _tourOverlay = OverlayEntry(
        builder: (context) => StagePathTourOverlay(
          data: data,
          content: content,
          nodeKeys: _nodeKeys,
          cardKeys: _cardKeys,
          scrollController: _scrollController,
          onClose: _closeTour,
        ),
      );
      overlay.insert(_tourOverlay!);
    } on ClientsTourException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message, textAlign: TextAlign.right)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.loadTourError, textAlign: TextAlign.right),
        ),
      );
    } finally {
      if (mounted) setState(() => _tourLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) => FutureBuilder<StagePathPageData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.teal),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.loadStagePathError,
                      style: TextStyle(color: _mutedText, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _refresh,
                      child: Text(AppStrings.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;
          _ensureKeys(data.items.length);

          return Stack(
            children: [
              RefreshIndicator(
                color: AppColors.teal,
                onRefresh: _refresh,
                child: ListView(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 52, 16, 24),
                  children: [
                    for (var i = 0; i < data.items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      if (data.items[i].showExclusiveBannerBefore)
                        const StagePathExclusiveBanner(),
                      StagePathTimelineItem(
                        item: data.items[i],
                        nodeKey: _nodeKeys[i],
                        cardKey: _cardKeys[i],
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 16,
                top: 8,
                child: _StagePathTourButton(
                  loading: _tourLoading,
                  onTap: () => _startTour(data),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StagePathTourButton extends StatelessWidget {
  const _StagePathTourButton({
    required this.loading,
    required this.onTap,
  });

  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: loading
                  ? AppColors.teal.withValues(alpha: 0.5)
                  : const Color(0xFF38BDF8).withValues(alpha: 0.55),
            ),
          ),
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(9),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.teal,
                  ),
                )
              : const Icon(
                  Icons.help_outline_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
        ),
      ),
    );
  }
}
