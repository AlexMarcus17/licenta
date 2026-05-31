// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:provider/provider.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:licenta_ubb/data/database_helper.dart';
import 'package:licenta_ubb/providers/project_provider.dart';
import 'package:licenta_ubb/screens/trim_screen.dart';
import 'package:licenta_ubb/screens/home_screen.dart';
import 'package:licenta_ubb/screens/projects_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  await DatabaseHelper.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProjectProvider(),
      child: const OverlaySupport(
        child: CupertinoApp(
          title: 'Licenta UBB',
          theme: CupertinoThemeData(
            brightness: Brightness.dark,
            primaryColor: CupertinoColors.systemPink,
          ),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [
            Locale('en'),
          ],
          home: MenuScreen(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  Future<void> _openCamera() async {
    try {
      final XFile? video = await ImagePicker().pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 5),
      );

      if (video != null) {
        await _createProjectFromVideo(video.path);
      }
    } catch (e) {
      final l10n = AppLocalizations.of(context)!;
      toast(l10n.failedToSelectVideoFromGallery);
    }
  }

  Future<void> _createProjectFromVideo(String videoPath) async {
    try {
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) => TrimScreen(file: File(videoPath)),
        ),
      );
    } catch (e) {
      final l10n = AppLocalizations.of(context)!;
      toast(l10n.failedToCreateProject);
    }
  }

  void _onTabTapped(int index) {
    if (index == 1) {
      _openCamera();
      return;
    }

    int pageIndex = index > 1 ? index - 1 : index;

    setState(() {
      _currentIndex = index;
    });

    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        backgroundColor: Color(0xFF1A1A2E),
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF2A2A3E),
            width: 0.5,
          ),
        ),
      ),
      backgroundColor: const Color(0xFF1A1A2E),
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index == 0 ? 0 : 2;
                });
              },
              children: const [
                HomeScreen(),
                ProjectsScreen(),
              ],
            ),
          ),
          Container(
            height: 110,
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 23, 23, 40),
              border: Border(
                top: BorderSide(
                  color: Color.fromARGB(201, 68, 68, 98),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _onTabTapped(0);
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/home.png',
                            width: 24,
                            height: 24,
                            color: _currentIndex == 0
                                ? CupertinoColors.systemPink
                                : CupertinoColors.systemGrey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.of(context)!.home,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: _currentIndex == 0
                                  ? CupertinoColors.systemPink
                                  : CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 50,
                    height: 50,
                    margin:
                        const EdgeInsets.only(left: 20, right: 20, bottom: 10),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, 255, 47, 116),
                          Color.fromARGB(255, 253, 116, 0),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _onTabTapped(1);
                      },
                      child: const ImageIcon(
                        AssetImage('assets/video.png'),
                        color: CupertinoColors.white,
                        size: 25,
                      ),
                    ),
                  ),
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _onTabTapped(2);
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/download.png',
                            width: 24,
                            height: 24,
                            color: _currentIndex == 2
                                ? CupertinoColors.systemPink
                                : CupertinoColors.systemGrey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.of(context)!.projects,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: _currentIndex == 2
                                  ? CupertinoColors.systemPink
                                  : CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
