import 'package:material_ui/material_ui.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key, required this.onChanged});

  final void Function(int) onChanged;

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  final navItems = {
    'Gallery': Icons.grid_view_rounded,
    'Add': Icons.add_circle,
    'Alert': Icons.notifications,
    'Profile': Icons.person,
  };
  int selected = 1;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width - 24,
      decoration: BoxDecoration(
        borderRadius: .circular(24),
        // boxShadow: [
        //   BoxShadow(blurRadius: 10, spreadRadius: 3, color: Colors.black45),
        // ],
        // color: Colors.white54,
        color: Colors.black26,
      ),
      child: ClipRRect(
        borderRadius: .circular(24),
        child: BackdropFilter(
          filter: .blur(sigmaX: 2, sigmaY: 2),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                for (int i = 0; i < navItems.length; i++)
                  Expanded(
                    child: IntrinsicHeight(
                      child: InkWell(
                        onTap: () => setState(() {
                          selected = i;
                          widget.onChanged(selected);
                        }),
                        child: AnimatedContainer(
                          duration: Durations.short1,
                          padding: .symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: .circular(24),
                            color: selected == i
                                ? Theme.of(context).primaryColor
                                : Colors.transparent,
                          ),
                          child: Column(
                            spacing: 6,
                            mainAxisAlignment: .center,
                            children: [
                              Icon(
                                navItems.values.toList()[i],
                                color: Colors.grey[selected == i ? 200 : 800],
                              ),
                              if (selected == i)
                                Text(
                                  navItems.keys.toList()[i],
                                  style: TextStyle(
                                    color: Colors.grey[200],
                                    fontSize: 10,
                                    fontWeight: .w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
