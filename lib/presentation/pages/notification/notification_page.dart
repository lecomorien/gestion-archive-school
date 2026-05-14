import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class NotificationsPage extends StatefulWidget {
  final String uid;
  const NotificationsPage({super.key, required this.uid});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'Nouveau message',
      'message': 'Vous avez reçu un nouveau message de l\'enseignant.',
      'date': DateTime(2025, 5, 15, 0, 55),
      'icon': Icons.message,
    },
    {
      'title': 'Rappel',
      'message': 'Réunion parents-enseignants demain à 15h.',
      'date': DateTime(2025, 5, 14, 2, 55),
      'icon': Icons.event,
    },
    {
      'title': 'Mise à jour',
      'message': 'L\'emploi du temps a été mis à jour.',
      'date': DateTime(2025, 5, 13, 2, 55),
      'icon': Icons.schedule,
    },
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
      if (index == 0 || index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
        );
      }
    }
  }

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return "il y a $years an${years > 1 ? 's' : ''}";
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return "il y a $months mois";
    } else if (difference.inDays > 0) {
      return "il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}";
    } else if (difference.inHours > 0) {
      return "il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}";
    } else if (difference.inMinutes > 0) {
      return "il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}";
    } else {
      return "à l'instant";
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
    listener: (context, state) {
      if (state is UnAuthenticated) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      }
    },
    child: Scaffold(
        key: _scaffoldKey,
        drawer: CustomDrawerWidget(uid: widget.uid),
        backgroundColor: Colors.blue,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: const Text(
            "Notifications",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: Colors.blue,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Text(
                "02:55 AM",
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.backgroundColor,
                ),
              ),
            ),
          ],
        ),
        body: Container(
          height: MediaQuery.of(context).size.height,
          margin: const EdgeInsets.only(top: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: _notifications.length,
            separatorBuilder:
                (context, index) =>
                    const Divider(color: Colors.grey, thickness: 1, height: 1),
            itemBuilder: (context, index) {
              final notification = _notifications[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  children: [
                    Icon(notification['icon'], color: Colors.blue, size: 30),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification['title'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notification['message'],
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatRelativeDate(notification['date']),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(color: Colors.blue),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            currentIndex: _selectedIndex > 1 ? 0 : _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Recherche',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
            ],
          ),
        ),
      ),
    );
  }
}
