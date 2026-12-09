import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';

import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../core/app_icons.dart';
import 'home_screen.dart';
import 'body_parts_screen.dart';
import 'emergency_screen.dart';
import 'settings_screen.dart';

class ShellScope extends InheritedWidget {
  final AppShellState state;
  const ShellScope({super.key, required this.state, required super.child});
  static AppShellState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>()!.state;
  static AppShellState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>()?.state;
  @override
  bool updateShouldNotify(ShellScope old) => false;
}

class AppShell extends StatefulWidget {
  final Widget? shortcut;
  final int initialTab;
  const AppShell({super.key, this.shortcut, this.initialTab = 0});
  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  static const home = 0, guide = 1, emergency = 2, settings = 3;
  late int _index = widget.initialTab;
  bool _switching = false;
  bool _closing = false;

  bool get isChatShortcut => widget.shortcut != null;

  void returnToChat() {
    if (widget.shortcut != null) _closeShortcut();
  }

  void _closeShortcut() {
    if (_closing || !mounted) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  final _keys = List.generate(4, (_) => GlobalKey<NavigatorState>());
  late final List<Widget> _tabs = [
    _tab(0, const HomeScreen()),
    _tab(1, const BodyPartsScreen()),
    _tab(2, const EmergencyScreen()),
    _tab(3, const SettingsScreen()),
  ];

  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );

  void _switchTab(int i) {
    if (_index == i) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = i);
    if (MediaQuery.disableAnimationsOf(context)) {
      _fade.value = 1;
    } else {
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void openTab(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    _switching = true;
    _keys[i].currentState?.popUntil((route) => route.isFirst);
    _switching = false;
    _switchTab(i);
  }

  void pushInTab(int i, Widget page) {
    _keys[_index].currentState?.push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _tab(int i, Widget root) => Navigator(
    key: _keys[i],
    observers: [
      if (widget.shortcut != null)
        _ShortcutObserver(() {
          if (!_switching) _closeShortcut();
        }),
    ],
    onGenerateRoute: (_) => MaterialPageRoute(
      builder: (_) => widget.shortcut != null && i == widget.initialTab
          ? widget.shortcut!
          : root,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      state: this,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          final nav = _keys[_index].currentState;
          if (nav != null && nav.canPop()) {
            nav.pop();
          } else if (widget.shortcut != null) {
            _closeShortcut();
          } else if (_index != 0) {
            openTab(0);
          } else {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: FadeTransition(
            opacity: _fade,
            child: IndexedStack(
              index: _index,
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  TickerMode(
                    enabled: _index == i,
                    child: ExcludeFocus(
                      excluding: _index != i,
                      child: _tabs[i],
                    ),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: _BottomBar(index: _index, onTap: openTab),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _BottomBar({required this.index, required this.onTap});

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.menu_book_outlined, 'Guide'),
    (Icons.warning_amber_rounded, 'Emergency'),
    (Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.palette.white,
        border: Border(top: BorderSide(color: context.palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: context.u(66),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkResponse(
                    onTap: () => onTap(i),
                    radius: 36,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AidWiseIcon(
                          _items[i].$1,
                          size: context.u(25),
                          color: i == index
                              ? AppColors.red
                              : AppColors.textSoft,
                        ),
                        SizedBox(height: context.u(4)),
                        Text(
                          appLabel(context, _items[i].$2),
                          style: AppText.body(
                            context,
                            11.5,
                            w: i == index ? FontWeight.w600 : FontWeight.w400,
                            color: i == index
                                ? context.palette.red
                                : context.palette.textSoft,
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
    );
  }
}

class _ShortcutObserver extends NavigatorObserver {
  final VoidCallback onClose;
  _ShortcutObserver(this.onClose);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == 'chat-shortcut') onClose();
  }
}
