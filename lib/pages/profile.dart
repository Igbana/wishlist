import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/viewmodels/view_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<ViewModel>(
          builder: (context, vm, chid) {
            final actions = [
              {'title': 'Username', 'subtitle': vm.user!.displayName},
              {'title': 'Email', 'subtitle': vm.user!.email},
              {
                'title': 'Email verification',
                'subtitle': vm.user!.emailVerified
                    ? 'Not verified'
                    : 'Verification Successful',
              },
              {'title': 'Upgrade to Pro', 'subtitle': '₦300/month'},
              {'title': 'Log out'},
            ];
            return Column(
              spacing: 48,
              children: [
                Container(
                  decoration: BoxDecoration(shape: .circle, color: Colors.blue),
                  height: 168,
                  width: 168,
                  child: ClipOval(
                    child: Image.network(
                      vm.user!.photoURL ?? "",
                      fit: .contain,
                    ),
                  ),
                ),
                ListView.separated(
                  shrinkWrap: true,
                  itemCount: 5,
                  separatorBuilder: (context, index) => SizedBox(height: 12),
                  itemBuilder: (context, index) => Container(
                    padding: .symmetric(vertical: 4, horizontal: 4),
                    decoration: BoxDecoration(
                      border: .all(),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListItem(
                      title: actions[index]['title']!,
                      subtitle: actions[index]['subtitle'],
                    ),
                  ),
                ),
                ListTile(title: Text('title')),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ListItem extends StatelessWidget {
  const ListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: .all(24),
        child: Row(
          children: [
            if (icon != null) Icon(icon),
            Column(
              children: [Text(title), if (subtitle != null) Text(subtitle!)],
            ),
          ],
        ),
      ),
    );
  }
}
