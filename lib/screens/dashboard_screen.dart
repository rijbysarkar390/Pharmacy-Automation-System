
import 'package:flutter/material.dart';
import 'welcome_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  String selectedMenu = 'Dashboard';

  final Color sidebarColor = const Color(0xFF075B78);
  final Color backgroundColor = const Color(0xFFE8EEEE);

  void selectMenu(String menu) {
    setState(() {
      selectedMenu = menu;
    });

    if (menu != 'Dashboard') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$menu screen will be added later.'),
        ),
      );
    }
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const WelcomeScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: backgroundColor,

      drawer: MediaQuery.of(context).size.width < 700
          ? Drawer(
        backgroundColor: sidebarColor,
        child: SafeArea(
          child: buildSidebar(),
        ),
      )
          : null,

      body: SafeArea(
        child: Row(
          children: [

            if (MediaQuery.of(context).size.width >= 700)
              SizedBox(
                width: 230,
                child: buildSidebar(),
              ),

            Expanded(
              child: Column(
                children: [

                  buildTopBar(),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [

                          const Text(
                            'Dashboard',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF17252B),
                            ),
                          ),

                          const SizedBox(height: 20),

                          LayoutBuilder(
                            builder: (context, constraints) {

                              int columns =
                              constraints.maxWidth < 500
                                  ? 1
                                  : constraints.maxWidth < 900
                                  ? 2
                                  : 3;

                              return GridView.count(
                                crossAxisCount: columns,
                                shrinkWrap: true,
                                physics:
                                const NeverScrollableScrollPhysics(),
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 15,
                                childAspectRatio:
                                columns == 1 ? 3.2 : 2.0,

                                children: [

                                  buildSummaryCard(
                                    'Total Medicines',
                                    '120',
                                    Icons.medication,
                                    const Color(0xFF26C6DA),
                                    const Color(0xFFE0F7FA),
                                  ),

                                  buildSummaryCard(
                                    "Today's Sales",
                                    '1500\$',
                                    Icons.attach_money,
                                    const Color(0xFF80C900),
                                    const Color(0xFFE5F5D5),
                                  ),

                                  buildSummaryCard(
                                    'Expiring Soon',
                                    '5',
                                    Icons.warning_amber_rounded,
                                    const Color(0xFF9C59C5),
                                    const Color(0xFFF3E5F5),
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSidebar() {

    return Container(
      color: sidebarColor,

      child: Column(
        children: [

          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.all(15),
            child: Row(
              children: [

                Icon(
                  Icons.local_pharmacy,
                  color: Colors.white,
                  size: 25,
                ),

                SizedBox(width: 10),

                Text(
                  'Pharmacy Automation System',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white30),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [

                  buildMenuItem(
                    'Dashboard',
                    Icons.dashboard_outlined,
                  ),

                  buildMenuItem(
                    'Manage Medicine Stock',
                    Icons.inventory_2_outlined,
                  ),

                  buildMenuItem(
                    'Search Medicine',
                    Icons.search,
                  ),

                  buildMenuItem(
                    'Generate Bill',
                    Icons.receipt_long_outlined,
                  ),

                  buildMenuItem(
                    'Check Expiry',
                    Icons.event_available_outlined,
                  ),

                  buildMenuItem(
                    'Sales Report',
                    Icons.analytics_outlined,
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: Colors.white30),

          buildMenuItem(
            'Logout',
            Icons.logout,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildMenuItem(String title, IconData icon) {

    bool isSelected = selectedMenu == title;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),

      child: InkWell(
        onTap: () {
          if (title == 'Logout') {
            logout();
            return;
          }

          selectMenu(title);

          if (MediaQuery.of(context).size.width < 700) {
            Navigator.pop(context);
          }
        },

        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),

          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF31BCE0)
                : Colors.transparent,

            borderRadius: BorderRadius.circular(5),
          ),

          child: Row(
            children: [

              Icon(
                icon,
                color: Colors.white,
                size: 19,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTopBar() {

    return Container(
      height: 65,
      color: Colors.white,

      padding: const EdgeInsets.symmetric(
        horizontal: 15,
      ),

      child: Row(
        children: [

          if (MediaQuery.of(context).size.width < 700)
            Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu),

                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                );
              },
            ),

          const Expanded(
            child: Center(
              child: Text(
                'Pharmacy Automation System',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              size: 22,
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.person_outline,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSummaryCard(
      String title,
      String value,
      IconData icon,
      Color iconColor,
      Color cardColor,
      ) {

    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(8),
      ),

      child: Row(
        children: [

          CircleAvatar(
            radius: 19,
            backgroundColor: Colors.white,

            child: Icon(
              icon,
              color: iconColor,
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
