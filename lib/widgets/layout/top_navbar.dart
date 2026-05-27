import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';

class TopNavbar extends StatelessWidget {
  const TopNavbar({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.appUser;
    const notificationsRoute = AppRoutes.notifications;
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: user == null
              ? const Stream.empty()
              : FirebaseFirestore.instance.collection('notifications').where('linkedId', isEqualTo: user.linkedId).where('read', isEqualTo: false).snapshots(),
          builder: (context, snapshot) {
            final count = snapshot.data?.docs.length ?? 0;
            return Stack(clipBehavior: Clip.none, children: [
              IconButton(onPressed: () => Navigator.pushNamed(context, notificationsRoute), icon: const Icon(Icons.notifications_none), tooltip: 'Notifications'),
              if (count > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(999)),
                    child: Text(count > 99 ? '99+' : '$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                ),
            ]);
          },
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          tooltip: 'User menu',
          onSelected: (value) {
            if (value == 'logout') auth.logout();
          },
          itemBuilder: (_) => const [PopupMenuItem(value: 'logout', child: Text('Logout'))],
          child: Row(children: [
            const CircleAvatar(radius: 16, backgroundColor: AppColors.accent, child: Icon(Icons.person, size: 18, color: AppColors.primaryDark)),
            const SizedBox(width: 8),
            Text(user?.name.isNotEmpty == true ? user!.name : 'Account'),
          ]),
        ),
      ]),
    );
  }
}

