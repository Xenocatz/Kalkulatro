import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/game/calculator_profile.dart';
import '../core/save/game_save_data.dart';
import '../models/game_models.dart';
import 'shared/perk_logo.dart';

class MenuPanel extends StatelessWidget {
  const MenuPanel({
    super.key,
    required this.width,
    required this.height,
    required this.onPlayTap,
    required this.onSettingsTap,
    required this.onCollectionTap,
    required this.onQuitTap,
  });

  final double width;
  final double height;
  final VoidCallback onPlayTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onCollectionTap;
  final VoidCallback onQuitTap;

  @override
  Widget build(BuildContext context) {
    final gap = width * 0.018;
    final largeButtonHeight = height * (64 / 80);
    final smallButtonHeight = height * (48 / 80);

    return Container(
      padding: EdgeInsets.all(width * 0.016),
      decoration: const BoxDecoration(
        color: Color(0xFF262932),
        boxShadow: [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 12,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 23,
            child: MenuButton(
              label: 'PLAY',
              height: largeButtonHeight,
              color: const Color(0xFF58A9E7),
              onTap: onPlayTap,
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 18,
            child: MenuButton(
              label: 'SETTINGS',
              height: smallButtonHeight,
              color: Color(0xFFF3DE4E),
              textColor: Colors.white,
              fontSizeFactor: 0.37,
              onTap: onSettingsTap,
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 18,
            child: MenuButton(
              label: 'QUIT',
              height: smallButtonHeight,
              color: Color(0xFFEB5651),
              fontSizeFactor: 0.37,
              onTap: onQuitTap,
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 23,
            child: MenuButton(
              label: 'COLLECTION',
              height: largeButtonHeight,
              color: Color(0xFF75C9AA),
              fontSizeFactor: 0.30,
              onTap: onCollectionTap,
            ),
          ),
        ],
      ),
    );
  }
}

class CollectionsPopup extends StatefulWidget {
  const CollectionsPopup({
    super.key,
    required this.activeTab,
    required this.selectedPerk,
    required this.selectedCalculator,
    required this.perks,
    required this.calculators,
    required this.ownedPerkIds,
    required this.selectedCalculatorType,
    required this.savedCalculatorType,
    required this.onSelectPerksTab,
    required this.onSelectCalculatorsTab,
    required this.onPerkTap,
    required this.onCalculatorTap,
    required this.onClearSelection,
    required this.onBackTap,
  });

  final CollectionTab activeTab;
  final PerkOption? selectedPerk;
  final CalculatorOption? selectedCalculator;
  final List<PerkOption> perks;
  final List<CalculatorOption> calculators;
  final List<String> ownedPerkIds;
  final CalculatorType selectedCalculatorType;
  final CalculatorType? savedCalculatorType;
  final VoidCallback onSelectPerksTab;
  final VoidCallback onSelectCalculatorsTab;
  final ValueChanged<PerkOption> onPerkTap;
  final ValueChanged<CalculatorOption> onCalculatorTap;
  final VoidCallback onClearSelection;
  final VoidCallback onBackTap;

  @override
  State<CollectionsPopup> createState() => _CollectionsPopupState();
}

class _CollectionsPopupState extends State<CollectionsPopup> {
  final PageController _perkPageController = PageController();
  final PageController _calculatorPageController = PageController();
  final GlobalKey _contentStackKey = GlobalKey();
  int _perkPage = 0;
  int _calculatorPage = 0;
  _CollectionTooltipData? _tooltipData;

  @override
  void dispose() {
    _perkPageController.dispose();
    _calculatorPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showPerks = widget.activeTab == CollectionTab.perks;

    return LayoutBuilder(
      builder: (context, constraints) {
        final popupWidth = constraints.maxWidth * 0.58;
        final popupHeight = constraints.maxHeight * 0.78;
        final perkPageCount = _pageCount(widget.perks.length);
        final calculatorPageCount = _pageCount(widget.calculators.length);
        final activePage = showPerks ? _perkPage : _calculatorPage;
        final activePageCount = showPerks ? perkPageCount : calculatorPageCount;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _tooltipData = null;
            });
            widget.onClearSelection();
          },
          child: Container(
            width: popupWidth,
            height: popupHeight,
            padding: EdgeInsets.symmetric(
              horizontal: popupWidth * 0.07,
              vertical: popupHeight * 0.055,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF2B2D33),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Column(
              children: [
                Text(
                  'COLLECTIONS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: popupWidth * 0.055,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: popupHeight * 0.065),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: popupWidth * 0.24,
                      child: PopupTab(
                        label: 'PERKS',
                        selected: showPerks,
                        onTap: () {
                          setState(() {
                            _tooltipData = null;
                          });
                          widget.onSelectPerksTab();
                        },
                        height: popupHeight * 0.08,
                      ),
                    ),
                    SizedBox(width: popupWidth * 0.05),
                    SizedBox(
                      width: popupWidth * 0.29,
                      child: PopupTab(
                        label: 'CALCULATORS',
                        selected: !showPerks,
                        onTap: () {
                          setState(() {
                            _tooltipData = null;
                          });
                          widget.onSelectCalculatorsTab();
                        },
                        height: popupHeight * 0.08,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: popupHeight * 0.05),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, innerConstraints) {
                      return Stack(
                        key: _contentStackKey,
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: showPerks
                                ? _CollectionPerksView(
                                    perks: widget.perks,
                                    selectedPerk: widget.selectedPerk,
                                    tooltipHostKey: _contentStackKey,
                                    controller: _perkPageController,
                                    onPageChanged: (value) {
                                      setState(() {
                                        _perkPage = value;
                                        _tooltipData = null;
                                      });
                                    },
                                    onPerkTap: widget.onPerkTap,
                                    onTooltipRequested: _showPerkTooltip,
                                  )
                                : _CollectionCalculatorsView(
                                    calculators: widget.calculators,
                                    selectedCalculator:
                                        widget.selectedCalculator,
                                    tooltipHostKey: _contentStackKey,
                                    controller: _calculatorPageController,
                                    onPageChanged: (value) {
                                      setState(() {
                                        _calculatorPage = value;
                                        _tooltipData = null;
                                      });
                                    },
                                    onCalculatorTap: widget.onCalculatorTap,
                                    onTooltipRequested: _showCalculatorTooltip,
                                  ),
                          ),
                          if (_tooltipData != null)
                            _CollectionTooltipBubble(
                              data: _tooltipData!,
                              maxWidth: popupWidth * 0.34,
                              availableWidth: innerConstraints.maxWidth,
                            ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: popupHeight * 0.025),
                _PageDots(count: activePageCount, currentIndex: activePage),
                SizedBox(height: popupHeight * 0.04),
                SizedBox(
                  width: popupWidth * 0.25,
                  child: ActionButton(
                    label: 'BACK',
                    color: const Color(0xFFEB5651),
                    height: popupHeight * 0.085,
                    onTap: widget.onBackTap,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _pageCount(int itemCount) {
    final count = (itemCount / 4).ceil();
    return count < 1 ? 1 : count;
  }

  void _showPerkTooltip(PerkOption perk, Rect anchorRect) {
    setState(() {
      _tooltipData = _CollectionTooltipData(
        title: perk.name,
        lines: [
          'Status: ${widget.ownedPerkIds.contains(perk.id) ? 'Owned' : 'Shop item'}',
          perk.description,
        ],
        anchorRect: anchorRect,
      );
    });
  }

  void _showCalculatorTooltip(CalculatorOption calculator, Rect anchorRect) {
    setState(() {
      _tooltipData = _CollectionTooltipData(
        title: calculator.name.replaceAll(' Calc', ''),
        lines: [
          'Status: ${widget.savedCalculatorType == calculator.type
              ? 'Saved run'
              : widget.selectedCalculatorType == calculator.type
              ? 'Selected now'
              : 'Ready'}',
          ...calculator.description.split('\n'),
        ],
        anchorRect: anchorRect,
      );
    });
  }
}

class _CollectionPerksView extends StatelessWidget {
  const _CollectionPerksView({
    required this.perks,
    required this.selectedPerk,
    required this.tooltipHostKey,
    required this.controller,
    required this.onPageChanged,
    required this.onPerkTap,
    required this.onTooltipRequested,
  });

  final List<PerkOption> perks;
  final PerkOption? selectedPerk;
  final GlobalKey tooltipHostKey;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PerkOption> onPerkTap;
  final void Function(PerkOption perk, Rect anchorRect) onTooltipRequested;

  @override
  Widget build(BuildContext context) {
    final pages = _chunked(perks, 4);

    return PageView.builder(
      controller: controller,
      onPageChanged: onPageChanged,
      itemCount: pages.length,
      itemBuilder: (context, index) {
        final pageItems = pages[index];
        return _CollectionPerkPage(
          perks: pageItems,
          selectedPerk: selectedPerk,
          tooltipHostKey: tooltipHostKey,
          onPerkTap: onPerkTap,
          onTooltipRequested: onTooltipRequested,
        );
      },
    );
  }
}

class _CollectionCalculatorsView extends StatelessWidget {
  const _CollectionCalculatorsView({
    required this.calculators,
    required this.selectedCalculator,
    required this.tooltipHostKey,
    required this.controller,
    required this.onPageChanged,
    required this.onCalculatorTap,
    required this.onTooltipRequested,
  });

  final List<CalculatorOption> calculators;
  final CalculatorOption? selectedCalculator;
  final GlobalKey tooltipHostKey;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<CalculatorOption> onCalculatorTap;
  final void Function(CalculatorOption calculator, Rect anchorRect)
  onTooltipRequested;

  @override
  Widget build(BuildContext context) {
    final pages = _chunked(calculators, 4);

    return PageView.builder(
      controller: controller,
      onPageChanged: onPageChanged,
      itemCount: pages.length,
      itemBuilder: (context, index) {
        final pageItems = pages[index];
        return _CollectionCalculatorPage(
          calculators: pageItems,
          selectedCalculator: selectedCalculator,
          tooltipHostKey: tooltipHostKey,
          onCalculatorTap: onCalculatorTap,
          onTooltipRequested: onTooltipRequested,
        );
      },
    );
  }
}

class _CollectionPerkCard extends StatelessWidget {
  const _CollectionPerkCard({
    required this.perk,
    required this.selected,
    required this.tooltipHostKey,
    required this.onTap,
    required this.onTooltipRequested,
  });

  final PerkOption perk;
  final bool selected;
  final GlobalKey tooltipHostKey;
  final VoidCallback onTap;
  final void Function(Rect anchorRect) onTooltipRequested;

  @override
  Widget build(BuildContext context) {
    final cardKey = GlobalKey();

    return MouseRegion(
      onEnter: (_) =>
          onTooltipRequested(_resolveAnchorRect(cardKey, tooltipHostKey)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotHeight = constraints.maxHeight;
          final iconWidth = slotHeight.clamp(40.0, 54.0);

          return GestureDetector(
            onTap: () {
              onTooltipRequested(_resolveAnchorRect(cardKey, tooltipHostKey));
              onTap();
            },
            child: Container(
              key: cardKey,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFE8D7EC)
                    : const Color(0xFFEEDFF0),
                borderRadius: BorderRadius.circular(6),
                border: selected
                    ? Border.all(color: const Color(0xFF33C4F0), width: 2)
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: iconWidth,
                    height: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF390957),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(6),
                      ),
                    ),
                    child: Center(
                      child: PerkLogo(
                        size: iconWidth * 0.52,
                        svgAssetPath: perk.svgAssetPath,
                        icon: perk.icon,
                        semanticLabel: perk.name,
                      ),
                    ),
                  ),
                  SizedBox(width: slotHeight * 0.14),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: slotHeight * 0.12,
                      ),
                      child: Center(
                        child: Text(
                          perk.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: slotHeight * 0.18,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CollectionCalculatorCard extends StatelessWidget {
  const _CollectionCalculatorCard({
    required this.calculator,
    required this.selected,
    required this.tooltipHostKey,
    required this.onTap,
    required this.onTooltipRequested,
  });

  final CalculatorOption calculator;
  final bool selected;
  final GlobalKey tooltipHostKey;
  final VoidCallback onTap;
  final void Function(Rect anchorRect) onTooltipRequested;

  @override
  Widget build(BuildContext context) {
    final cardKey = GlobalKey();

    return MouseRegion(
      onEnter: (_) =>
          onTooltipRequested(_resolveAnchorRect(cardKey, tooltipHostKey)),
      child: GestureDetector(
        onTap: () {
          onTooltipRequested(_resolveAnchorRect(cardKey, tooltipHostKey));
          onTap();
        },
        child: Semantics(
          label: calculator.name.replaceAll(' Calc', ''),
          button: true,
          child: Container(
            key: cardKey,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: selected
                  ? Border.all(color: const Color(0xFF33C4F0), width: 2)
                  : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset(calculator.assetPath, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _CollectionTooltipData {
  const _CollectionTooltipData({
    required this.title,
    required this.lines,
    required this.anchorRect,
  });

  final String title;
  final List<String> lines;
  final Rect anchorRect;
}

class _CollectionTooltipBubble extends StatelessWidget {
  const _CollectionTooltipBubble({
    required this.data,
    required this.maxWidth,
    required this.availableWidth,
  });

  final _CollectionTooltipData data;
  final double maxWidth;
  final double availableWidth;

  @override
  Widget build(BuildContext context) {
    const pointerHeight = 8.0;
    const gap = 10.0;
    final bubbleHeight = (52.0 + (data.lines.length * 16.0)).clamp(72.0, 136.0);
    final bubbleWidth = maxWidth.clamp(180.0, 240.0);

    const horizontalOverflow = 42.0;
    final left = (data.anchorRect.center.dx - (bubbleWidth / 2))
        .clamp(
          -horizontalOverflow,
          math.max(0.0, availableWidth - bubbleWidth) + horizontalOverflow,
        )
        .toDouble();
    final top = math.max(
      -48.0,
      data.anchorRect.top - bubbleHeight - pointerHeight - gap,
    );
    final pointerLeft = (data.anchorRect.center.dx - left - 7)
        .clamp(10.0, bubbleWidth - 24.0)
        .toDouble();

    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: bubbleWidth,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFCECECE),
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final line in data.lines)
                    Text(
                      '• $line',
                      style: const TextStyle(
                        color: Color(0xFF1F1F1F),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: pointerLeft),
              child: CustomPaint(
                size: const Size(14, pointerHeight),
                painter: _BubblePointerPainter(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionPerkPage extends StatelessWidget {
  const _CollectionPerkPage({
    required this.perks,
    required this.selectedPerk,
    required this.tooltipHostKey,
    required this.onPerkTap,
    required this.onTooltipRequested,
  });

  final List<PerkOption> perks;
  final PerkOption? selectedPerk;
  final GlobalKey tooltipHostKey;
  final ValueChanged<PerkOption> onPerkTap;
  final void Function(PerkOption perk, Rect anchorRect) onTooltipRequested;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowHeight = (constraints.maxHeight - 16) / 2;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              SizedBox(
                height: rowHeight,
                child: Row(
                  children: [
                    Expanded(child: _perkSlotAt(0)),
                    const SizedBox(width: 28),
                    Expanded(child: _perkSlotAt(1)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: rowHeight,
                child: Row(
                  children: [
                    Expanded(child: _perkSlotAt(2)),
                    const SizedBox(width: 28),
                    Expanded(child: _perkSlotAt(3)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _perkSlotAt(int index) {
    if (index >= perks.length) {
      return const SizedBox.shrink();
    }

    final perk = perks[index];
    return _CollectionPerkCard(
      perk: perk,
      selected: selectedPerk?.name == perk.name,
      tooltipHostKey: tooltipHostKey,
      onTap: () => onPerkTap(perk),
      onTooltipRequested: (anchorRect) => onTooltipRequested(perk, anchorRect),
    );
  }
}

class _CollectionCalculatorPage extends StatelessWidget {
  const _CollectionCalculatorPage({
    required this.calculators,
    required this.selectedCalculator,
    required this.tooltipHostKey,
    required this.onCalculatorTap,
    required this.onTooltipRequested,
  });

  final List<CalculatorOption> calculators;
  final CalculatorOption? selectedCalculator;
  final GlobalKey tooltipHostKey;
  final ValueChanged<CalculatorOption> onCalculatorTap;
  final void Function(CalculatorOption calculator, Rect anchorRect)
  onTooltipRequested;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int index = 0; index < 4; index++) ...[
                Expanded(
                  child: index < calculators.length
                      ? _CollectionCalculatorCard(
                          calculator: calculators[index],
                          selected:
                              selectedCalculator?.name ==
                              calculators[index].name,
                          tooltipHostKey: tooltipHostKey,
                          onTap: () => onCalculatorTap(calculators[index]),
                          onTooltipRequested: (anchorRect) =>
                              onTooltipRequested(
                                calculators[index],
                                anchorRect,
                              ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (index < 3) const SizedBox(width: 16),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.currentIndex});

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int index = 0; index < count; index++) ...[
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: index == currentIndex
                  ? const Color(0xFFD9D9D9)
                  : const Color(0xFF73777E),
              shape: BoxShape.circle,
            ),
          ),
          if (index < count - 1) const SizedBox(width: 14),
        ],
      ],
    );
  }
}

class _BubblePointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFCECECE);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

List<List<T>> _chunked<T>(List<T> items, int chunkSize) {
  final chunks = <List<T>>[];
  for (int start = 0; start < items.length; start += chunkSize) {
    final end = (start + chunkSize).clamp(0, items.length);
    chunks.add(items.sublist(start, end));
  }
  return chunks.isEmpty ? <List<T>>[<T>[]] : chunks;
}

Rect _resolveAnchorRect(GlobalKey itemKey, GlobalKey hostKey) {
  final itemBox = itemKey.currentContext?.findRenderObject() as RenderBox?;
  final hostBox = hostKey.currentContext?.findRenderObject() as RenderBox?;
  if (itemBox == null || hostBox == null) {
    return Rect.zero;
  }

  final topLeft = itemBox.localToGlobal(Offset.zero, ancestor: hostBox);
  return topLeft & itemBox.size;
}

class SettingsPopup extends StatelessWidget {
  const SettingsPopup({
    super.key,
    required this.soundOn,
    required this.animationOn,
    required this.onSoundChanged,
    required this.onAnimationChanged,
    required this.onSaveTap,
    required this.onBackTap,
  });

  final bool soundOn;
  final bool animationOn;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<bool> onAnimationChanged;
  final VoidCallback onSaveTap;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final popupWidth = constraints.maxWidth * 0.56;
        final popupHeight = constraints.maxHeight * 0.78;
        final headerSize = popupWidth * 0.055;

        return Container(
          width: popupWidth,
          height: popupHeight,
          padding: EdgeInsets.symmetric(
            horizontal: popupWidth * 0.12,
            vertical: popupHeight * 0.06,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF2B2D33),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: Column(
            children: [
              Text(
                'SETTINGS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: headerSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: popupHeight * 0.14),
              SettingsRow(
                label: 'Sound',
                enabled: soundOn,
                onChanged: onSoundChanged,
              ),
              SizedBox(height: popupHeight * 0.075),
              SettingsRow(
                label: 'Animation',
                enabled: animationOn,
                onChanged: onAnimationChanged,
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: 'SAVE',
                      color: const Color(0xFF73C6A5),
                      height: popupHeight * 0.085,
                      onTap: onSaveTap,
                    ),
                  ),
                  SizedBox(width: popupWidth * 0.07),
                  Expanded(
                    child: ActionButton(
                      label: 'BACK',
                      color: const Color(0xFFEB5651),
                      height: popupHeight * 0.085,
                      onTap: onBackTap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Container(
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFD1E4F2),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF111418),
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(width: 40),
        Expanded(
          flex: 4,
          child: Container(
            height: 34,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(false),
                    child: Container(
                      decoration: BoxDecoration(
                        color: enabled
                            ? const Color(0xFF9E9E9E)
                            : const Color(0xFFF25B5B),
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(5),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'OFF',
                        style: TextStyle(
                          color: Color(0xFF111418),
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(true),
                    child: Container(
                      decoration: BoxDecoration(
                        color: enabled
                            ? const Color(0xFF73C6A5)
                            : const Color(0xFF9E9E9E),
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(5),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'ON',
                        style: TextStyle(
                          color: Color(0xFF111418),
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.label,
    required this.height,
    required this.color,
    this.textColor = Colors.white,
    this.fontSizeFactor = 0.27,
    this.onTap,
  });

  final String label;
  final double height;
  final Color color;
  final Color textColor;
  final double fontSizeFactor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(13),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 0,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: height * fontSizeFactor,
                fontWeight: FontWeight.w900,
                shadows: const [
                  Shadow(
                    color: Color(0x33000000),
                    blurRadius: 0,
                    offset: Offset(2, 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GamePopup extends StatelessWidget {
  const GamePopup({
    super.key,
    required this.activeTab,
    required this.calculator,
    required this.difficulty,
    required this.savedGameData,
    required this.onSelectNewGame,
    required this.onSelectSavedGame,
    required this.onPreviousCalculator,
    required this.onNextCalculator,
    required this.onPreviousDifficulty,
    required this.onNextDifficulty,
    required this.onBackTap,
    required this.onPlayTap,
  });

  final MenuTab activeTab;
  final CalculatorOption calculator;
  final DifficultyOption difficulty;
  final GameSaveData? savedGameData;
  final VoidCallback onSelectNewGame;
  final VoidCallback onSelectSavedGame;
  final VoidCallback onPreviousCalculator;
  final VoidCallback onNextCalculator;
  final VoidCallback onPreviousDifficulty;
  final VoidCallback onNextDifficulty;
  final VoidCallback onBackTap;
  final VoidCallback onPlayTap;

  @override
  Widget build(BuildContext context) {
    final isNewGame = activeTab == MenuTab.newGame;

    return LayoutBuilder(
      builder: (context, constraints) {
        final popupWidth = constraints.maxWidth * (440 / 756);
        final popupHeight = constraints.maxHeight * (294 / 360);
        final scaleX = popupWidth / 440;
        final scaleY = popupHeight / 294;
        final topPadding = 20 * scaleY;
        final bottomPadding = 16 * scaleY;
        final availableContentHeight =
            popupHeight - topPadding - bottomPadding - 6;
        final contentScaleY = math.min(scaleY, availableContentHeight / 250);
        final arrowWidth = 20 * scaleX;
        final topCardHeight = 106 * contentScaleY;
        final difficultyHeight = 48 * contentScaleY;
        final tabHeight = 24 * contentScaleY;
        final actionButtonHeight = 24 * contentScaleY;
        final sectionGap = 16 * contentScaleY;
        final tabWidth = 100 * scaleX;
        final actionWidth = 100 * scaleX;
        final horizontalPadding = 28 * scaleX;
        final buttonGap = 24 * scaleX;
        final narrowGap = 8 * scaleX;

        return Container(
          width: popupWidth,
          height: popupHeight,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            topPadding,
            horizontalPadding,
            bottomPadding,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF2B2D33),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: tabWidth,
                    child: PopupTab(
                      label: 'New Game',
                      selected: isNewGame,
                      onTap: onSelectNewGame,
                      height: tabHeight,
                    ),
                  ),
                  SizedBox(width: buttonGap),
                  SizedBox(
                    width: tabWidth,
                    child: PopupTab(
                      label: 'Saved Game',
                      selected: !isNewGame,
                      onTap: onSelectSavedGame,
                      height: tabHeight,
                    ),
                  ),
                ],
              ),
              SizedBox(height: sectionGap),
              Row(
                children: [
                  ArrowButton(
                    width: arrowWidth,
                    height: topCardHeight,
                    onTap: onPreviousCalculator,
                  ),
                  SizedBox(width: narrowGap),
                  Expanded(
                    child: CalculatorCard(
                      calculator: calculator,
                      height: topCardHeight,
                      savedMode: !isNewGame,
                      savedGameData: savedGameData,
                    ),
                  ),
                  SizedBox(width: narrowGap),
                  ArrowButton(
                    width: arrowWidth,
                    height: topCardHeight,
                    onTap: onNextCalculator,
                    reverse: true,
                  ),
                ],
              ),
              SizedBox(height: sectionGap),
              Row(
                children: [
                  ArrowButton(
                    width: arrowWidth,
                    height: difficultyHeight,
                    onTap: onPreviousDifficulty,
                  ),
                  SizedBox(width: narrowGap),
                  Expanded(
                    child: DifficultyCard(
                      difficulty: difficulty,
                      height: difficultyHeight,
                      disabled: !isNewGame,
                    ),
                  ),
                  SizedBox(width: narrowGap),
                  ArrowButton(
                    width: arrowWidth,
                    height: difficultyHeight,
                    onTap: onNextDifficulty,
                    reverse: true,
                  ),
                ],
              ),
              SizedBox(height: sectionGap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: actionWidth,
                    child: ActionButton(
                      label: 'PLAY',
                      color: const Color(0xFF73C6A5),
                      height: actionButtonHeight,
                      onTap: isNewGame || savedGameData != null
                          ? onPlayTap
                          : null,
                    ),
                  ),
                  SizedBox(width: buttonGap),
                  SizedBox(
                    width: actionWidth,
                    child: ActionButton(
                      label: 'BACK',
                      color: const Color(0xFFEB5651),
                      height: actionButtonHeight,
                      onTap: onBackTap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class PopupTab extends StatelessWidget {
  const PopupTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.height,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFD3E4F1) : const Color(0xFF7B848D),
          borderRadius: BorderRadius.circular(6),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              style: TextStyle(
                color: const Color(0xFF1A1B1E),
                fontSize: height * 0.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ArrowButton extends StatelessWidget {
  const ArrowButton({
    super.key,
    required this.width,
    required this.height,
    required this.onTap,
    this.reverse = false,
  });

  final double width;
  final double height;
  final VoidCallback onTap;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFD0E4F4),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(reverse ? 1 : 5),
            bottomLeft: Radius.circular(reverse ? 1 : 5),
            topRight: Radius.circular(reverse ? 5 : 1),
            bottomRight: Radius.circular(reverse ? 5 : 1),
          ),
        ),
        child: Center(
          child: Icon(
            reverse ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
            color: const Color(0xFF2C2F34),
            size: width * 0.9,
          ),
        ),
      ),
    );
  }
}

class CalculatorCard extends StatelessWidget {
  const CalculatorCard({
    super.key,
    required this.calculator,
    required this.height,
    required this.savedMode,
    this.savedGameData,
  });

  final CalculatorOption calculator;
  final double height;
  final bool savedMode;
  final GameSaveData? savedGameData;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: height * 0.12,
        vertical: height * 0.08,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE1DFDF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Center(
              child: Image.asset(
                calculator.assetPath,
                height: height * 0.78,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(width: height * 0.12),
          Expanded(
            flex: 6,
            child: Container(
              height: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF2F2F2F),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                children: [
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            calculator.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      margin: EdgeInsets.all(height * 0.055),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFDDDD),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: height * 0.06,
                          vertical: height * 0.03,
                        ),
                        child: savedMode
                            ? savedGameData == null
                                  ? const Center(
                                      child: Text(
                                        'no saved game yet',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF2A2B2F),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          height: 1.2,
                                        ),
                                      ),
                                    )
                                  : SingleChildScrollView(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SavedStatLine(
                                            label: 'Round',
                                            value:
                                                '${savedGameData!.currentStage}',
                                          ),
                                          SavedStatLine(
                                            label: 'Money',
                                            value: '\$${savedGameData!.money}',
                                          ),
                                          SavedStatLine(
                                            label: 'Hearts',
                                            value:
                                                '${savedGameData!.currentLives}/${savedGameData!.maxLives}',
                                          ),
                                        ],
                                      ),
                                    )
                            : Center(
                                child: Text(
                                  calculator.description,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF2A2B2F),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SavedStatLine extends StatelessWidget {
  const SavedStatLine({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        '$label  : $value',
        style: const TextStyle(
          color: Color(0xFF2A2B2F),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class DifficultyCard extends StatelessWidget {
  const DifficultyCard({
    super.key,
    required this.difficulty,
    required this.height,
    this.disabled = false,
  });

  final DifficultyOption difficulty;
  final double height;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final textColor = disabled
        ? const Color(0xFF2A2B2F)
        : (difficulty.bottomAccentColor ?? Colors.white);

    return Container(
      height: height,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6)),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: difficulty.topColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    difficulty.name,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: difficulty.bottomColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(6),
                ),
              ),
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  difficulty.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    fontStyle:
                        difficulty.name == 'Pro' || difficulty.name == 'Expert'
                        ? FontStyle.italic
                        : FontStyle.normal,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.height,
    this.onTap,
  });

  final String label;
  final Color color;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: height * 0.5,
                fontWeight: FontWeight.w900,
                shadows: const [
                  Shadow(
                    color: Color(0x33000000),
                    blurRadius: 0,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
