import 'package:flutter/material.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
        Row(
          children: [
            Icon(icon, color: AppColors.primary(context), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Styles.text10BlackW600(context).copyWith(fontSize: 13),
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.copy_rounded,
                size: 16,
                color: AppColors.textSecondary(context),
              ),
          ],
        ),
      ),
    );
  }
}
