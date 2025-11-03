import 'dart:async';
import 'package:flutter/material.dart';

/// A simple auto-scrolling banner carousel that ping-pongs (goes back and forth).
class BannerCarousel extends StatefulWidget {
  final List<String> assetImages;
  final double height;
  final Duration interval;

  const BannerCarousel({
    Key? key,
    required this.assetImages,
    this.height = 180,
    this.interval = const Duration(seconds: 3),
  }) : super(key: key);

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  late final PageController _controller;
  late Timer _timer;
  int _index = 0;
  int _direction = 1; // 1 forward, -1 backward -> ping-pong

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0);
    if (widget.assetImages.length > 1) {
      _timer = Timer.periodic(widget.interval, (_) => _tick());
    }
  }

  void _tick() {
    if (!mounted) return;
    final len = widget.assetImages.length;
    if (len <= 1) return;
    var next = _index + _direction;
    if (next >= len) {
      next = len - 2;
      _direction = -1;
    } else if (next < 0) {
      next = 1;
      _direction = 1;
    }
    _index = next;
    _controller.animateToPage(_index,
        duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    if (widget.assetImages.length > 1) _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imgs = widget.assetImages;
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: imgs.length,
            onPageChanged: (i) {
              setState(() => _index = i);
            },
            itemBuilder: (context, i) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  imgs[i],
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              );
            },
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(imgs.length, (i) {
                final active = i == _index;
                return Container(
                  width: active ? 10 : 6,
                  height: active ? 10 : 6,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: active ? Colors.purpleAccent : Colors.white54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
