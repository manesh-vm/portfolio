import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';
import 'package:intl/intl.dart';
import 'package:portfolio/pages/mobile_ux/utils/app_time.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';

/// Fake status bar: camera punch-hole, live clock and signal icons.
class MobileStatusBar extends StatelessWidget {
  const MobileStatusBar({super.key});

  static const double _height = MobileMetrics.statusBarHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Stack(
        fit: .expand,
        children: [
          // Camera punch-hole
          Positioned(
            top: 0,
            right: 0,
            left: 0,
            child: Center(
              child: Container(
                margin: const .symmetric(vertical: 6),
                height: _height / 1.5,
                width: _height / 1.5,
                decoration: BoxDecoration(
                  shape: .circle,
                  border: .all(color: Colors.grey, width: 0.8),
                ),
                child: ClipRRect(
                  borderRadius: .circular(20),
                  child: Image.asset('assets/images/ic-camera-lens.png', excludeFromSemantics: true),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            left: 0,
            child: ValueListenableBuilder<bool>(
              valueListenable: darkStatusIcons,
              builder: (context, dark, _) {
                final color = dark ? WebColors.ink : Colors.white;
                return Container(
                  height: _height,
                  padding: const .symmetric(horizontal: _height / 2),
                  child: Row(
                    children: [
                      ValueListenableBuilder(
                        valueListenable: AppTime.listenable,
                        builder: (context, time, _) {
                          return Text(
                            DateFormat('hh:mm').format(time),
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: color),
                          );
                        },
                      ),
                      const Spacer(),
                      Icon(Icons.wifi, size: 16, color: color),
                      Icon(Icons.network_cell_rounded, size: 16, color: color),
                      Icon(Icons.battery_std_rounded, size: 16, color: color),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
