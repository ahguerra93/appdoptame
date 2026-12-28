import 'package:flutter/material.dart';

class IdentityReviewTile extends StatelessWidget {
  const IdentityReviewTile({
    super.key,
    required this.title,
    required this.status,
    required this.icon,
    this.reason,
    this.onReview,
  });

  final String title;
  final String status;
  final IconData icon;
  final String? reason;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: onReview == null
          ? colors.surfaceContainerLow
          : colors.secondaryContainer,
      child: ListTile(
        onTap: onReview,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(status), if (reason != null) Text(reason!)],
        ),
        trailing: onReview == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }
}
