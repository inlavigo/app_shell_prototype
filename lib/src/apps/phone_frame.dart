// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';

import 'inspector.dart';

// #############################################################################
/// Shows the screen as on an iPhone in landscape when there is more space.
///
/// Below it, the inspector shows what happens inside of the shell. On a phone
/// the screen simply fills the display.
class PhoneFrame extends StatelessWidget {
  /// Constructor
  const PhoneFrame({super.key, required this.child});

  /// The screen
  final Widget child;

  /// The size of the smallest format, an iPhone in landscape
  static const size = Size(844, 390);

  // ...........................................................................
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final isPhone = constraints.maxHeight < 520;
      if (isPhone) {
        // The corner buttons belong into the corners of the display. The
        // screen itself keeps its content away from the camera.
        return child;
      }

      final scale = ((constraints.maxWidth - 48) / (size.width + 22)).clamp(
        0.4,
        1.0,
      );
      return ColoredBox(
        color: const Color(0xFF1A1B20),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
              child: Column(
                children: [
                  SizedBox(
                    width: (size.width + 22) * scale,
                    height: (size.height + 22) * scale,
                    child: FittedBox(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        removeBottom: true,
                        child: _buildPhone(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: size.width),
                    child: const Inspector(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  // ...........................................................................
  Widget _buildPhone() => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF0B0C11),
      borderRadius: BorderRadius.circular(54),
      border: Border.all(color: const Color(0xFF2B2F3B)),
    ),
    padding: const EdgeInsets.all(10),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(44),
      child: SizedBox.fromSize(size: size, child: child),
    ),
  );
}
