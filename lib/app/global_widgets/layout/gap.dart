import 'package:flutter/widgets.dart';

/// Empty spacer. A square SizedBox works as a gap in both Row and Column,
/// so you only need one widget: `const Gap(AppSizes.lg)`.
class Gap extends StatelessWidget {
  final double size;
  const Gap(this.size, {super.key});

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}
