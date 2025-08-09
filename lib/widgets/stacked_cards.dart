import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class StackedCards extends StatefulWidget {
  final List<Widget> cards;
  final Duration animationDuration;
  final bool autoPlay;
  final Duration autoPlayInterval;
  final double cardHeight;
  final bool enableSwipe;
  final bool enableTilt;

  const StackedCards({
    super.key,
    required this.cards,
    this.animationDuration = const Duration(milliseconds: 600),
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(seconds: 5),
    this.cardHeight = 220,
    this.enableSwipe = true,
    this.enableTilt = true,
  });

  @override
  State<StackedCards> createState() => _StackedCardsState();
}

class _StackedCardsState extends State<StackedCards>
    with TickerProviderStateMixin {
  late AnimationController _swipeController;
  late AnimationController _stackController;
  late AnimationController _tiltController;
  late AnimationController _scaleController;

  late Animation<Offset> _swipeAnimation;
  late Animation<double> _tiltAnimation;
  late Animation<double> _opacityAnimation;

  int _currentIndex = 0;
  bool _isAnimating = false;
  bool _isPaused = false;
  double _dragDistance = 0.0;

  @override
  void initState() {
    super.initState();

    _swipeController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _stackController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _tiltController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    // Enhanced animations
    _swipeAnimation =
        Tween<Offset>(begin: Offset.zero, end: const Offset(1.2, -0.1)).animate(
          CurvedAnimation(parent: _swipeController, curve: Curves.easeOutCubic),
        );

    _tiltAnimation = Tween<double>(begin: 0.0, end: 0.1).animate(
      CurvedAnimation(parent: _tiltController, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _swipeController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );

    if (widget.autoPlay && widget.cards.length > 1) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    Future.delayed(widget.autoPlayInterval, () {
      if (mounted && !_isAnimating && !_isPaused) {
        _nextCard();
        _startAutoPlay();
      } else if (mounted && _isPaused) {
        // Resume after pause
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _isPaused = false;
            _startAutoPlay();
          }
        });
      }
    });
  }

  Future<void> _nextCard() async {
    if (widget.cards.isEmpty || _isAnimating) return;

    setState(() {
      _isAnimating = true;
    });

    // Enhanced animation sequence
    await _swipeController.forward();

    // Update index and reset
    setState(() {
      _currentIndex = (_currentIndex + 1) % widget.cards.length;
    });

    _swipeController.reset();

    // Animate stack reorganization with stagger
    await _stackController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    _stackController.reverse();

    setState(() {
      _isAnimating = false;
    });
  }

  void _pauseAutoPlay() {
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeAutoPlay() {
    setState(() {
      _isPaused = false;
    });
  }

  void _onPanStart(DragStartDetails details) {
    if (!widget.enableSwipe) return;
    _pauseAutoPlay();
    if (widget.enableTilt) {
      _tiltController.forward();
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isAnimating || !widget.enableSwipe) return;

    final screenWidth = MediaQuery.of(context).size.width;
    _dragDistance += details.delta.dx;
    final progress = (_dragDistance / screenWidth * 2).clamp(-1.0, 1.0);

    _swipeController.value = progress.abs();

    // Add tilt based on drag direction
    if (widget.enableTilt) {
      _tiltController.value = (progress * 0.5).abs().clamp(0.0, 1.0);
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isAnimating || !widget.enableSwipe) return;

    final velocity = details.velocity.pixelsPerSecond.dx;
    final shouldSwipe = _swipeController.value > 0.4 || velocity.abs() > 800;

    if (shouldSwipe) {
      _nextCard();
    } else {
      // Bounce back animation
      _swipeController.reverse();
      if (widget.enableTilt) {
        _tiltController.reverse();
      }
    }

    _dragDistance = 0.0;
    _resumeAutoPlay();
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _stackController.dispose();
    _tiltController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onTap: () {
        if (!_isAnimating) {
          _nextCard();
        }
      },
      child: SizedBox(
        height: widget.cardHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Background cards with enhanced depth
            for (
              int i = widget.cards.length > 3 ? 3 : widget.cards.length - 1;
              i >= 1;
              i--
            )
              _buildStackedCard(i, stackPosition: i),

            // Front card (fully visible and interactive)
            _buildStackedCard(0, stackPosition: 0),

            // Card indicators
            if (widget.cards.length > 1) _buildCardIndicators(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardIndicators() {
    return Positioned(
      bottom: -30,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          widget.cards.length,
          (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: index == _currentIndex ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: index == _currentIndex
                  ? AppTheme.primaryAccent
                  : AppTheme.primaryAccent.withValues(alpha: 0.3),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStackedCard(int stackIndex, {required int stackPosition}) {
    final cardIndex = (_currentIndex + stackIndex) % widget.cards.length;
    final card = widget.cards[cardIndex];

    // Enhanced positioning based on stack position
    double scale = 1.0 - (stackPosition * 0.04);
    double yOffset = stackPosition * 6.0;
    double xOffset = 0.0;
    double opacity = 1.0 - (stackPosition * 0.15);
    double rotation = 0.0;

    // Alternating positions for depth effect
    if (stackPosition == 1) {
      xOffset = -8.0;
      rotation = -0.02;
    } else if (stackPosition == 2) {
      xOffset = 8.0;
      rotation = 0.02;
    } else if (stackPosition >= 3) {
      xOffset = (stackPosition % 2 == 0) ? 12.0 : -12.0;
      rotation = (stackPosition % 2 == 0) ? 0.03 : -0.03;
    }

    Widget cardWidget = AnimatedBuilder(
      animation: Listenable.merge([
        _swipeController,
        _stackController,
        _tiltController,
        _scaleController,
      ]),
      builder: (context, child) {
        double currentScale = scale;
        double currentYOffset = yOffset;
        double currentXOffset = xOffset;
        double currentOpacity = opacity;
        double currentRotation = rotation;

        if (stackPosition == 0) {
          // Front card animations
          final swipeProgress = _swipeController.value;
          final tiltProgress = _tiltController.value;

          // Swipe transform
          currentScale = scale * (1.0 - swipeProgress * 0.1);
          currentOpacity = opacity * _opacityAnimation.value;
          currentRotation =
              tiltProgress *
              _tiltAnimation.value *
              (_dragDistance > 0 ? 1 : -1);

          // Enhanced swipe offset with curve
          final swipeOffset = _swipeAnimation.value;
          return Transform.translate(
            offset: Offset(
              swipeOffset.dx * MediaQuery.of(context).size.width,
              swipeOffset.dy * 50 + currentYOffset,
            ),
            child: Transform.rotate(
              angle: currentRotation,
              child: Transform.scale(
                scale: currentScale,
                child: Opacity(
                  opacity: currentOpacity.clamp(0.0, 1.0),
                  child: Container(
                    height: widget.cardHeight - 20,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: 0.1 * currentOpacity,
                          ),
                          blurRadius: 20 * currentScale,
                          offset: Offset(0, 10 * currentScale),
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: card,
                  ),
                ),
              ),
            ),
          );
        } else {
          // Background cards animation
          double progress = _swipeController.value;
          double stackProgress = _stackController.value;

          // Move background cards forward when front card is swiped
          if (stackPosition == 1) {
            currentScale = scale + (0.04 * progress) + (0.02 * stackProgress);
            currentYOffset = yOffset - (6.0 * progress) - (3.0 * stackProgress);
            currentXOffset = xOffset + (8.0 * progress);
            currentOpacity = opacity + (0.15 * progress);
            currentRotation = rotation * (1.0 - progress * 0.5);
          } else if (stackPosition == 2) {
            currentScale = scale + (0.02 * progress);
            currentYOffset = yOffset - (3.0 * progress);
            currentXOffset = xOffset - (4.0 * progress);
            currentOpacity = opacity + (0.1 * progress);
          }

          return Transform.translate(
            offset: Offset(currentXOffset, currentYOffset),
            child: Transform.rotate(
              angle: currentRotation,
              child: Transform.scale(
                scale: currentScale,
                child: Opacity(
                  opacity: currentOpacity.clamp(0.0, 1.0),
                  child: Container(
                    height: widget.cardHeight - 20,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: 0.05 * currentOpacity,
                          ),
                          blurRadius: 15 * currentScale,
                          offset: Offset(0, 8 * currentScale),
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: card,
                  ),
                ),
              ),
            ),
          );
        }
      },
    );

    return Positioned(top: 0, left: 0, right: 0, child: cardWidget);
  }
}

class ModernServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final double rating;
  final int price;
  final Color color;
  final bool isExpert;
  final VoidCallback? onTap;
  final String? category;

  const ModernServiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.rating,
    required this.price,
    required this.color,
    this.isExpert = false,
    this.onTap,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.9),
              color.withValues(alpha: 0.7),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 40,
              offset: const Offset(0, 20),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Animated background pattern
            Positioned(
              top: -30,
              right: -30,
              child:
                  Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      )
                      .animate(onPlay: (controller) => controller.repeat())
                      .scale(
                        duration: 2000.ms,
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.2, 1.2),
                      )
                      .then()
                      .scale(
                        duration: 2000.ms,
                        begin: const Offset(1.2, 1.2),
                        end: const Offset(0.8, 0.8),
                      ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const Spacer(),
                      if (isExpert)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'EXPERT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const Spacer(),

                  // Title and subtitle
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 16),

                  // Bottom row
                  Row(
                    children: [
                      // Rating
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Price
                      Text(
                        '\$$price/hr',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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

class RecommendedWorkerCard extends StatelessWidget {
  final String name;
  final String category;
  final double rating;
  final int totalReviews;
  final double hourlyRate;
  final bool isRecommended;
  final VoidCallback? onTap;

  const RecommendedWorkerCard({
    super.key,
    required this.name,
    required this.category,
    required this.rating,
    required this.totalReviews,
    required this.hourlyRate,
    this.isRecommended = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final serviceColor = AppTheme.getServiceColor(category);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryAccent.withValues(alpha: 0.08),
              blurRadius: 25,
              offset: const Offset(0, 10),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: serviceColor.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar with service color
            Stack(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        serviceColor.withValues(alpha: 0.2),
                        serviceColor.withValues(alpha: 0.1),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: serviceColor.withValues(alpha: 0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      name.split(' ').map((e) => e[0]).take(2).join(),
                      style: TextStyle(
                        color: serviceColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                if (isRecommended)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppTheme.successColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.cardWhite, width: 2),
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 16),

            // Worker details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                        ),
                      ),
                      if (isRecommended)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: serviceColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'RECOMMENDED',
                            style: TextStyle(
                              color: serviceColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    category,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: serviceColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '($totalReviews reviews)',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '\$${hourlyRate.toInt()}/hr',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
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
