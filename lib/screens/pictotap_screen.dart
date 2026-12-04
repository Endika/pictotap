import 'dart:async';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pictotap/l10n/app_localizations.dart';
import 'package:pictotap/models/board.dart';
import 'package:pictotap/models/board_editor.dart';
import 'package:pictotap/models/pictogram.dart';
import 'package:pictotap/services/board_share_service.dart';
import 'package:pictotap/services/recommendation_service.dart';
import 'package:pictotap/widgets/board_empty_hint.dart';
import 'package:pictotap/widgets/pictogram_icon.dart';
import 'package:pictotap/widgets/pictogram_keyboard.dart';

class PictoTapScreen extends StatefulWidget {
  const PictoTapScreen({super.key});

  @override
  State<PictoTapScreen> createState() => _PictoTapScreenState();
}

class _PictoTapScreenState extends State<PictoTapScreen> {
  final Board _board = Board();
  late final BoardEditor _editor = BoardEditor(_board);
  final BoardShareService _shareService = const BoardShareService();
  final RecommendationService _recommendations = const RecommendationService();

  bool _showLimitReachedBanner = false;
  Timer? _limitReachedTimer;
  final GlobalKey _boardBoundaryKey = GlobalKey();

  static const String _backgroundAssetPath =
      'assets/background/background.webp';
  static const double _boardIconSize = 110;
  static const Color _backgroundFallback = Color(0xFFF5F0EB);
  static const Duration _animationDuration = Duration(milliseconds: 450);

  @override
  void initState() {
    super.initState();
    _board.addListener(_onBoardChanged);
  }

  void _onBoardChanged() => setState(() {});

  void _addIcon(String iconId) {
    final index = _editor.add(iconId);
    if (_editor.shouldWarnLimit) _showLimitReachedMessage();
    if (index == null) return;

    Future.delayed(_animationDuration).then((_) {
      if (!mounted) return;
      setState(() => _editor.settleAdd(index));
    });
  }

  void _removeLast() {
    late final int? index;
    setState(() => index = _editor.startRemove());
    if (index == null) return;

    Future.delayed(_animationDuration).then((_) {
      if (!mounted) return;
      setState(() => _editor.finishRemove(index!));
    });
  }

  void _showLimitReachedMessage() {
    _limitReachedTimer?.cancel();
    setState(() => _showLimitReachedBanner = true);
    _limitReachedTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() => _showLimitReachedBanner = false);
    });
  }

  @override
  void dispose() {
    _limitReachedTimer?.cancel();
    _board.removeListener(_onBoardChanged);
    _board.dispose();
    super.dispose();
  }

  void _addSpace() => _addIcon(Pictogram.space.id);

  void _toggleKeyboard() => setState(_editor.toggleKeyboard);

  Future<void> _share() async {
    if (_board.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;

    try {
      final boundary = _boardBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      await _shareService.share(boundary, _board.shareText);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.shareFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildBoardIcon(Pictogram pictogram) {
    if (pictogram.isSpace) {
      return const SizedBox(
          width: _boardIconSize * 0.5, height: _boardIconSize);
    }
    return Semantics(
      label: pictogram.displayName,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: pictogram.isAsset
            ? PictogramIcon(icon: pictogram.id, size: _boardIconSize)
            : Text(pictogram.id,
                style: const TextStyle(fontSize: _boardIconSize)),
      ),
    );
  }

  Widget _buildAnimatedIcon(int index, Pictogram pictogram) {
    final iconWidget = _buildBoardIcon(pictogram);

    if (_editor.addingIndex == index) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: _animationDuration,
        curve: Curves.easeOutCubic,
        child: iconWidget,
        builder: (context, t, child) {
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * -45.0),
              child: child,
            ),
          );
        },
      );
    }

    if (_editor.removingIndex == index) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: _animationDuration,
        curve: Curves.easeInCubic,
        child: iconWidget,
        builder: (context, t, child) {
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * -45.0),
              child: child,
            ),
          );
        },
      );
    }

    return iconWidget;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final icons = _board.icons;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        elevation: 0,
        scrolledUnderElevation: 4,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black54,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple.shade300,
                Colors.deepPurple.shade500,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.shade900.withAlpha(80),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _toggleKeyboard,
              child: RepaintBoundary(
                key: _boardBoundaryKey,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        _backgroundAssetPath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: _backgroundFallback);
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: Container(color: Colors.white.withAlpha(140)),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: icons.isEmpty
                          ? Center(
                              child: BoardEmptyHint(
                                isKeyboardVisible: _editor.isKeyboardVisible,
                              ),
                            )
                          : Align(
                              alignment: Alignment.center,
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  for (var i = 0; i < icons.length; i++)
                                    _buildAnimatedIcon(i, icons[i]),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_editor.isKeyboardVisible)
            PictogramKeyboard(
              onIconSelected: _addIcon,
              onSpace: _addSpace,
              onBackspace: _removeLast,
              recommendations: _recommendations.suggest(_board.iconIds),
              showLimitBanner: _showLimitReachedBanner,
            ),
        ],
      ),
      floatingActionButton: _editor.isKeyboardVisible
          ? null
          : Semantics(
              label: l10n.shareBoard,
              child: FloatingActionButton(
                onPressed: _share,
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                elevation: 4,
                child: const Icon(Icons.send),
              ),
            ),
    );
  }
}
