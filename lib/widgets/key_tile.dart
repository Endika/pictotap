import 'package:material_ui/material_ui.dart';
import 'package:pictotap/theme/key_style.dart';

/// A keyboard key that screen readers announce as a button named [label].
class KeyTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Widget child;

  const KeyTile({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: color,
        borderRadius: keyRadius,
        elevation: keyElevation,
        shadowColor: keyShadow,
        child: InkWell(onTap: onTap, borderRadius: keyRadius, child: child),
      ),
    );
  }
}
