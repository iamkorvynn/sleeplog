import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';

class MoonIconWidget extends StatelessWidget {
  final double size;
  final Color? color;

  const MoonIconWidget({
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.accentAmber;
    return Container(
      width: size + 20,
      height: size + 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.darkCardHover,
        border: Border.all(color: tint.withAlpha(45), width: 1),
      ),
      child: Center(
        child: Icon(
          Icons.nightlight_round,
          size: size,
          color: tint,
        ),
      ),
    );
  }
}
