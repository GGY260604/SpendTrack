// lib/pages/home/widgets/spending_tile.dart
//
// SpendingTile
//
// Purpose:
// - Reusable UI component for displaying a single spending item
// - Overflow-safe design (long title won't overflow)
// - Clean separation from page logic

import 'package:flutter/material.dart';

class SpendingTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amountText;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const SpendingTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amountText,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(14),
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Leading icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 12),

              // Title + subtitle (must be Expanded to avoid overflow)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Amount on the right
              Text(
                amountText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
